//
//  IncidentReport+Accessors.swift
//  NurseryConnect
//
//  Purpose: Typed accessors for incident enums stored as strings.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - Typed fields

enum IncidentSeverity: String {
    case low
    case moderate
    case high
    case critical
}

enum OfstedWorkflowStatus: String {
    case pending = "pending"
    case submitted = "submitted"
    case notRequired = "not_required"
}

extension IncidentReport {
    /// Canonical spelling for use in app logic.
    /// Backed by legacy persisted property for schema compatibility.
    var isOfstedEscalationRequired: Bool {
        get { isOftedEscalationRequired }
        set { isOftedEscalationRequired = newValue }
    }

    /// Parsed incident category.
    var incidentCategory: IncidentCategory? {
        IncidentCategory(rawValue: incidentCategoryRaw)
    }

    /// Parsed workflow status.
    var incidentStatus: IncidentStatus? {
        IncidentStatus(rawValue: statusRaw)
    }

    var requiresOfstedEscalation: Bool {
        if isOfstedEscalationRequired {
            return true
        }
        guard let incidentCategory else { return false }
        switch incidentCategory {
        case .safeguardingConcern, .allergicReaction, .accidentFirstAid, .medicalIncident:
            return true
        case .accidentMinor, .nearMiss:
            return false
        }
    }

    var complianceDeadline: Date {
        reportedAt.addingTimeInterval(2 * 60 * 60)
    }

    var isParentNotificationOverdue: Bool {
        parentNotifiedAt == nil && Date() > complianceDeadline
    }

    var hoursUntilDeadline: Double {
        complianceDeadline.timeIntervalSinceNow / 3600
    }

    var isAcknowledgementOverdue: Bool {
        guard parentNotifiedAt != nil, acknowledgedAt == nil else { return false }
        return Date() > reportedAt.addingTimeInterval(4 * 60 * 60)
    }

    var isSameDayNotificationBreach: Bool {
        guard let notified = parentNotifiedAt else { return false }
        return !Calendar.current.isDate(notified, inSameDayAs: reportedAt)
    }

    var twoHourDeadline: Date {
        reportedAt.addingTimeInterval(2 * 60 * 60)
    }

    var fourHourDeadline: Date {
        reportedAt.addingTimeInterval(4 * 60 * 60)
    }

    var ofstedWorkflowStatus: OfstedWorkflowStatus? {
        guard let raw = ofstedWorkflowStatusRaw else { return nil }
        return OfstedWorkflowStatus(rawValue: raw)
    }

    var requiresOfstedWorkflow: Bool {
        isOfstedEscalationRequired && ofstedWorkflowStatus != .submitted
    }

    var severity: IncidentSeverity {
        guard let incidentCategory else {
            return .moderate
        }
        switch incidentCategory {
        case .nearMiss:
            return .low
        case .accidentMinor:
            return .moderate
        case .accidentFirstAid, .medicalIncident:
            return .high
        case .safeguardingConcern, .allergicReaction:
            return .critical
        }
    }
}

extension BodyMapMarker {
    /// Parsed silhouette side.
    var bodySide: BodySide? {
        BodySide(rawValue: sideRaw)
    }
}
