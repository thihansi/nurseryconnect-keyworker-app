//
//  DiaryNappyFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for nappy diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryNappyFieldsView

/// Field group for nappy diary entries.
struct DiaryNappyFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Change time uses the automatic diary timestamp when you save.")
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
            Picker("Nappy", selection: bindingNappyType) {
                ForEach(NappyChangeType.allCases, id: \.self) { value in
                    Text(value.displayTitle).tag(Optional(value))
                }
            }
            if shouldShowError(key: "nappyType") {
                validationText(for: "nappyType")
            }
            labeledField(title: "Notes") {
                TextField("Optional notes", text: $draft.nappyNotes, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var bindingNappyType: Binding<NappyChangeType?> {
        Binding(get: { draft.nappyType }, set: { draft.nappyType = $0 })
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

