//
//  DiaryEntryType+ViewExtensions.swift
//  NurseryConnect
//
//  Purpose: View-layer presentation helpers for diary entry types.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryEntryType View Extensions

/// View-specific style metadata for `DiaryEntryType`.
extension DiaryEntryType {
    /// Accent color used in cards and badges.
    var accentColor: Color {
        switch self {
        case .activity: return .blue
        case .sleep: return .indigo
        case .meal: return .orange
        case .nappy: return .green
        case .wellbeing: return .pink
        case .milestone: return .purple
        case .departure: return .teal
        case .arrival: return .mint
        }
    }

    /// SF Symbol icon name for the entry type.
    var icon: String {
        switch self {
        case .activity: return "figure.play"
        case .sleep: return "bed.double.fill"
        case .meal: return "fork.knife"
        case .nappy: return "drop.fill"
        case .wellbeing: return "heart.fill"
        case .milestone: return "star.fill"
        case .departure: return "arrow.right.circle.fill"
        case .arrival: return "arrow.left.circle.fill"
        }
    }

    /// Display label used in entry cards.
    var label: String {
        switch self {
        case .activity: return "Activity"
        case .sleep: return "Sleep"
        case .meal: return "Meal"
        case .nappy: return "Nappy"
        case .wellbeing: return "Wellbeing"
        case .milestone: return "Milestone"
        case .departure: return "Departure"
        case .arrival: return "Arrival"
        }
    }
}
