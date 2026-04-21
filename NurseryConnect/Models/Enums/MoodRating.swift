//
//  MoodRating.swift
//  NurseryConnect
//
//  Purpose: Mood scale for wellbeing diary entries.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - MoodRating

/// Subjective mood observations for wellbeing logging.
enum MoodRating: String, CaseIterable, Codable, Sendable {
    case happy
    case settled
    case unsettled
    case upset
    case unwell
}
