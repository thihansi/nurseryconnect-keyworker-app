//
//  IncidentViewModel.swift
//  NurseryConnect
//
//  Purpose: Incident list filtering, wizard persistence, and regulatory checks.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import Combine
import Foundation
import SwiftData

// MARK: - IncidentViewModel

/// Central coordinator for incident CRUD, filtering, and wizard state.
@MainActor
final class IncidentViewModel: ObservableObject {
    // MARK: List

    /// Cached incidents for the keyworker.
    @Published private(set) var incidents: [IncidentReport] = []
    /// Active list segmentation.
    @Published var listFilter: IncidentListFilter = .all

    // MARK: Wizard

    /// Zero-based wizard step index.
    @Published var wizardStep: Int = 0
    /// Immutable timestamp shown throughout the wizard.
    @Published var reportAnchorTime: Date = Date()
    /// Selected child identifier.
    @Published var selectedChildId: UUID?
    /// Selected taxonomy value.
    @Published var selectedCategory: IncidentCategory?
    /// Location description within the setting.
    @Published var incidentLocation: String = ""
    /// Narrative of the event.
    @Published var incidentDescription: String = ""
    /// First response description.
    @Published var immediateActionTaken: String = ""
    /// Witness name rows; blanks are ignored on save.
    @Published var witnessNames: [String] = [""]
    /// Tap markers before persistence.
    @Published var markerDrafts: [BodyMapMarkerDraft] = []
    /// When non-nil, wizard updates an existing incident.
    @Published var editingReportId: UUID?

    private(set) var modelContext: ModelContext?

    /// Creates a view model awaiting context binding.
    init() {}

    /// Binds the SwiftData context and performs an initial refresh.
    /// - Parameter context: Environment model context.
    func bind(modelContext context: ModelContext) {
        if modelContext == nil {
            modelContext = context
            refresh()
        }
    }

    /// Reloads incidents from disk newest-first.
    func refresh() {
        guard let modelContext else {
            return
        }
        let descriptor = FetchDescriptor<IncidentReport>(
            sortBy: [SortDescriptor(\IncidentReport.reportedAt, order: .reverse)]
        )
        do {
            incidents = try modelContext.fetch(descriptor)
            var didMigrateLegacyDrafts = false
            for report in incidents where report.statusRaw == "draft" {
                report.statusRaw = IncidentStatus.submittedForReview.rawValue
                didMigrateLegacyDrafts = true
            }
            if didMigrateLegacyDrafts {
                try modelContext.save()
            }
            checkAndTriggerEscalations()
        } catch {
            incidents = []
        }
    }

    /// Applies the selected list filter.
    /// - Returns: Sorted incidents for display.
    func filteredIncidents() -> [IncidentReport] {
        switch listFilter {
        case .all:
            return incidents.sorted { lhs, rhs in
                let lhsPriority = statusPriority(for: lhs)
                let rhsPriority = statusPriority(for: rhs)
                if lhsPriority != rhsPriority {
                    return lhsPriority < rhsPriority
                }
                return lhs.reportedAt > rhs.reportedAt
            }
        case .overdue:
            return incidents.filter { $0.isParentNotificationOverdue || $0.isAcknowledgementOverdue }
        case .awaitingReview:
            return incidents.filter {
                $0.incidentStatus == .submittedForReview ||
                    $0.incidentStatus == .countersigned ||
                    $0.incidentStatus == .parentNotified
            }
        case .resolved:
            return incidents.filter { $0.incidentStatus == .acknowledged }
        }
    }

    private func statusPriority(for report: IncidentReport) -> Int {
        if report.isParentNotificationOverdue { return 0 }
        if report.incidentStatus == .acknowledged { return 2 }
        return 1
    }

    var overdueCount: Int {
        incidents.filter { $0.isParentNotificationOverdue }.count
    }

    /// Counts incidents pending completion for the tab badge.
    func pendingBadgeCount() -> Int {
        incidents.filter { report in
            guard let status = report.incidentStatus else { return false }
            return status == .submittedForReview || status == .countersigned || status == .parentNotified
        }.count
    }

    func checkAndTriggerEscalations() {
        guard let modelContext else { return }
        let needsEscalation = incidents.filter {
            $0.isAcknowledgementOverdue && !$0.hasTriggeredEscalationAlert
        }
        guard !needsEscalation.isEmpty else { return }

        for incident in needsEscalation {
            incident.hasTriggeredEscalationAlert = true
            AppNotificationEvents.post(
                type: .incidentEscalation,
                title: "Escalation Required",
                body: "Incident for \(incident.childName) has not been acknowledged by parent within 4 hours. Manager action required.",
                relatedEntityId: incident.id.uuidString,
                relatedEntityType: .incident
            )
        }
        try? modelContext.save()
    }
    // Wizard, persistence, and export helpers live in `IncidentViewModel+Wizard` and `IncidentViewModel+Persistence`.
}
