//
//  DiaryEntryType.swift
//  NurseryConnect
//
//  Purpose: Defines persisted diary entry categories for daily care logs.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation
import SwiftUI

// MARK: - DiaryEntryType

/// Categories of diary entries recorded for a child during the day.
enum DiaryEntryType: String, CaseIterable, Codable, Sendable {
    // Legacy categories kept for backward compatibility with existing rows/forms.
    case activity
    case sleep
    case meal
    case nappy
    case wellbeing
    case milestone
    case departure
    case arrival
    // New schedule-oriented categories.
    case nappyChange
    case moodCheckIn
    case incident
}

// MARK: - DiaryEntryType Presentation

extension DiaryEntryType {
    /// Background card color for schedule deck visuals.
    var cardColor: Color {
        switch self {
        case .nappyChange, .nappy:
            return Color(hex: "#FFB3C6")
        case .meal:
            return Color(hex: "#FFE599")
        case .sleep:
            return Color(hex: "#B3D9FF")
        case .activity:
            return Color(hex: "#B3F0C8")
        case .moodCheckIn, .wellbeing:
            return Color(hex: "#D9B3FF")
        case .incident:
            return Color(hex: "#FFD9B3")
        case .milestone:
            return Color(hex: "#E5D3FF")
        case .arrival, .departure:
            return Color(hex: "#CDEEEF")
        }
    }

    /// Symbol used for cards and chips.
    var iconName: String {
        switch self {
        case .nappyChange, .nappy:
            return "drop.fill"
        case .meal:
            return "fork.knife"
        case .sleep:
            return "moon.zzz.fill"
        case .activity:
            return "figure.play"
        case .moodCheckIn:
            return "face.smiling"
        case .wellbeing:
            return "heart.fill"
        case .incident:
            return "exclamationmark.triangle.fill"
        case .milestone:
            return "star.fill"
        case .arrival:
            return "arrow.left.circle.fill"
        case .departure:
            return "arrow.right.circle.fill"
        }
    }

    /// Human-readable title for UI labels.
    var displayTitle: String {
        switch self {
        case .nappyChange, .nappy:
            return "Nappy Change"
        case .meal:
            return "Meal"
        case .sleep:
            return "Sleep"
        case .activity:
            return "Activity"
        case .moodCheckIn:
            return "Mood Check-in"
        case .wellbeing:
            return "Wellbeing"
        case .incident:
            return "Incident"
        case .milestone:
            return "Milestone"
        case .arrival:
            return "Arrival"
        case .departure:
            return "Departure"
        }
    }
}
