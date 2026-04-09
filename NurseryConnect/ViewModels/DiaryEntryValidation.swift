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
            if let start = draft.sleepStart, let end = draft.sleepEnd, end <= start {
                messages["sleepEnd"] = "End time must be after start time."
            }
            if draft.sleepStart == nil || draft.sleepEnd == nil {
                messages["sleep"] = "Choose both start and end times."
            }
        case .meal:
            if draft.mealSlot == nil {
                messages["mealSlot"] = "Select a meal slot."
            }
            if draft.mealConsumption == nil {
                messages["mealConsumption"] = "Select how much was eaten."
            }
            if draft.drinkType == nil {
                messages["drinkType"] = "Select a drink type."
            }
            if draft.fluidIntakeMl < 0 {
                messages["fluid"] = "Fluid intake cannot be negative."
            }
        case .nappy:
            if draft.nappyType == nil {
                messages["nappyType"] = "Select a nappy outcome."
            }
        case .wellbeing:
            if draft.moodRating == nil {
                messages["mood"] = "Select how the child seemed."
            }
            if trimmedDetails.count < 10 {
                messages["details"] = "Please add a brief observation (min 10 characters)."
            }
        case .milestone:
            if draft.eyfsArea == nil {
                messages["eyfsArea"] = "Select an EYFS area."
            }
            if trimmedDetails.isEmpty {
                messages["details"] = "Describe the milestone."
            }
            let next = draft.milestoneNextSteps.trimmingCharacters(in: .whitespacesAndNewlines)
            if next.isEmpty {
                messages["nextSteps"] = "Please record next steps for this milestone."
            }
        case .departure, .arrival:
            if trimmedDetails.isEmpty {
                messages["details"] = "Add brief handover notes."
            }
        }
        return messages
    }

    static func warningMessages(
        for draft: DiaryEntryDraft,
        existingEntries: [DiaryEntry],
        showDuplicateWarning: inout Bool
    ) -> [String] {
        var warnings: [String] = []
        if draft.entryType == .meal, draft.fluidIntakeMl == 0, draft.drinkType != nil {
            warnings.append("No fluid intake recorded — please confirm this is correct.")
        }
        if draft.entryType == .sleep, let start = draft.sleepStart, let end = draft.sleepEnd, end > start {
            let duration = end.timeIntervalSince(start)
            if duration < (20 * 60) {
                warnings.append("Sleep duration is under 20 minutes — please confirm.")
            }
            if duration > (4 * 60 * 60) {
                warnings.append("Long sleep duration recorded. Please verify.")
            }
        }
        if existingEntries.contains(where: { entry in
            guard entry.entryType == draft.entryType else { return false }
            return abs(entry.timestamp.timeIntervalSinceNow) <= (10 * 60)
        }) {
            warnings.append("A similar entry was just recorded. Are you adding a duplicate?")
            showDuplicateWarning = true
        }
        return warnings
    }
}
