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
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.primaryTeal.opacity(0.08))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.primaryTeal.opacity(0.25), lineWidth: 1)
        }
        .shadow(color: Color.primaryTeal.opacity(0.12), radius: 14, x: 0, y: 7)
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
                Image(systemName: "arrow.right.to.line")
                    .font(.title3.weight(.semibold))
                Text("Check In")
                    .font(.headline.weight(.semibold))
                Spacer()
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func checkedInContent(_ record: AttendanceRecord) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Checked in at \(record.checkInTime?.ncFormattedShortTime() ?? "—")")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textPrimary)
                Text("by \(record.droppedOffBy) (\(displayRelationship(record.droppedOffByRelationship)))")
                    .font(.footnote)
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer(minLength: 8)
            Button(action: onTapCheckOut) {
                Label("Check Out", systemImage: "arrow.left.from.line")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .foregroundStyle(.white)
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
