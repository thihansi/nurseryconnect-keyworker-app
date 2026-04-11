//
//  IncidentViewModel+ChildCard.swift
//  NurseryConnect
//
//  Purpose: Incident visibility flags for roster cards.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import Foundation

extension IncidentViewModel {
    /// True when the child has an incident awaiting completion or manager review.
    func hasUnresolvedIncident(for childId: UUID) -> Bool {
        incidents.contains { report in
            guard report.childId == childId, let status = report.incidentStatus else {
                return false
            }
            return status == .submittedForReview || status == .countersigned || status == .parentNotified
        }
    }
}
