//
//  DiaryEntryValidation.swift
//  NurseryConnect
//
//  Purpose: Field-level validation rules for diary drafts by entry type.
//  Created by Thihansi Gunawardena on 2026-03-30.
//

import Foundation

// MARK: - DiaryEntryValidation

/// Validates `DiaryEntryDraft` values before persistence.
enum DiaryEntryValidation {
    /// Runs type-aware checks on the draft.
    /// - Parameter draft: User-authored draft.
    /// - Returns: Map of field keys to error copy.
    static func validationMessages(for draft: DiaryEntryDraft) -> [String: String] {
        var messages: [String: String] = [:]
        let trimmedDetails = draft.details.trimmingCharacters(in: .whitespacesAndNewlines)
        switch draft.entryType {
        case .activity:
            if trimmedDetails.isEmpty {
                messages["details"] = "Please describe the activity."
            }
            if draft.eyfsArea == nil {
                messages["eyfsArea"] = "Select an EYFS area."
            }
        case .sleep:
            if draft.sleepStart == nil {
                messages["sleepStart"] = "Choose a start time."
            }
            if draft.sleepEnd == nil {
                messages["sleepEnd"] = "Choose an end time."
            }
            if let start = draft.sleepStart, let end = draft.sleepEnd, end <= start {
                messages["sleepEnd"] = "End time must be after start time."
            }
        case .meal:
            if draft.fluidIntakeMl < 0 {
                messages["fluid"] = "Fluid intake cannot be negative."
            }
            if draft.mealDrinkOnly {
                if draft.fluidIntakeMl <= 0 {
                    messages["fluid"] = "Record fluid intake."
                }
            } else {
                if draft.mealSlot == nil {
                    messages["mealSlot"] = "Select a meal slot."
                }
                if draft.mealConsumption == nil {
                    messages["mealConsumption"] = "Select how much was eaten."
                }
                let trimmedFoods = draft.mealFoodItems
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                if trimmedFoods.isEmpty {
                    messages["mealFoodItems"] = "Add at least one food."
                }
            }
            if draft.fluidIntakeMl > 0, draft.drinkType == nil {
                messages["drinkType"] = "Select a drink type."
            }
            if draft.fluidIntakeMl > 0, draft.drinkType == .other {
                let custom = draft.customDrinkType.trimmingCharacters(in: .whitespacesAndNewlines)
                if custom.isEmpty {
                    messages["drinkTypeOther"] = "Enter the drink name."
                }
            }
        case .nappy:
            if draft.nappyType == nil {
                messages["nappyType"] = "Select a nappy outcome."
            }
        case .wellbeing:
            if draft.moodRating == nil {
                messages["mood"] = "Select how the child seemed."
            }
            if trimmedDetails.isEmpty {
                messages["details"] = "Add a short observation."
            }
        case .milestone:
            if draft.eyfsArea == nil {
                messages["eyfsArea"] = "Select an EYFS area."
            }
            if trimmedDetails.isEmpty {
                messages["details"] = "Describe the milestone."
            }
        case .departure, .arrival:
            if trimmedDetails.isEmpty {
                messages["details"] = "Add brief handover notes."
            }
        }
        return messages
    }
}
