//
//  IncidentListFilter.swift
//  NurseryConnect
//
//  Purpose: Segmented control options for the incident list screen.
//  Created by Thihansi Gunawardena on 2026-03-25.
//

import Foundation

// MARK: - IncidentListFilter

/// High-level filters for incident reporting queues.
enum IncidentListFilter: String, CaseIterable, Identifiable {
    case all
    case awaitingReview
    case overdue
    case resolved

    /// Conforms to `Identifiable` for pickers.
    var id: String { rawValue }

    /// User-facing segment title.
    var title: String {
        switch self {
        case .all: return "All"
        case .awaitingReview: return "Awaiting Review"
        case .overdue: return "Overdue"
        case .resolved: return "Resolved"
        }
    }
}
