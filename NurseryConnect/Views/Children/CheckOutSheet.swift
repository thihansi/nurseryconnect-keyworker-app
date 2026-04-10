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
        VStack(alignment: .leading, spacing: 14) {
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            Text("Check Out — \(childFirstName)")
                .font(.title3.weight(.bold))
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
            .background(Color.primaryTeal.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("Authorised Collectors")
                    .font(.footnote.weight(.semibold))
                ForEach(collectors) { collector in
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
                    .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!draft.isValid)
            .opacity(draft.isValid ? 1 : 0.45)
            .padding(.top, 4)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.white.opacity(0.55)))
        )
    }
}
