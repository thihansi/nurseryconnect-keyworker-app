//
//  IncidentPersistenceIntent.swift
//  NurseryConnect
//
//  Purpose: Defines whether the incident wizard saves a draft or submits for review.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-16
//

import Foundation

// MARK: - IncidentPersistenceIntent

/// Whether the wizard should save quietly or escalate for review.
enum IncidentPersistenceIntent {
    /// Saves as a draft with minimal required fields.
    case saveDraft
    /// Submits for manager review with full validation.
    case submitForReview
}

