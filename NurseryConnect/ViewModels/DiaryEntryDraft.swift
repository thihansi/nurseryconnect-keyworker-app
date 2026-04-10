//
//  DiaryEntryDraft.swift
//  NurseryConnect
//
//  Purpose: Transient payload assembled in the add-diary sheet before persistence.
//  Created by Thihansi Gunawardena on 2026-03-23.
//

import Foundation

// MARK: - DiaryEntryDraft

/// In-memory diary form values separate from SwiftData entities.
struct DiaryEntryDraft {
    /// Target child.
    var childId: UUID
    /// Selected diary category.
    var entryType: DiaryEntryType
    /// Primary narrative or notes.
    var details: String
    /// Optional learning area.
    var eyfsArea: EYFSArea?
    /// Activity type for EYFS observation logs.
    var activityType: String?
    /// Activity setting (`indoors` or `outdoors`).
    var activitySetting: String?
    /// Optional activity duration in minutes.
    var activityDurationMinutes: Int?
    /// Optional mood for wellbeing.
    var moodRating: MoodRating?
    /// Meal slot when logging food.
    var mealSlot: MealSlot?
    /// Portion eaten.
    var mealConsumption: MealConsumption?
    /// Fluid intake in millilitres.
    var fluidIntakeMl: Int
    /// Drink served with the meal.
    var drinkType: DrinkType?
    /// Custom drink label when drink type is `.other`.
    var customDrinkType: String
    /// Sleep start time.
    var sleepStart: Date?
    /// Sleep end time.
    var sleepEnd: Date?
    /// Nappy outcome.
    var nappyType: NappyChangeType?
    /// Extra notes for nappy entries.
    var nappyNotes: String
    /// Follow-up planning for milestones.
    var milestoneNextSteps: String
    /// Development Matters age band for milestones.
    var milestoneAgeBand: String?
    /// Milestone achievement level.
    var milestoneLevel: String?
    /// Short milestone statement.
    var milestoneTitle: String?
    /// Labels for foods eaten (meal entries, not drink-only).
    var mealFoodItems: [String]
    /// When true, only drink and fluids are logged (no solid food list or slot/consumption).
    var mealDrinkOnly: Bool

    /// Builds an empty draft for a child and type.
    /// - Parameters:
    ///   - childId: Child receiving the log.
    ///   - entryType: Initial type selection.
    /// - Returns: Draft with safe defaults.
    static func empty(childId: UUID, entryType: DiaryEntryType) -> DiaryEntryDraft {
        let now = Date()
        let calendar = Calendar.current
        let sleepStartDefault = calendar.date(byAdding: .hour, value: -1, to: now) ?? now
        let sleepEndDefault = now
        return DiaryEntryDraft(
            childId: childId,
            entryType: entryType,
            details: "",
            eyfsArea: nil,
            activityType: nil,
            activitySetting: nil,
            activityDurationMinutes: nil,
            moodRating: nil,
            mealSlot: .lunch,
            mealConsumption: .most,
            fluidIntakeMl: 0,
            drinkType: .water,
            customDrinkType: "",
            sleepStart: entryType == .sleep ? sleepStartDefault : now,
            sleepEnd: entryType == .sleep ? sleepEndDefault : now,
            nappyType: .wet,
            nappyNotes: "",
            milestoneNextSteps: "",
            milestoneAgeBand: nil,
            milestoneLevel: nil,
            milestoneTitle: nil,
            mealFoodItems: [],
            mealDrinkOnly: false
        )
    }
}
