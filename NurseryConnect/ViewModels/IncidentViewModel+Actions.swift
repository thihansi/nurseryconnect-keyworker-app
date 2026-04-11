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
    enum IncidentTransitionError: LocalizedError {
        case invalidTransition
        case missingContext
        case saveFailed

        var errorDescription: String? {
            switch self {
            case .invalidTransition:
                return "This action is not available for the report's current status."
            case .missingContext:
                return "Unable to access data context."
            case .saveFailed:
                return "Could not save changes. Please try again."
            }
        }
    }

    private func canTransition(from: IncidentStatus?, to target: IncidentStatus) -> Bool {
        switch (from, target) {
        case (.submittedForReview, .countersigned),
             (.countersigned, .parentNotified),
             (.parentNotified, .acknowledged):
            return true
        default:
            return false
        }
    }
    /// Simulates parent notification for a submitted incident.
    /// - Parameter report: Target incident.
    /// - Returns: True when persistence succeeds.
    @discardableResult
    func markParentNotified(report: IncidentReport) -> Bool {
        (try? markParentNotifiedOrThrow(report: report)) != nil
    }

    func markParentNotifiedOrThrow(report: IncidentReport) throws {
        guard let modelContext else { throw IncidentTransitionError.missingContext }
        guard canTransition(from: report.incidentStatus, to: .parentNotified) else {
            throw IncidentTransitionError.invalidTransition
        }
        report.parentNotifiedAt = Date()
        report.statusRaw = IncidentStatus.parentNotified.rawValue
        do {
            try modelContext.save()
            refresh()
        } catch {
            throw IncidentTransitionError.saveFailed
        }
    }

    @discardableResult
    func countersignReport(report: IncidentReport, countersignerName: String = "Room Leader (Simulated)") -> Bool {
        (try? countersignReportOrThrow(report: report, countersignerName: countersignerName)) != nil
    }

    func countersignReportOrThrow(report: IncidentReport, countersignerName: String = "Room Leader (Simulated)") throws {
        guard let modelContext else { throw IncidentTransitionError.missingContext }
        guard canTransition(from: report.incidentStatus, to: .countersigned) else {
            throw IncidentTransitionError.invalidTransition
        }
        report.countersignedAt = Date()
        report.countersignerName = countersignerName
        report.statusRaw = IncidentStatus.countersigned.rawValue
        do {
            try modelContext.save()
            refresh()
        } catch {
            throw IncidentTransitionError.saveFailed
        }
    }

    @discardableResult
    func acknowledgeReport(report: IncidentReport) -> Bool {
        (try? acknowledgeReportOrThrow(report: report)) != nil
    }

    func acknowledgeReportOrThrow(report: IncidentReport) throws {
        guard let modelContext else { throw IncidentTransitionError.missingContext }
        guard canTransition(from: report.incidentStatus, to: .acknowledged) else {
            throw IncidentTransitionError.invalidTransition
        }
        report.acknowledgedAt = Date()
        report.statusRaw = IncidentStatus.acknowledged.rawValue
        do {
            try modelContext.save()
            refresh()
        } catch {
            throw IncidentTransitionError.saveFailed
        }
    }
}

