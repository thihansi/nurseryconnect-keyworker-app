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
        let collapseProgress = max(0, min(1, -scrollOffset / 90))
        let verticalPadding = 13 - (collapseProgress * 4)
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .center, spacing: 12) {
                avatarView
                VStack(alignment: .leading, spacing: 3) {
                    Text(child.fullName)
                        .font(.system(size: 16 - (collapseProgress * 1.5), weight: .bold))
                        .foregroundStyle(Color.ncTextPrimary)
                    if collapseProgress < 0.85 {
                        roomBadge
                        if !child.allergies.isEmpty {
                            Divider()
                                .padding(.top, 4)
                                .padding(.bottom, 2)
                            allergySection
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            Divider()
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.ncTextSecondary)
                    Text(todayDateText)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.ncTextPrimary)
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
        .padding(.vertical, verticalPadding)
        .background(Color.ncSurfacePrimary, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.ncBorderSubtle, lineWidth: 1)
        }
        .ncCardShadow()
        .animation(.spring(response: 0.28, dampingFraction: 0.88), value: collapseProgress)
        .accessibilityIdentifier("ChildDiaryHeaderCard")
    }

    private var roomBadge: some View {
        Text(child.roomName)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Color.ncDiaryAccent.opacity(0.22), in: Capsule())
            .foregroundStyle(Color.ncPrimaryPressed)
    }

    private var allergySection: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("Allergies")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.0)
                .textCase(.uppercase)
                .foregroundStyle(Color.black)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(child.allergies, id: \.self) { allergy in
                        AllergyChip(name: allergy)
                    }
                }
                .padding(.vertical, 2)
                .padding(.horizontal, 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var avatarView: some View {
        Text(initialsText)
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(Color.white)
            .frame(width: 40, height: 40)
            .background(
                Color(hex: child.profileColorHex),
                in: Circle()
            )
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
        .overlay {
            Capsule()
                .stroke(status.borderColor, lineWidth: 1)
        }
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
                    .background(Color.ncStatusSuccess, in: Capsule())
            }
            .buttonStyle(.plain)
        } else if attendanceRecord?.checkOutTime == nil {
            Button(action: onTapCheckOut) {
                Label("Check Out", systemImage: "door.left.hand.open")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.ncStatusError, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var todayDateText: String { Date().ncFormattedFullDayDate() }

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
                dotColor: Color.ncTextTertiary,
                textColor: Color.ncTextTertiary,
                backgroundColor: Color.ncSurfaceSecondary,
                borderColor: Color.ncBorderDefault
            )
        }
        if let checkIn = attendanceRecord?.checkInTime {
            return AttendanceStatus(
                text: "Checked in \u{00B7} \(checkIn.ncFormattedShortTime())",
                dotColor: Color.ncStatusSuccess,
                textColor: Color.ncStatusSuccess,
                backgroundColor: Color.ncStatusSuccessBackground,
                borderColor: Color.ncStatusSuccessBorder
            )
        }
        return AttendanceStatus(
            text: "Not yet checked in",
            dotColor: Color.ncTextTertiary,
            textColor: Color.ncTextTertiary,
            backgroundColor: Color.ncSurfaceSecondary,
            borderColor: Color.ncBorderDefault
        )
    }
}

private struct AttendanceStatus {
    let text: String
    let dotColor: Color
    let textColor: Color
    let backgroundColor: Color
    let borderColor: Color
}
