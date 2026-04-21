//
//  DiaryMilestoneFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for milestone diary entry creation.
//  Light Liquid Glass aesthetic.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryMilestoneFieldsView

/// Field group for milestone diary entries.
struct DiaryMilestoneFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    private let ageBandOptions: [(label: String, value: String)] = [
        ("Birth – 3", "birth_3"),
        ("3 – 4 years", "three_4"),
        ("4 – 5 years", "four_5")
    ]

    private let levelOptions: [MilestoneLevelOption] = [
        .init(title: "Emerging", value: "emerging", icon: "sprout", caption: "Working towards"),
        .init(title: "Expected", value: "expected", icon: "checkmark.circle.fill", caption: "Achieved for age"),
        .init(title: "Exceeding", value: "exceeding", icon: "star.fill", caption: "Beyond age range")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {

            // EYFS area
            EYFSAreaChipRow(
                title: "EYFS learning area",
                selection: Binding(get: { draft.eyfsArea }, set: { draft.eyfsArea = $0 }),
                validationMessage: validation["eyfsArea"],
                showValidation: showValidation
            )

            ageBandField
            milestoneLevelField

            // Evidence
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Evidence — what did you observe?")

                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("Describe the specific moment or repeated behaviour that confirms this milestone")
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

                DiaryFieldChrome.InlineError(
                    message: validation["details"],
                    show: showValidation && validation["details"] != nil
                )
            }

            milestoneSummaryField

            // Next steps
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Next steps (optional)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.textSecondary)
                }

                ZStack(alignment: .topLeading) {
                    if draft.milestoneNextSteps.isEmpty {
                        Text("How will you build on this achievement?")
                            .foregroundStyle(Color.textSecondary)
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.milestoneNextSteps)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color.textPrimary)
                        .tint(Color.primaryTeal)
                        .frame(minHeight: 80)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                }
                .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
                )
                .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)
            }
        }
    }

    private var ageBandField: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel("Age band / Development Matters stage")

            HStack(spacing: 8) {
                ForEach(ageBandOptions, id: \.value) { option in
                    let isSelected = draft.milestoneAgeBand == option.value
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                            draft.milestoneAgeBand = option.value
                        }
                    } label: {
                        Text(option.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(isSelected ? Color.white : Color.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(isSelected ? Color.primaryTeal : Color.white.opacity(0.55))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(
                                        isSelected ? Color.primaryTeal : Color.textSecondary.opacity(0.35),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Select the Development Matters age band this milestone falls under")
                .font(.caption)
                .foregroundStyle(Color.textSecondary)

            DiaryFieldChrome.InlineError(
                message: validation["milestoneAgeBand"],
                show: showValidation && validation["milestoneAgeBand"] != nil
            )
        }
    }

    private var milestoneLevelField: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel("Milestone level")

            HStack(spacing: 10) {
                ForEach(levelOptions) { option in
                    levelCard(option: option)
                }
            }

            DiaryFieldChrome.InlineError(
                message: validation["milestoneLevel"],
                show: showValidation && validation["milestoneLevel"] != nil
            )
        }
    }

    private func levelCard(option: MilestoneLevelOption) -> some View {
        let isSelected = draft.milestoneLevel == option.value
        return Button {
            withAnimation(.spring(response: 0.26, dampingFraction: 0.7)) {
                draft.milestoneLevel = option.value
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: option.icon)
                    .font(.title3.weight(.semibold))
                Text(option.title)
                    .font(.subheadline.weight(.semibold))
                Text(option.caption)
                    .font(.caption)
            }
            .foregroundStyle(isSelected ? Color.white : Color.textSecondary)
            .frame(maxWidth: .infinity, minHeight: 96)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Color.primaryTeal : Color.white.opacity(0.55))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelected ? Color.primaryTeal : Color.textSecondary.opacity(0.35),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var milestoneSummaryField: some View {
        VStack(alignment: .leading, spacing: 10) {
            DiaryFieldChrome.requiredLabel("Milestone achieved")

            ZStack(alignment: .topLeading) {
                if (draft.milestoneTitle ?? "").isEmpty {
                    Text("State the milestone clearly, e.g. 'Can count objects up to 10 independently'")
                        .foregroundStyle(Color.textSecondary)
                        .font(.body)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
                TextEditor(
                    text: Binding(
                        get: { draft.milestoneTitle ?? "" },
                        set: { draft.milestoneTitle = $0 }
                    )
                )
                .scrollContentBackground(.hidden)
                .foregroundStyle(Color.textPrimary)
                .tint(Color.primaryTeal)
                .frame(minHeight: 86)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            DiaryFieldChrome.InlineError(
                message: validation["milestoneTitle"],
                show: showValidation && validation["milestoneTitle"] != nil
            )
        }
    }
}

private struct MilestoneLevelOption: Identifiable {
    let title: String
    let value: String
    let icon: String
    let caption: String

    var id: String { value }
}
