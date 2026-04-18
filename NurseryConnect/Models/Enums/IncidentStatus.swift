//
//  IncidentStatus.swift
//  NurseryConnect
//
//  Purpose: Workflow states for incident reports from submission to acknowledgement.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - IncidentStatus

/// Lifecycle status of an incident report.
enum IncidentStatus: String, CaseIterable, Codable, Sendable {
    case draft
    case submittedForReview
    case countersigned
    case parentNotified
    case acknowledged
}
