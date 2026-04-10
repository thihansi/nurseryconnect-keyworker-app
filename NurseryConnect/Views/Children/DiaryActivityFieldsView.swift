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

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {

            // Description
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Description")

                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("What happened?")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.details)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .tint(Color(hex: "#A898FF"))
                        .frame(minHeight: 120)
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

            // EYFS chips
            EYFSAreaChipRow(
                selection: Binding(get: { draft.eyfsArea }, set: { draft.eyfsArea = $0 }),
                validationMessage: validation["eyfsArea"],
                showValidation: showValidation
            )
        }
    }
}
