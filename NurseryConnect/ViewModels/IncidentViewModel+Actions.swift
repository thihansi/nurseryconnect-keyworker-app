//
//  IncidentViewModel+Actions.swift
//  NurseryConnect
//
//  Purpose: Exposes workflow actions triggered from incident detail screens.
//  Created by Thihansi Gunawardena on 2026-04-16.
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
        guard report.incidentStatus == .countersigned else {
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

    @discardableResult
    func countersignReport(report: IncidentReport, countersignerName: String = "Room Leader (Simulated)") -> Bool {
        guard let modelContext else {
            return false
        }
        guard report.incidentStatus == .submittedForReview else {
            return false
        }
        report.countersignedAt = Date()
        report.countersignerName = countersignerName
        report.statusRaw = IncidentStatus.countersigned.rawValue
        do {
            try modelContext.save()
            refresh()
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func acknowledgeReport(report: IncidentReport) -> Bool {
        guard let modelContext else {
            return false
        }
        guard report.incidentStatus == .parentNotified else {
            return false
        }
        report.acknowledgedAt = Date()
        report.statusRaw = IncidentStatus.acknowledged.rawValue
        do {
            try modelContext.save()
            refresh()
            return true
        } catch {
            return false
        }
    }
}

