//
//  DiaryActivityFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for activity diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryActivityFieldsView

/// Field group for activity diary entries.
struct DiaryActivityFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            labeledField(title: "Description") {
                TextField("What happened?", text: $draft.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
                    .foregroundStyle(Color.textPrimary)
                    .accessibilityIdentifier("DiaryActivityDescription")
            }
            if shouldShowError(key: "details") {
                validationText(for: "details")
            }
            eyfsPicker
            if shouldShowError(key: "eyfsArea") {
                validationText(for: "eyfsArea")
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

