//
//  CollapsingChildHeader.swift
//  NurseryConnect
//
//  Purpose: Child hero header that collapses as content scrolls.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - ScrollOffsetKey

/// Preference key used for tracking vertical scroll offset.
struct ScrollOffsetKey: PreferenceKey {
    /// Default offset value.
    static var defaultValue: CGFloat = 0

    /// Reduces preference values from descendant views.
    /// - Parameters:
    ///   - value: Current aggregate value.
    ///   - nextValue: Next emitted value.
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - ScrollOffsetReaderView

/// Invisible offset reader pinned to the top of the diary scroll content.
struct ScrollOffsetReaderView: View {
    /// View body.
    var body: some View {
        GeometryReader { geo in
            Color.clear
                .preference(key: ScrollOffsetKey.self, value: geo.frame(in: .named("scroll")).minY)
        }
        .frame(height: 0)
    }
}

// MARK: - CollapsingChildHeaderView

/// Child identity and attendance header card.
struct CollapsingChildHeaderView: View {
    /// Current child profile.
    let child: Child
    /// Active scroll offset from preference propagation.
    let scrollOffset: CGFloat
    /// Attendance state used to show check-in status.
    let attendanceRecord: AttendanceRecord?
    /// Action for starting check-in flow.
    let onTapCheckIn: () -> Void
    /// Action for starting check-out flow.
    let onTapCheckOut: () -> Void

    /// Main header body.
    var body: some View {
        let _ = scrollOffset
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .center, spacing: 12) {
                avatarView
                VStack(alignment: .leading, spacing: 3) {
                    Text(child.fullName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.primary)
                    Text(preferredNameText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.secondary)
                    roomBadge
                }
                Spacer(minLength: 0)
            }
            Divider()
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.secondary)
                    Text(todayDateText)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.primary)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 7) {
                    attendanceBadge
                    attendanceActionButton
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color(hex: "#DBD9F5"), lineWidth: 0.7)
        }
        .accessibilityIdentifier("ChildDiaryHeaderCard")
    }

    private var roomBadge: some View {
        Text(child.roomName)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Color(hex: "#EEEDFE"), in: Capsule())
            .foregroundStyle(Color(hex: "#534AB7"))
    }

    private var preferredNameText: String {
        child.preferredName.isEmpty ? "Preferred name not set" : "Known as \(child.preferredName)"
    }

    private var avatarView: some View {
        Text(initialsText)
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(Color(hex: "#534AB7"))
            .frame(width: 40, height: 40)
            .background(Color(hex: "#EEEDFE"), in: Circle())
    }

    private var attendanceBadge: some View {
        let status = attendanceStatus
        return HStack(spacing: 6) {
            Circle()
                .fill(status.dotColor)
                .frame(width: 7, height: 7)
            Text(status.text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(status.textColor)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(status.backgroundColor, in: Capsule())
    }

    @ViewBuilder
    private var attendanceActionButton: some View {
        if attendanceRecord == nil {
            Button(action: onTapCheckIn) {
                Label("Check In", systemImage: "arrow.right.to.line")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(hex: "#5A50C8"), in: Capsule())
            }
            .buttonStyle(.plain)
        } else if attendanceRecord?.checkOutTime == nil {
            Button(action: onTapCheckOut) {
                Label("Check Out", systemImage: "door.left.hand.open")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(hex: "#E36AA4"), in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: Date())
    }

    private var initialsText: String {
        let source = child.preferredName.isEmpty ? child.fullName : child.preferredName
        let components = source
            .split(whereSeparator: { $0 == " " || $0 == "-" })
            .prefix(2)
            .compactMap { $0.first }
        let result = String(components).uppercased()
        return result.isEmpty ? "?" : result
    }

    private var attendanceStatus: AttendanceStatus {
        if let checkOut = attendanceRecord?.checkOutTime {
            return AttendanceStatus(
                text: "Checked out \u{00B7} \(checkOut.ncFormattedShortTime())",
                dotColor: Color(hex: "#8F96B3"),
                textColor: Color(hex: "#606985"),
                backgroundColor: Color(hex: "#EEF1FF")
            )
        }
        if let checkIn = attendanceRecord?.checkInTime {
            return AttendanceStatus(
                text: "Checked in \u{00B7} \(checkIn.ncFormattedShortTime())",
                dotColor: Color(hex: "#1FCB9B"),
                textColor: Color(hex: "#108B6A"),
                backgroundColor: Color(hex: "#E7FBF4")
            )
        }
        return AttendanceStatus(
            text: "Not yet checked in",
            dotColor: Color(hex: "#9AA3C0"),
            textColor: Color(hex: "#69728F"),
            backgroundColor: Color(hex: "#EEF1FF")
        )
    }
}

private struct AttendanceStatus {
    let text: String
    let dotColor: Color
    let textColor: Color
    let backgroundColor: Color
}
