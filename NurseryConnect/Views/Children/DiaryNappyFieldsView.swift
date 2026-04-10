//
//  DiaryNappyFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for nappy diary entry creation.
//  Light Liquid Glass aesthetic.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryNappyFieldsView

/// Field group for nappy diary entries.
struct DiaryNappyFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    // modules.activities.accent.light — mint #5EFFC0
    private let accent = Color(hex: "#5EFFC0")

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {

            // Auto-timestamp info banner
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(accent)
                Text("Change time uses the automatic diary timestamp when you save.")
                    .font(.caption)
                    .foregroundStyle(Color(hex: "#6B74A8"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(accent.opacity(0.30), lineWidth: 1)
            )

            // Nappy outcome grid
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Nappy Outcome")
                nappyOutcomeGrid
                DiaryFieldChrome.InlineError(
                    message: validation["nappyType"],
                    show: showValidation && validation["nappyType"] != nil
                )
            }

            // Notes
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Notes")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                    DiaryFieldChrome.optionalCaption()
                }

                ZStack(alignment: .topLeading) {
                    if draft.nappyNotes.isEmpty {
                        Text("Optional notes…")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.nappyNotes)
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

    // MARK: - Outcome Grid

    private var nappyOutcomeGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ]
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(NappyChangeType.allCases, id: \.self) { value in
                let isSelected = draft.nappyType == value
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                        draft.nappyType = value
                    }
                } label: {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(isSelected ? accent : Color(hex: "#C8CCE8"))
                            .frame(width: 10, height: 10)
                        Text(value.displayTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? Color(hex: "#252A5A") : Color(hex: "#6B74A8"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 13)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isSelected ? accent.opacity(0.13) : Color.white.opacity(0.75))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isSelected ? accent.opacity(0.55) : Color(hex: "#C8CCE8"), lineWidth: 1)
                    )
                    .shadow(
                        color: isSelected ? accent.opacity(0.20) : Color(hex: "#A898FF").opacity(0.06),
                        radius: isSelected ? 8 : 3, x: 0, y: isSelected ? 4 : 1
                    )
                }
                .buttonStyle(.plain)
                .scaleEffect(isSelected ? 1.02 : 1.0)
                .animation(.spring(response: 0.28, dampingFraction: 0.65), value: isSelected)
            }
        }
    }
}
