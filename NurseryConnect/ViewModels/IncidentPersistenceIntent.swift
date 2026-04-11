//
//  IncidentPersistenceIntent.swift
//  NurseryConnect
//
//  Purpose: Defines whether the incident wizard saves a draft or submits for review.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import Foundation

// MARK: - IncidentPersistenceIntent

/// Incident persistence action.
enum IncidentPersistenceIntent {
    /// Submits for manager review with full validation.
    case submitForReview
}

