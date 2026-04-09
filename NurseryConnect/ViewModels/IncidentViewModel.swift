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
    /// True when a draft is older than the regulatory reminder window.
    @Published var showDraftStaleBanner = false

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
        } catch {
            incidents = []
        }
        updateStaleDraftBanner()
    }

    /// Applies the selected list filter.
    /// - Returns: Sorted incidents for display.
    func filteredIncidents() -> [IncidentReport] {
        let calendar = Calendar.current
        let today = Date()
        switch listFilter {
        case .all:
            return incidents
        case .today:
            return incidents.filter { $0.reportedAt.ncIsSameDay(as: today, calendar: calendar) }
        case .pendingReview:
            return incidents.filter { report in
                guard let status = report.incidentStatus else {
                    return false
                }
                return status == .draft || status == .submittedForReview
            }
        case .overdue:
            return incidents.filter { isOverdueWithoutParentNotification($0) }
        }
    }

    /// Counts draft incidents for the tab badge.
    /// - Returns: Draft-only count.
    func draftBadgeCount() -> Int {
        incidents.filter { $0.incidentStatus == .draft }.count
    }

    /// Counts incidents overdue for parent notification (>4 hours).
    func overdueIncidentCount(now: Date = Date()) -> Int {
        incidents.filter { isOverdueWithoutParentNotification($0, now: now) }.count
    }

    /// Detects drafts older than one hour for the regulatory banner.
    /// - Returns: True when at least one stale draft exists.
    func draftExceedsOneHour(now: Date = Date()) -> Bool {
        let windowSeconds = LayoutConstants.draftIncidentStaleHours * 60 * 60
        let threshold = now.addingTimeInterval(-windowSeconds)
        return incidents.contains { report in
            guard report.incidentStatus == .draft else {
                return false
            }
            return report.reportedAt < threshold
        }
    }

    /// Refreshes the banner flag from persisted incidents.
    func updateStaleDraftBanner() {
        showDraftStaleBanner = draftExceedsOneHour()
    }

    private func isOverdueWithoutParentNotification(_ report: IncidentReport, now: Date = Date()) -> Bool {
        guard report.parentNotifiedAt == nil else { return false }
        guard report.incidentStatus == .submittedForReview || report.incidentStatus == .parentNotified else { return false }
        return now.timeIntervalSince(report.reportedAt) > (4 * 60 * 60)
    }
    // Wizard, persistence, and export helpers live in `IncidentViewModel+Wizard` and `IncidentViewModel+Persistence`.
}
