//
//  DiaryWellbeingFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for wellbeing diary entry creation.
//  Light Liquid Glass aesthetic.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryWellbeingFieldsView

/// Field group for wellbeing diary entries.
struct DiaryWellbeingFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // Mood picker
            VStack(alignment: .leading, spacing: 12) {
                DiaryFieldChrome.requiredLabel("Mood")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(MoodRating.allCases, id: \.self) { mood in
                            MoodChip(
                                mood: mood,
                                isSelected: draft.moodRating == mood
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                                    draft.moodRating = mood
                                }
                            }
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 2)
                }

                DiaryFieldChrome.InlineError(
                    message: validation["mood"],
                    show: showValidation && validation["mood"] != nil
                )
            }

            // Observations
            VStack(alignment: .leading, spacing: 10) {
                DiaryFieldChrome.requiredLabel("Observations")

                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("What did you notice?")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.details)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .tint(Color(hex: "#FFD740"))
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
        }
    }
}

// MARK: - MoodChip

private struct MoodChip: View {
    let mood: MoodRating
    let isSelected: Bool
    let action: () -> Void

    /// Per-mood pastel accent from the design token system.
    private var moodColor: Color {
        switch mood {
        case .happy:     return Color(hex: "#FFD740")   // butter — joy
        case .settled:   return Color(hex: "#5EFFC0")   // mint — calm
        case .unsettled: return Color(hex: "#6DD0FF")   // sky — restless
        case .upset:     return Color(hex: "#FF8AC6")   // blossom — distressed
        case .unwell:    return Color(hex: "#FF8880")   // coral — poorly
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            isSelected
                                ? moodColor.opacity(0.18)
                                : Color.white.opacity(0.75)
                        )
                        .frame(width: 62, height: 62)
                        .overlay(
                            Circle().stroke(
                                isSelected ? moodColor.opacity(0.60) : Color(hex: "#C8CCE8"),
                                lineWidth: isSelected ? 2 : 1
                            )
                        )
                        .shadow(
                            color: isSelected ? moodColor.opacity(0.28) : Color(hex: "#A898FF").opacity(0.08),
                            radius: isSelected ? 10 : 3,
                            x: 0, y: isSelected ? 5 : 1
                        )

                    Text(mood.emoji)
                        .font(.system(size: 26))
                }

                Text(mood.wellbeingCaption)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isSelected ? Color(hex: "#252A5A") : Color(hex: "#9BA3C8"))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 72)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.08 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
        .accessibilityLabel("\(mood.displayTitle). \(mood.wellbeingCaption)")
    }
}
