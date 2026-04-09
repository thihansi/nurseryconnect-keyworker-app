//
//  NewIncidentReportView.swift
//  NurseryConnect
//
//  Purpose: Four-step incident wizard with body map and regulatory review.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import SwiftData
import SwiftUI

// MARK: - NewIncidentReportView

/// Guided flow for drafting or submitting incidents.
struct NewIncidentReportView: View {
    /// Optional draft being resumed from detail.
    let resumeReport: IncidentReport?
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var bodyMapSide = BodySide.front
    @State private var submitIssues: [String: String] = [:]
    @State private var didAttemptSubmit = false

    private let totalSteps = 4

    var body: some View {
        VStack(spacing: 12) {
            FormStepIndicator(currentStep: incidentViewModel.wizardStep, totalSteps: totalSteps)
                .padding(.top, 8)
            stepContent
            navigationControls
        }
        .padding(.horizontal, LayoutConstants.horizontalPadding)
        .background(Color.softBackground)
        .navigationTitle("New Incident")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 82)
        }
        .onAppear {
            childListViewModel.refresh()
            if let resumeReport {
                incidentViewModel.loadDraftForEditing(resumeReport)
            } else {
                incidentViewModel.resetWizard()
            }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch incidentViewModel.wizardStep {
        case 0:
            IncidentWizardStepOneView()
        case 1:
            IncidentWizardStepTwoView()
        case 2:
            IncidentWizardStepThreeView(bodyMapSide: $bodyMapSide)
        default:
            IncidentWizardStepFourView(
                childNameLabel: childNameLabel,
                witnessSummary: witnessSummary,
                submitIssues: $submitIssues,
                didAttemptSubmit: $didAttemptSubmit,
                onSubmit: handleSubmit,
                onSaveDraft: handleSaveDraft
            )
        }
    }

    private var navigationControls: some View {
        HStack {
            Button("Back") {
                incidentViewModel.backStep()
            }
            .buttonStyle(NCGhostButtonStyle())
            .disabled(incidentViewModel.wizardStep == 0)
            .frame(minHeight: LayoutConstants.minimumTapTarget)

            Spacer()

            if incidentViewModel.wizardStep < totalSteps - 1 {
                Button("Next") {
                    incidentViewModel.advanceStep(totalSteps: totalSteps)
                }
                .buttonStyle(NCPrimaryButtonStyle())
                .disabled(!incidentViewModel.canAdvanceFromCurrentStep())
                .accessibilityIdentifier("IncidentWizardNext")
                .frame(maxWidth: 160, minHeight: LayoutConstants.minimumTapTarget)
            }
        }
        .padding(.bottom, 12)
    }

    private var childNameLabel: String {
        guard let id = incidentViewModel.selectedChildId else {
            return "—"
        }
        return childListViewModel.children.first(where: { $0.id == id })?.fullName ?? "—"
    }

    private var witnessSummary: String {
        let names = incidentViewModel.witnessNames
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return names.isEmpty ? "None recorded" : names.joined(separator: ", ")
    }

    /// Submits the report via view model and dismisses when successful.
    private func handleSubmit() {
        didAttemptSubmit = true
        submitIssues = incidentViewModel.attemptSubmit()
        if submitIssues.isEmpty {
            dismiss()
        }
    }

    /// Saves a draft via view model and dismisses when successful.
    private func handleSaveDraft() {
        let saved = incidentViewModel.createReport()
        if saved {
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        NewIncidentReportView(resumeReport: nil)
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}
