//
//  MoodRating+ViewExtensions.swift
//  NurseryConnect
//
//  Purpose: View-layer presentation helpers for mood ratings.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import Foundation

// MARK: - MoodRating View Extensions

/// View-specific metadata for mood visuals.
extension MoodRating {
    /// Emoji symbol for quick visual scanning.
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .settled: return "🙂"
        case .unsettled: return "😕"
        case .upset: return "😢"
        case .unwell: return "🤒"
        }
    }

    /// Fraction value used by progress rings.
    var ringFraction: Double {
        switch self {
        case .happy: return 1.0
        case .settled: return 0.8
        case .unsettled: return 0.5
        case .upset: return 0.3
        case .unwell: return 0.2
        }
    }
}
