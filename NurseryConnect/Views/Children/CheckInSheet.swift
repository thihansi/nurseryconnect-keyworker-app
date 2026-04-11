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
    let collectors: [AuthorisedCollector]
    @Binding var draft: AttendanceCheckInDraft
    let onSelectCollector: (AuthorisedCollector) -> Void
    let onUseSomeoneElse: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Capsule()
                    .fill(.secondary.opacity(0.35))
                    .frame(width: 40, height: 5)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                Text("Check In — \(childFirstName)")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)

                HStack(spacing: 10) {
                    Image(systemName: "clock.fill")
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
                .background(Color.primaryTeal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Authorised Collectors")
                        .font(.footnote.weight(.semibold))
                    ForEach(collectors) { collector in
                        let isSelected = draft.selectedCollectorId == collector.id
                        Button(action: { onSelectCollector(collector) }) {
                            HStack {
                                Label(collector.name, systemImage: "person.fill")
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(AttendanceRelationship(rawValue: collector.relationship)?.displayTitle ?? collector.relationship)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.primaryTeal)
                                }
                            }
                            .padding(10)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    Button(action: onUseSomeoneElse) {
                        Text("Someone else")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.primaryTeal)
                    }
                    .buttonStyle(.plain)
                }

                if draft.isUsingSomeoneElse {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Dropped off by *")
                            .font(.footnote.weight(.semibold))
                        TextField("Name", text: $draft.droppedOffBy)
                            .textInputAutocapitalization(.words)
                            .padding(11)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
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
                        .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
        }
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(.secondary.opacity(0.2), lineWidth: 1)
                )
        }
    }
}
