//
//  IncidentViewModel+Persistence.swift
//  NurseryConnect
//
//  Purpose: SwiftData persistence and export helpers for incident reports.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import Foundation
import SwiftData

// MARK: - IncidentViewModel + Persistence

extension IncidentViewModel {
    /// Persists wizard content according to intent.
    /// - Parameter intent: Draft or submission path.
    /// - Returns: True when `save()` succeeded.
    @discardableResult
    func persistWizard(intent: IncidentPersistenceIntent) -> Bool {
        guard let modelContext else {
            return false
        }
        let issues = validateRequiredFields()
        if !issues.isEmpty {
            return false
        }
        let childName = resolvedChildName(in: modelContext) ?? "Unknown child"
        let witnesses = sanitizedWitnesses()
        let status: IncidentStatus = .submittedForReview
        if let editingReportId {
            return updateExistingReport(
                id: editingReportId,
                childName: childName,
                witnesses: witnesses,
                status: status,
                modelContext: modelContext
            )
        } else {
            return insertNewReport(
                childName: childName,
                witnesses: witnesses,
                status: status,
                modelContext: modelContext
            )
        }
    }

    /// Submits the wizard for manager review with full validation.
    /// - Returns: True when validation passes and save succeeds.
    @discardableResult
    func submitReport() -> Bool {
        persistWizard(intent: .submitForReview)
    }

    // Report actions and export live in `IncidentViewModel+Actions` and `IncidentViewModel+Export`.
}

// MARK: - Private helpers

private extension IncidentViewModel {
    private func sanitizedWitnesses() -> [String] {
        witnessNames
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func resolvedChildName(in context: ModelContext) -> String? {
        guard let childId = selectedChildId else {
            return nil
        }
        let childUUID = childId
        let predicate = #Predicate<Child> { $0.id == childUUID }
        var descriptor = FetchDescriptor<Child>(predicate: predicate)
        descriptor.fetchLimit = 1
        do {
            let child = try context.fetch(descriptor).first
            return child?.fullName
        } catch {
            return nil
        }
    }

    private func insertNewReport(
        childName: String,
        witnesses: [String],
        status: IncidentStatus,
        modelContext: ModelContext
    ) -> Bool {
        guard let childId = selectedChildId else {
            return false
        }
        guard let category = selectedCategory else {
            return false
        }
        let report = IncidentReport(
            id: UUID(),
            childId: childId,
            childName: childName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: reportAnchorTime,
            incidentCategoryRaw: category.rawValue,
            incidentLocation: incidentLocation.trimmingCharacters(in: .whitespacesAndNewlines),
            incidentDescription: incidentDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            immediateActionTaken: immediateActionTaken.trimmingCharacters(in: .whitespacesAndNewlines),
            witnesses: witnesses,
            statusRaw: status.rawValue,
            parentNotifiedAt: nil,
            isOfstedEscalationRequired: category.isSeriousIncident,
            markers: []
        )
        if report.isOfstedEscalationRequired {
            report.ofstedWorkflowStatusRaw = OfstedWorkflowStatus.pending.rawValue
            report.ofstedTriggeredAt = Date()
            report.riddorFormSummary = buildRIDDORSummary(for: report)
        } else {
            report.ofstedWorkflowStatusRaw = OfstedWorkflowStatus.notRequired.rawValue
        }
        modelContext.insert(report)
        _ = makeMarkers(for: report, context: modelContext)
        do {
            try modelContext.save()
            refresh()
            resetWizard()
            return true
        } catch {
            modelContext.delete(report)
            return false
        }
    }

    private func updateExistingReport(
        id: UUID,
        childName: String,
        witnesses: [String],
        status: IncidentStatus,
        modelContext: ModelContext
    ) -> Bool {
        let targetId = id
        let predicate = #Predicate<IncidentReport> { $0.id == targetId }
        var descriptor = FetchDescriptor<IncidentReport>(predicate: predicate)
        descriptor.fetchLimit = 1
        do {
            guard let report = try modelContext.fetch(descriptor).first else {
                return false
            }
            if let childId = selectedChildId {
                report.childId = childId
            }
            report.childName = childName
            if let category = selectedCategory {
                report.incidentCategoryRaw = category.rawValue
                report.isOfstedEscalationRequired = category.isSeriousIncident
                if report.isOfstedEscalationRequired {
                    report.ofstedWorkflowStatusRaw = OfstedWorkflowStatus.pending.rawValue
                    report.ofstedTriggeredAt = report.ofstedTriggeredAt ?? Date()
                    report.riddorFormSummary = buildRIDDORSummary(for: report)
                } else {
                    report.ofstedWorkflowStatusRaw = OfstedWorkflowStatus.notRequired.rawValue
                    report.ofstedTriggeredAt = nil
                    report.riddorFormSummary = nil
                }
            }
            report.incidentLocation = incidentLocation.trimmingCharacters(in: .whitespacesAndNewlines)
            report.incidentDescription = incidentDescription.trimmingCharacters(in: .whitespacesAndNewlines)
            report.immediateActionTaken = immediateActionTaken.trimmingCharacters(in: .whitespacesAndNewlines)
            report.witnesses = witnesses
            report.statusRaw = status.rawValue
            if report.isOfstedEscalationRequired {
                report.riddorFormSummary = buildRIDDORSummary(for: report)
            }
            let existingMarkers = report.markers
            for marker in existingMarkers {
                modelContext.delete(marker)
            }
            report.markers = []
            _ = makeMarkers(for: report, context: modelContext)
            try modelContext.save()
            refresh()
            resetWizard()
            return true
        } catch {
            return false
        }
    }

    private func makeMarkers(for report: IncidentReport, context: ModelContext) -> [BodyMapMarker] {
        markerDrafts.map { draft in
            let marker = BodyMapMarker(
                id: draft.id,
                xPosition: draft.xPosition,
                yPosition: draft.yPosition,
                sideRaw: draft.side.rawValue,
                note: draft.note,
                incidentReport: report
            )
            context.insert(marker)
            return marker
        }
    }

    private func buildRIDDORSummary(for report: IncidentReport) -> String {
        let category = report.incidentCategory?.displayTitle ?? "Unknown"
        let witnessText = report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", ")
        return """
        RIDDOR Pre-Populated Form
        ─────────────────────────
        Setting: \(AppConstants.currentNurseryName)
        Date of Incident: \(report.reportedAt.formatted(date: .long, time: .shortened))
        Child: \(report.childName)
        Category: \(category)
        Location: \(report.incidentLocation)
        Description: \(report.incidentDescription)
        Immediate Action: \(report.immediateActionTaken)
        Keyworker: \(report.keyworkerName)
        Witnesses: \(witnessText)

        This form must be submitted to Ofsted within 14 days.
        Ref: RIDDOR 2013 / EYFS Statutory Framework 2024
        """
    }
}

