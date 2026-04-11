//
//  AttendanceCardView.swift
//  NurseryConnect
//
//  Purpose: Top-of-diary attendance state card with check-in/out actions.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - AttendanceCardView

struct AttendanceCardView: View {
    let record: AttendanceRecord?
    let showCheckInSuccess: Bool
    let onTapCheckIn: () -> Void
    let onTapCheckOut: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
            if showCheckInSuccess {
                Label("Check-in saved", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(hex: "#00A97A"))
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            contentRow
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.primaryTeal.opacity(0.16), Color(hex: "#7FDDE5").opacity(0.07)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Color.primaryTeal.opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.1
                )
        }
        .shadow(color: Color.primaryTeal.opacity(0.16), radius: 18, x: 0, y: 10)
        .shadow(color: Color.white.opacity(0.32), radius: 3, x: 0, y: -1)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: showCheckInSuccess)
    }

    private var headerRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "clock")
                .foregroundStyle(Color.primaryTeal)
            Text("Attendance")
                .font(.headline.weight(.semibold))
            Spacer()
            if isComplete {
                Label("Complete", systemImage: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var contentRow: some View {
        if let record {
            if record.checkOutTime != nil {
                completedContent(record)
            } else {
                checkedInContent(record)
            }
        } else {
            noRecordContent
        }
    }

    private var noRecordContent: some View {
        Button(action: onTapCheckIn) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 32, height: 32)
                    Image(systemName: "arrow.right.to.line")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text("Check In")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .opacity(0.75)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color.primaryTeal, Color(hex: "#0D98A6")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .shadow(color: Color.primaryTeal.opacity(0.40), radius: 12, x: 0, y: 6)
            }
        }
        .buttonStyle(.plain)
    }

    private func checkedInContent(_ record: AttendanceRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Check-in summary row
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: "#00C48C"))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Checked in at \(record.checkInTime?.ncFormattedShortTime() ?? "—")")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text("by \(record.droppedOffBy) (\(displayRelationship(record.droppedOffByRelationship)))")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }
            // Check-out button — full width, blossom accent
            Button(action: onTapCheckOut) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.22))
                            .frame(width: 30, height: 30)
                        Image(systemName: "arrow.left.from.line")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Text("Check Out")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .opacity(0.75)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(
                            colors: [Color(hex: "#FF8AC6"), Color(hex: "#E06FA8")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .shadow(color: Color(hex: "#FF8AC6").opacity(0.38), radius: 12, x: 0, y: 6)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func completedContent(_ record: AttendanceRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Checked in: \(record.checkInTime?.ncFormattedShortTime() ?? "—") by \(record.droppedOffBy)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
            Text("Checked out: \(record.checkOutTime?.ncFormattedShortTime() ?? "—") by \(record.pickedUpBy ?? "—")")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
        }
    }

    private var isComplete: Bool {
        record?.checkOutTime != nil
    }

    private func displayRelationship(_ raw: String) -> String {
        AttendanceRelationship(rawValue: raw)?.displayTitle ?? raw
    }
}
