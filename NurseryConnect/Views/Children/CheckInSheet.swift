//
//  CheckInSheet.swift
//  NurseryConnect
//
//  Purpose: Bottom-sheet check-in form for today's attendance record.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - CheckInSheet

struct CheckInSheet: View {
    let childFirstName: String
    let checkInTime: Date
    @Binding var draft: AttendanceCheckInDraft
    let onConfirm: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            Text("Check In — \(childFirstName)")
                .font(.title3.weight(.black))
                .foregroundStyle(Color.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "clock")
                    .foregroundStyle(Color.primaryTeal)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Check-in time")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(checkInTime.ncFormattedShortTime())
                        .font(.subheadline.weight(.semibold))
                }
            }
            .padding(12)
            .background(
                LinearGradient(
                    colors: [Color.primaryTeal.opacity(0.18), Color.primaryTeal.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )

            VStack(alignment: .leading, spacing: 6) {
                Text("Dropped off by *")
                    .font(.footnote.weight(.semibold))
                TextField("Name", text: $draft.droppedOffBy)
                    .textInputAutocapitalization(.words)
                    .padding(11)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Relationship")
                    .font(.footnote.weight(.semibold))
                Picker("Relationship", selection: $draft.relationship) {
                    ForEach(AttendanceRelationship.allCases) { relationship in
                        Text(relationship.displayTitle).tag(relationship)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Handover notes")
                    .font(.footnote.weight(.semibold))
                TextField("Optional notes", text: $draft.handoverNotes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding(11)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            Button(action: onConfirm) {
                Text("Confirm Check In")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(
                            colors: [Color.primaryTeal, Color(hex: "#0D98A6")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!draft.isValid)
            .opacity(draft.isValid ? 1 : 0.45)
            .padding(.top, 4)
            .scaleEffect(draft.isValid ? 1 : 0.985)
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: draft.isValid)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(Color.white.opacity(0.58))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.9), Color.primaryTeal.opacity(0.25)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        }
    }
}
