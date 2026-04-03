//
//  DiaryArrivalDepartureFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for arrival/departure diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryArrivalDepartureFieldsView

/// Field group for arrival and departure diary entries.
struct DiaryArrivalDepartureFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            labeledField(title: "Notes") {
                TextField("Handover notes", text: $draft.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
            }
            if shouldShowError(key: "details") {
                validationText(for: "details")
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

