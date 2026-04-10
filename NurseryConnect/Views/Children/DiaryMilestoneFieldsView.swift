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

    // brand.primary.default — lavender #A898FF
    private let accent = Color(hex: "#A898FF")

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {

            // EYFS area
            EYFSAreaChipRow(
                selection: Binding(get: { draft.eyfsArea }, set: { draft.eyfsArea = $0 }),
                validationMessage: validation["eyfsArea"],
                showValidation: showValidation
            )

            // Milestone description
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Milestone Description")

                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("Describe the milestone…")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.details)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .tint(accent)
                        .frame(minHeight: 110)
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

            // Next steps
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Next Steps")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                    DiaryFieldChrome.optionalCaption()
                }

                ZStack(alignment: .topLeading) {
                    if draft.milestoneNextSteps.isEmpty {
                        Text("Suggested next steps…")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.milestoneNextSteps)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .tint(accent)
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
}
