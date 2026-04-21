//
//  DiaryActivityFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for activity diary entry creation.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryActivityFieldsView

/// Field group for activity diary entries.
struct DiaryActivityFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    private let activityTypes: [String] = [
        "Indoor Play",
        "Outdoor Play",
        "Arts & Crafts",
        "Reading / Story Time",
        "Music & Movement",
        "Educational Session",
        "Sensory Play",
        "Free Play",
        "Physical Activity",
        "Rest Period"
    ]

    private var durationBinding: Binding<Int> {
        Binding(
            get: { draft.activityDurationMinutes ?? 5 },
            set: { draft.activityDurationMinutes = $0 }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            activityTypeField
            activitySettingField
            activityDurationField

            // EYFS chips
            EYFSAreaChipRow(
                title: "EYFS learning area",
                selection: Binding(get: { draft.eyfsArea }, set: { draft.eyfsArea = $0 }),
                validationMessage: validation["eyfsArea"],
                showValidation: showValidation
            )

            // Observation notes
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Observation notes")

                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("Describe what you observed the child doing and how they engaged")
                            .foregroundStyle(Color.textSecondary)
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.details)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color.textPrimary)
                        .tint(Color.primaryTeal)
                        .lineLimit(5...22)
                        .frame(minHeight: 120, maxHeight: 280)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                }
                .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
                )
                .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)
                .accessibilityIdentifier("DiaryActivityDescription")

                DiaryFieldChrome.InlineError(
                    message: validation["details"],
                    show: showValidation && validation["details"] != nil
                )
            }
        }
    }

    private var activityTypeField: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel("Activity type")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(activityTypes, id: \.self) { option in
                        let isSelected = draft.activityType == option
                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.68)) {
                                draft.activityType = option
                            }
                        } label: {
                            Text(option)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(isSelected ? Color.white : Color.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(
                                    Capsule()
                                        .fill(isSelected ? Color.primaryTeal : Color.white.opacity(0.55))
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            isSelected ? Color.primaryTeal : Color.textSecondary.opacity(0.35),
                                            lineWidth: 1
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            DiaryFieldChrome.InlineError(
                message: validation["activityType"],
                show: showValidation && validation["activityType"] != nil
            )
        }
    }

    private var activitySettingField: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel("Setting")

            HStack(spacing: 10) {
                settingButton(title: "Indoors", value: "indoors")
                settingButton(title: "Outdoors", value: "outdoors")
            }

            DiaryFieldChrome.InlineError(
                message: validation["activitySetting"],
                show: showValidation && validation["activitySetting"] != nil
            )
        }
    }

    private func settingButton(title: String, value: String) -> some View {
        let isSelected = draft.activitySetting == value
        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                draft.activitySetting = value
            }
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Color.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isSelected ? Color.primaryTeal : Color.white.opacity(0.55))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            isSelected ? Color.primaryTeal : Color.textSecondary.opacity(0.35),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private var activityDurationField: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Duration (optional)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Text(draft.activityDurationMinutes.map { "\($0) minutes" } ?? "Not recorded")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
            }

            Stepper(value: durationBinding, in: 5...120, step: 5) {
                Text("Duration: \(draft.activityDurationMinutes.map(String.init) ?? "—") minutes")
                    .font(.subheadline)
                    .foregroundStyle(Color.textPrimary)
            }
            .diaryLightField(minHeight: 46)
        }
    }
}
