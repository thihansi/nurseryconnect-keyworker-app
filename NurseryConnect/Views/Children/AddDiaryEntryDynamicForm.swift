//
//  AddDiaryEntryDynamicForm.swift
//  NurseryConnect
//
//  Purpose: Type-specific fields for the add-diary sheet.
//  Created by Thihansi Gunawardena on 2026-03-23.
//

import SwiftUI

// MARK: - AddDiaryEntryDynamicForm

/// Renders fields that change with the selected diary type.
struct AddDiaryEntryDynamicForm: View {
    /// Mutable draft bound from the parent sheet.
    @Binding var draft: DiaryEntryDraft
    /// Field-level validation messages.
    let validation: [String: String]
    /// Whether validation chrome should display.
    let showValidation: Bool
    /// Child profile for meal allergy heuristics.
    let child: Child

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch draft.entryType {
            case .activity:
                DiaryActivityFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            case .sleep:
                DiarySleepFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            case .meal:
                DiaryMealFieldsView(draft: $draft, validation: validation, showValidation: showValidation, child: child)
            case .nappy, .nappyChange:
                DiaryNappyFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            case .wellbeing, .moodCheckIn:
                DiaryWellbeingFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            case .milestone:
                DiaryMilestoneFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            case .departure, .arrival, .incident:
                DiaryArrivalDepartureFieldsView(draft: $draft, validation: validation, showValidation: showValidation)
            }
        }
    }
}
