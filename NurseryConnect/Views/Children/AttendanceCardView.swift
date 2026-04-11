//
//  AttendanceCardView.swift
//  NurseryConnect
//
//  Purpose: Top-of-diary attendance state card with child profile + check-in/out actions.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - AttendanceCardView

struct AttendanceCardView: View {
    let child: Child
    let record: AttendanceRecord?
    let showCheckInSuccess: Bool
    let onTapCheckIn: () -> Void
    let onTapCheckOut: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // ── Top: child profile ─────────────────────────────────────
            profileSection
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 14)

            Divider()
                .background(Color(hex: "#E0E2F0"))
                .padding(.horizontal, 16)

            // ── Bottom: today + attendance status/action ───────────────
            attendanceSection
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 14)
        }
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color(hex: "#A898FF").opacity(0.12), radius: 16, x: 0, y: 6)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: showCheckInSuccess)
    }

    // MARK: - Profile Section

    private var profileSection: some View {
        HStack(alignment: .center, spacing: 14) {
            // Avatar initial circle
            avatarCircle

            VStack(alignment: .leading, spacing: 4) {
                // Full name
                Text(child.fullName)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color(hex: "#1A1F3D"))

                // "Known as …" — only shown when different from full name
                if !child.preferredName.isEmpty,
                   child.preferredName.lowercased() != child.fullName.split(separator: " ").first?.lowercased() {
                    Text("Known as \(child.preferredName)")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Color(hex: "#8A94C8"))
                }

                // Room tag pill
                Text(child.roomName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: "#6B74A8"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(hex: "#EEF0FF"), in: Capsule())
                    .padding(.top, 2)
            }

            Spacer()
        }
    }

    // MARK: - Avatar

    private var avatarCircle: some View {
        ZStack {
            Circle()
                .fill(Color.ncFromProfileHex(child.profileColorHex).opacity(0.18))
                .frame(width: 52, height: 52)
            Text(child.preferredName.prefix(1).uppercased())
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.ncFromProfileHex(child.profileColorHex))
        }
    }

    // MARK: - Attendance Section

    @ViewBuilder
    private var attendanceSection: some View {
        HStack(alignment: .center, spacing: 12) {
            // Date column
            VStack(alignment: .leading, spacing: 2) {
                Text("Today")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Color(hex: "#8A94C8"))
                Text(Date().ncFormattedFullDayDate())
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(hex: "#1A1F3D"))
            }

            Spacer()

            // Status / action
            if let record {
                if record.checkOutTime != nil {
                    // Fully complete
                    completedPill(record)
                } else {
                    // Checked in — show status pill + check-out button
                    VStack(alignment: .trailing, spacing: 8) {
                        checkedInPill(record)
                        checkOutButton
                    }
                }
            } else {
                checkInButton
            }
        }

        // Success flash
        if showCheckInSuccess {
            Label("Check-in saved", systemImage: "checkmark.circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(hex: "#00A97A"))
                .transition(.opacity.combined(with: .move(edge: .top)))
                .padding(.top, 6)
        }
    }

    // MARK: - Status Pills

    private func checkedInPill(_ record: AttendanceRecord) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color(hex: "#00C48C"))
                .frame(width: 8, height: 8)
            Text("Checked in · \(record.checkInTime?.ncFormattedShortTime() ?? "—")")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(hex: "#00A97A"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(hex: "#E6F9F0"), in: Capsule())
    }

    private func completedPill(_ record: AttendanceRecord) -> some View {
        VStack(alignment: .trailing, spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color(hex: "#00C48C"))
                    .frame(width: 8, height: 8)
                Text("In · \(record.checkInTime?.ncFormattedShortTime() ?? "—")")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(hex: "#00A97A"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: "#E6F9F0"), in: Capsule())

            HStack(spacing: 6) {
                Circle()
                    .fill(Color(hex: "#6B74A8"))
                    .frame(width: 8, height: 8)
                Text("Out · \(record.checkOutTime?.ncFormattedShortTime() ?? "—")")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(hex: "#6B74A8"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: "#EEF0FF"), in: Capsule())
        }
    }

    // MARK: - Action Buttons

    private var checkInButton: some View {
        Button(action: onTapCheckIn) {
            Label("Check In", systemImage: "arrow.right.to.line")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(hex: "#14B8C0"), Color(hex: "#0D98A6")],
                            startPoint: .top, endPoint: .bottom
                        ))
                )
        }
        .buttonStyle(.plain)
    }

    private var checkOutButton: some View {
        Button(action: onTapCheckOut) {
            Label("Check Out", systemImage: "door.left.hand.open")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(hex: "#FF8AC6"), Color(hex: "#D966A0")],
                            startPoint: .top, endPoint: .bottom
                        ))
                )
        }
        .buttonStyle(.plain)
    }
}

