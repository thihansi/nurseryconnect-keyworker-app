//
//  DiaryEntryType.swift
//  NurseryConnect
//
//  Purpose: Defines persisted diary entry categories for daily care logs.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - DiaryEntryType

/// Categories of diary entries recorded for a child during the day.
enum DiaryEntryType: String, CaseIterable, Codable, Sendable {
    case activity
    case sleep
    case meal
    case nappy
    case wellbeing
    case milestone
    case departure
    case arrival

    /// Types shown when creating a new diary entry (excludes attendance-only categories).
    static var formSelectableCases: [DiaryEntryType] {
        allCases.filter { $0 != .arrival && $0 != .departure }
    }
}
