//
//  MealConsumption.swift
//  NurseryConnect
//
//  Purpose: How much of a meal a child consumed.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - MealConsumption

/// Portion consumed during a meal log.
enum MealConsumption: String, CaseIterable, Codable, Sendable {
    case all
    case most
    case half
    case little
    case none
    case refused
}
