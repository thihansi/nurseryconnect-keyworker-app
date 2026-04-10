//
//  DiaryEntryDraft+Presentation.swift
//  NurseryConnect
//
//  Purpose: Centralises non-persistence presentation helpers for diary drafts.
//  Created by Thihansi Gunawardena on 2026-04-16.
//

import Foundation

// MARK: - DiaryEntryDraft + Presentation

extension DiaryEntryDraft {
    /// Computes a human-readable sleep duration text for the current draft.
    /// - Returns: Duration string when both timestamps are present and valid; otherwise nil.
    func ncSleepDurationText() -> String? {
        guard let start = sleepStart, let end = sleepEnd, end > start else {
            return nil
        }
        let minutes = Int(end.timeIntervalSince(start) / 60)
        let hours = minutes / 60
        let remainder = minutes % 60
        return "Duration: \(hours)h \(remainder)m"
    }

    /// Detects whether meal notes or food labels mention any recorded allergen keyword.
    /// - Parameter allergies: Allergy labels recorded on the child profile.
    /// - Returns: True when combined free text contains a keyword match.
    func ncMealConflictDetected(allergies: [String]) -> Bool {
        let foodsText = mealFoodItems
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        let combined = [details, foodsText].joined(separator: " ")
        return combined.ncContainsAnyAllergyKeyword(allergies: allergies)
    }
}

