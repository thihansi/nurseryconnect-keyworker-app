//
//  IncidentViewModel+Actions.swift
//  NurseryConnect
//
//  Purpose: Exposes workflow actions triggered from incident detail screens.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-16
//

import Foundation
import SwiftData

// MARK: - IncidentViewModel + Actions

extension IncidentViewModel {
    /// Simulates parent notification for a submitted incident.
    /// - Parameter report: Target incident.
    /// - Returns: True when persistence succeeds.
    @discardableResult
    func markParentNotified(report: IncidentReport) -> Bool {
        guard let modelContext else {
            return false
        }
        guard report.incidentStatus == .submittedForReview else {
            return false
        }
        report.parentNotifiedAt = Date()
        report.statusRaw = IncidentStatus.parentNotified.rawValue
        do {
            try modelContext.save()
            refresh()
            return true
        } catch {
            return false
        }
    }
}

