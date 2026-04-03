//
//  IncidentViewModel+Wizard.swift
//  NurseryConnect
//
//  Purpose: Wizard validation, navigation, and draft hydration for incident reporting.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-16
//

import Foundation

// MARK: - IncidentViewModel + Wizard

extension IncidentViewModel {
    /// Validates fields required before manager submission.
    /// - Returns: Keys mapped to user-visible errors.
    func validateRequiredFields() -> [String: String] {
        var messages: [String: String] = [:]
        if selectedChildId == nil {
            messages["child"] = "Select a child."
        }
        if selectedCategory == nil {
            messages["category"] = "Select a category."
        }
        let location = incidentLocation.trimmingCharacters(in: .whitespacesAndNewlines)
        if location.isEmpty {
            messages["location"] = "Add a location."
        }
        let description = incidentDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        if description.isEmpty {
            messages["description"] = "Describe what happened."
        }
        let immediate = immediateActionTaken.trimmingCharacters(in: .whitespacesAndNewlines)
        if immediate.isEmpty {
            messages["immediateAction"] = "Record immediate actions taken."
        }
        return messages
    }

    /// Resets the wizard for a brand-new report.
    func resetWizard() {
        wizardStep = 0
        reportAnchorTime = Date()
        selectedChildId = nil
        selectedCategory = nil
        incidentLocation = ""
        incidentDescription = ""
        immediateActionTaken = ""
        witnessNames = [""]
        markerDrafts = []
        editingReportId = nil
    }

    /// Returns whether the wizard can advance from its current step.
    /// - Returns: True when required fields for the current step are present.
    func canAdvanceFromCurrentStep() -> Bool {
        switch wizardStep {
        case 0:
            let location = incidentLocation.trimmingCharacters(in: .whitespacesAndNewlines)
            return selectedChildId != nil && selectedCategory != nil && !location.isEmpty
        default:
            return true
        }
    }

    /// Advances the wizard to the next step when allowed.
    /// - Parameter totalSteps: Total step count for clamping.
    func advanceStep(totalSteps: Int) {
        guard canAdvanceFromCurrentStep() else {
            return
        }
        wizardStep = min(wizardStep + 1, max(totalSteps - 1, 0))
    }

    /// Moves the wizard back one step.
    func backStep() {
        wizardStep = max(wizardStep - 1, 0)
    }

    /// Attempts to submit the wizard for manager review.
    /// - Returns: Validation issues keyed by field; empty when submission succeeds.
    func attemptSubmit() -> [String: String] {
        let issues = validateRequiredFields()
        if !issues.isEmpty {
            return issues
        }
        let success = submitReport()
        return success ? [:] : ["submit": "Unable to submit right now. Please try again."]
    }

    /// Hydrates the wizard from an existing draft report.
    /// - Parameter report: Draft row loaded from SwiftData.
    func loadDraftForEditing(_ report: IncidentReport) {
        guard report.incidentStatus == .draft else {
            return
        }
        editingReportId = report.id
        reportAnchorTime = report.reportedAt
        selectedChildId = report.childId
        selectedCategory = report.incidentCategory
        incidentLocation = report.incidentLocation
        incidentDescription = report.incidentDescription
        immediateActionTaken = report.immediateActionTaken
        witnessNames = report.witnesses.isEmpty ? [""] : report.witnesses
        markerDrafts = report.markers.enumerated().map { index, marker in
            let side = marker.bodySide ?? .front
            return BodyMapMarkerDraft(
                id: marker.id,
                xPosition: marker.xPosition,
                yPosition: marker.yPosition,
                side: side,
                note: marker.note,
                displayIndex: index + 1
            )
        }
        wizardStep = 0
    }

    /// Appends a blank witness row.
    func addWitnessRow() {
        witnessNames.append("")
    }

    /// Removes a witness row when more than one exists.
    /// - Parameter index: Index to remove.
    func removeWitnessRow(at index: Int) {
        guard witnessNames.indices.contains(index), witnessNames.count > 1 else {
            return
        }
        witnessNames.remove(at: index)
    }

    /// Adds a numbered marker for the active silhouette.
    /// - Parameters:
    ///   - normalizedPoint: Tap in unit space.
    ///   - side: Active silhouette.
    func addMarker(normalizedPoint: CGPoint, side: BodySide) {
        let nextIndex = markerDrafts.count + 1
        let draft = BodyMapMarkerDraft(
            id: UUID(),
            xPosition: Double(normalizedPoint.x),
            yPosition: Double(normalizedPoint.y),
            side: side,
            note: "",
            displayIndex: nextIndex
        )
        markerDrafts.append(draft)
    }

    /// Clears all tap markers in the wizard.
    func clearMarkers() {
        markerDrafts = []
    }

    /// Updates the note text for a marker.
    /// - Parameters:
    ///   - id: Marker identifier.
    ///   - note: Replacement text.
    func updateMarkerNote(id: UUID, note: String) {
        guard let index = markerDrafts.firstIndex(where: { $0.id == id }) else {
            return
        }
        markerDrafts[index].note = note
    }
}

