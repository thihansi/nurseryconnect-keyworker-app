//
//  DiaryWellbeingFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for wellbeing diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryWellbeingFieldsView

/// Field group for wellbeing diary entries.
struct DiaryWellbeingFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Mood", selection: bindingMood) {
                ForEach(MoodRating.allCases, id: \.self) { mood in
                    Text("\(mood.displayEmoji) \(mood.displayTitle)").tag(Optional(mood))
                }
            }
            if shouldShowError(key: "mood") {
                validationText(for: "mood")
            }
            labeledField(title: "Observations") {
                TextField("What did you notice?", text: $draft.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
            }
            if shouldShowError(key: "details") {
                validationText(for: "details")
            }
        }
    }

    private var bindingMood: Binding<MoodRating?> {
        Binding(get: { draft.moodRating }, set: { draft.moodRating = $0 })
    }

    private func shouldShowError(key: String) -> Bool {
        showValidation && validation[key] != nil
    }

    private func validationText(for key: String) -> some View {
        Group {
            if let message = validation[key] {
                Text(message)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.alertRed)
            }
        }
    }

    private func labeledField(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
            content()
        }
    }
}

