//
//  ChildCardModels.swift
//  NurseryConnect
//
//  Purpose: Presentation models for the My Children roster card.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - Activity type

/// Care categories shown on the roster activity strip (maps from `DiaryEntryType` aggregates).
enum ActivityType: Int, CaseIterable, Hashable, Sendable {
    case meal
    case sleep
    case nappy
    case outdoorPlay
    case learningActivity
    case wellbeing

    /// Left-to-right order on the roster card (learning before outdoor).
    static let stripOrder: [ActivityType] = [
        .meal, .sleep, .nappy, .learningActivity, .outdoorPlay, .wellbeing
    ]
}

// MARK: - Daily activity

/// One slot on the activity strip for the selected calendar day.
struct DailyActivity: Equatable, Sendable {
    let type: ActivityType
    let count: Int
    let isCompleted: Bool
    let lastLoggedAt: Date?
}

// MARK: - Card profile

/// Immutable snapshot for `ChildCardView` — keeps SwiftData `Child` model separate from card state.
struct ChildCardProfile: Identifiable {
    let id: UUID
    let name: String
    let ageYears: Int
    let ageMonths: Int
    let roomName: String
    let avatarColor: Color
    let isPresent: Bool
    let hasAllergy: Bool
    let hasPhotoConsent: Bool
    let hasActiveIncident: Bool
    let activities: [DailyActivity]

    init(child: Child, summary: ChildDailySummary?, hasActiveIncident: Bool) {
        let calendar = Calendar.current
        let comps = calendar.dateComponents([.year, .month], from: child.dateOfBirth, to: Date())
        self.id = child.id
        self.name = child.preferredName.isEmpty ? child.fullName : child.preferredName
        self.ageYears = max(comps.year ?? 0, 0)
        self.ageMonths = max(comps.month ?? 0, 0)
        self.roomName = child.roomName
        self.avatarColor = Color.ncFromProfileHex(child.profileColorHex)
        self.isPresent = summary?.isCheckedIn ?? false
        self.hasAllergy = !child.allergies.isEmpty
        self.hasPhotoConsent = child.hasPhotographyConsent
        self.hasActiveIncident = hasActiveIncident
        self.activities = summary?.activities ?? Self.makeEmptyActivities()
    }

    private static func makeEmptyActivities() -> [DailyActivity] {
        ActivityType.stripOrder.map {
            DailyActivity(type: $0, count: 0, isCompleted: false, lastLoggedAt: nil)
        }
    }
}

/// Alias for documentation/checklist wording (“child card snapshot”) without colliding with SwiftData `Child`.
typealias ChildCardSnapshot = ChildCardProfile

// MARK: - Activity styling (brand colours from Assets)

extension ActivityType {
    /// SF Symbol name, brand tint, and short label for UI.
    var cardVisual: (icon: String, color: Color, label: String) {
        switch self {
        case .meal:
            return ("fork.knife", .nurseryPeach, "Meal")
        case .sleep:
            return ("moon.zzz", .nurserySky, "Sleep")
        case .nappy:
            return ("drop.fill", .primaryTeal, "Nappy")
        case .outdoorPlay:
            return ("leaf.fill", .successGreen, "Outdoor")
        case .learningActivity:
            return ("puzzlepiece.fill", .nurseryBlossom, "Activity")
        case .wellbeing:
            return ("heart.text.square.fill", .warningAmber, "Mood")
        }
    }
}

// MARK: - Relative time

/// Human-readable elapsed time for footer timestamps on roster cards.
func relativeTimeString(from date: Date, relativeTo now: Date = Date()) -> String {
    let interval = now.timeIntervalSince(date)
    if interval < 60 {
        return "just now"
    }
    let minutesTotal = Int(interval / 60)
    if minutesTotal < 60 {
        return minutesTotal == 1 ? "1 min ago" : "\(minutesTotal) min ago"
    }
    let hours = minutesTotal / 60
    if hours < 24 {
        return hours == 1 ? "1h ago" : "\(hours)h ago"
    }
    let days = hours / 24
    return days == 1 ? "1d ago" : "\(days)d ago"
}
