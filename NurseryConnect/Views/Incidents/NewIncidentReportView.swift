//
//  NewIncidentReportView.swift
//  NurseryConnect
//
//  Purpose: Four-step incident wizard with body map and regulatory review.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import SwiftData
import SwiftUI
import UIKit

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
    @State private var showSuccessOverlay = false

    private let totalSteps = 4
    private let tabBarClearance: CGFloat = 92

    var body: some View {
        VStack(spacing: Spacing.md) {
            FormStepIndicator(currentStep: incidentViewModel.wizardStep, totalSteps: totalSteps)
                .padding(.top, 8)
            stepContent
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, LayoutConstants.horizontalPadding)
        .background(Color.softBackground)
        .safeAreaInset(edge: .bottom) {
            navigationControls
                .padding(.top, 8)
                .padding(.bottom, tabBarClearance)
                .background(Color.softBackground)
        }
        .navigationTitle("New Incident")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            childListViewModel.refresh()
            if let resumeReport {
                incidentViewModel.loadDraftForEditing(resumeReport)
            } else {
                incidentViewModel.resetWizard()
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: incidentViewModel.wizardStep)
        .overlay {
            if showSuccessOverlay {
                IncidentSuccessOverlayView {
                    showSuccessOverlay = false
                    dismiss()
                }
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
            NCButton(title: "Back", icon: nil, variant: .ncGhost) {
                incidentViewModel.backStep()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(incidentViewModel.wizardStep == 0 ? 0 : 1)
            .allowsHitTesting(incidentViewModel.wizardStep > 0)

            Spacer()

            if incidentViewModel.wizardStep < totalSteps - 1 {
                NCButton(title: "Next", icon: "arrow.right", variant: .ncPrimary, isDisabled: !incidentViewModel.canAdvanceFromCurrentStep()) {
                    UISelectionFeedbackGenerator().selectionChanged()
                    incidentViewModel.advanceStep(totalSteps: totalSteps)
                }
                .frame(maxWidth: 180)
                .accessibilityIdentifier("IncidentWizardNext")
            }
        }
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
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            showSuccessOverlay = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                if showSuccessOverlay {
                    showSuccessOverlay = false
                    dismiss()
                }
            }
        }
    }

    /// Saves a draft via view model and dismisses when successful.
    private func handleSaveDraft() {
        let saved = incidentViewModel.createReport()
        if saved {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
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
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
