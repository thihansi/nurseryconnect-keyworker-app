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
    case draft
    case submitted
    case parentNotified

    /// Conforms to `Identifiable` for pickers.
    var id: String { rawValue }

    /// User-facing segment title.
    var title: String {
        switch self {
        case .all: return "All"
        case .draft: return "Draft"
        case .submitted: return "Submitted"
        case .parentNotified: return "Parent Notified"
        }
    }
}
