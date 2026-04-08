//
//  IncidentReport+Accessors.swift
//  NurseryConnect
//
//  Purpose: Typed accessors for incident enums stored as strings.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - Typed fields

extension IncidentReport {
    /// Parsed incident category.
    var incidentCategory: IncidentCategory? {
        IncidentCategory(rawValue: incidentCategoryRaw)
    }

    /// Parsed workflow status.
    var incidentStatus: IncidentStatus? {
        IncidentStatus(rawValue: statusRaw)
    }
}

extension BodyMapMarker {
    /// Parsed silhouette side.
    var bodySide: BodySide? {
        BodySide(rawValue: sideRaw)
    }
}
