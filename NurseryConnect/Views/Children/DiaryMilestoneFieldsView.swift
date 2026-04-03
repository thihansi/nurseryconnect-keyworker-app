//
//  DiaryMilestoneFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for milestone diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryMilestoneFieldsView

/// Field group for milestone diary entries.
struct DiaryMilestoneFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            eyfsPicker
            if shouldShowError(key: "eyfsArea") {
                validationText(for: "eyfsArea")
            }
            labeledField(title: "Milestone") {
                TextField("Describe the milestone", text: $draft.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
            }
            if shouldShowError(key: "details") {
                validationText(for: "details")
            }
            labeledField(title: "Next steps") {
                TextField("Suggested next steps", text: $draft.milestoneNextSteps, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
            }
            if shouldShowError(key: "nextSteps") {
                validationText(for: "nextSteps")
            }
        }
    }

    private var eyfsPicker: some View {
        Picker("EYFS area", selection: Binding(get: { draft.eyfsArea }, set: { draft.eyfsArea = $0 })) {
            Text("Select").tag(Optional<EYFSArea>.none)
            ForEach(EYFSArea.allCases, id: \.self) { area in
                Text(area.displayTitle).tag(Optional(area))
            }
        }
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

