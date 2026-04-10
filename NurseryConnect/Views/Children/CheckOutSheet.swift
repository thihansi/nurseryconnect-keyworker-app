//
//  CheckOutSheet.swift
//  NurseryConnect
//
//  Purpose: Bottom-sheet checkout form with authorised collector selection.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - CheckOutSheet

struct CheckOutSheet: View {
    let childFirstName: String
    let checkOutTime: Date
    let collectors: [AuthorisedCollector]
    @Binding var draft: AttendanceCheckOutDraft
    let onSelectCollector: (AuthorisedCollector) -> Void
    let onUseSomeoneElse: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            Text("Check Out — \(childFirstName)")
                .font(.title3.weight(.black))
                .foregroundStyle(Color.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "clock")
                    .foregroundStyle(Color.primaryTeal)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Check-out time")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(checkOutTime.ncFormattedShortTime())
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
                            if draft.selectedCollectorId == collector.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.primaryTeal)
                            }
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(.thinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: isSelected
                                                    ? [Color.primaryTeal.opacity(0.16), Color.primaryTeal.opacity(0.05)]
                                                    : [Color.clear, Color.clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(
                                            isSelected
                                                ? Color.primaryTeal.opacity(0.65)
                                                : Color.white.opacity(0.28),
                                            lineWidth: isSelected ? 1.2 : 0.9
                                        )
                                )
                        )
                        .scaleEffect(isSelected ? 1.015 : 1)
                        .shadow(color: isSelected ? Color.primaryTeal.opacity(0.22) : .clear, radius: 10, x: 0, y: 5)
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.28, dampingFraction: 0.72), value: draft.selectedCollectorId)
                }

                Button(action: onUseSomeoneElse) {
                    Text("Someone else")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryTeal)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Picked up by *")
                    .font(.footnote.weight(.semibold))
                TextField("Name", text: $draft.pickedUpBy)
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

            if draft.relationship == .other {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Custom relationship *")
                        .font(.footnote.weight(.semibold))
                    TextField("Enter relationship", text: $draft.customRelationship)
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
                Text("Confirm Check Out")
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
