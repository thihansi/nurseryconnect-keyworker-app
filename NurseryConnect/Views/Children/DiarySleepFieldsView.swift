//
//  DiarySleepFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for sleep diary entry creation.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiarySleepFieldsView

/// Field group for sleep diary entries.
struct DiarySleepFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DatePicker("Start", selection: bindingSleepStart, displayedComponents: .hourAndMinute)
            DatePicker("End", selection: bindingSleepEnd, displayedComponents: .hourAndMinute)
            if let duration = draft.ncSleepDurationText() {
                Text(duration)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryTeal)
            }
            if shouldShowError(key: "sleep") || shouldShowError(key: "sleepEnd") {
                validationText(for: "sleepEnd")
                validationText(for: "sleep")
            }
        }
    }

    private var bindingSleepStart: Binding<Date> {
        Binding(
            get: { draft.sleepStart ?? Date() },
            set: { draft.sleepStart = $0 }
        )
    }

    private var bindingSleepEnd: Binding<Date> {
        Binding(
            get: { draft.sleepEnd ?? Date() },
            set: { draft.sleepEnd = $0 }
        )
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
}

