//
//  NewIncidentReportView.swift
//  NurseryConnect
//
//  Purpose: Three-step incident wizard with body map and regulatory review.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import SwiftData
import SwiftUI
import UIKit

// MARK: - NewIncidentReportView

/// Guided flow for drafting or submitting incidents.
struct NewIncidentReportView: View {
    @Binding var selectedRootTab: Int
    @Binding var isIncidentFlowActive: Bool
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var bodyMapSide = BodySide.front
    @State private var submitIssues: [String: String] = [:]
    @State private var didAttemptSubmit = false
    @State private var showSuccessOverlay = false
    @State private var isKeyboardVisible = false
    @State private var managerConfirmed = false
    @State private var submitPressed = false

    private let totalSteps = 3

    var body: some View {
        GeometryReader { _ in
            VStack(spacing: IncidentUI.sectionSpacing) {
                FormStepIndicator(
                    currentStep: incidentViewModel.wizardStep,
                    totalSteps: totalSteps,
                    stepTitle: currentStepTitle
                )
                .padding(.top, 8)
                stepContent
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, 16)
            .background(Color.ncBackground)
        }
        .safeAreaInset(edge: .bottom) {
            if incidentViewModel.wizardStep == totalSteps - 1, !showSuccessOverlay {
                Button {
                    handleSubmit()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "paperplane.fill")
                        Text("Submit for Manager Review")
                    }
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#8E82F4"), Color(hex: "#7165E8")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(isSubmitDisabled ? 0.4 : 1)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color(hex: "#8E82F4").opacity(0.16), radius: 8, x: 0, y: 4)
                }
                .scaleEffect(submitPressed && !isSubmitDisabled ? 0.97 : 1)
                .animation(.spring(response: 0.22, dampingFraction: 0.75), value: submitPressed)
                .disabled(isSubmitDisabled)
                ._onButtonGesture(
                    pressing: { pressing in
                        submitPressed = pressing
                    },
                    perform: {}
                )
                .accessibilityIdentifier("IncidentSubmitReview")
                .padding(.horizontal, 16)
                .padding(.bottom, 122)
            }
        }
        .navigationTitle("New Incident")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(incidentViewModel.wizardStep > 0)
        .toolbar(showSuccessOverlay || isKeyboardVisible ? .hidden : .visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if incidentViewModel.wizardStep > 0 {
                    Button {
                        incidentViewModel.backStep()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color.ncPrimary)
                            .frame(width: 36, height: 36)
                            .background(Color.ncSurface, in: Circle())
                            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityIdentifier("IncidentWizardBack")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if incidentViewModel.wizardStep < totalSteps - 1 {
                    Button {
                        UISelectionFeedbackGenerator().selectionChanged()
                        incidentViewModel.advanceStep(totalSteps: totalSteps)
                    } label: {
                        Text("Next")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(Color.ncPrimary, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(!incidentViewModel.canAdvanceFromCurrentStep())
                    .opacity(incidentViewModel.canAdvanceFromCurrentStep() ? 1.0 : 0.45)
                    .accessibilityIdentifier("IncidentWizardNext")
                }
            }
        }
        .onAppear {
            childListViewModel.refresh()
            incidentViewModel.resetWizard()
            isIncidentFlowActive = true
        }
        .onDisappear {
            isIncidentFlowActive = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            withAnimation(.easeInOut(duration: 0.2)) {
                isKeyboardVisible = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeInOut(duration: 0.2)) {
                isKeyboardVisible = false
            }
        }
        .onChange(of: incidentViewModel.wizardStep) { _, newStep in
            if newStep == totalSteps - 1 {
                // Ensure submit CTA isn't accidentally suppressed after step transitions.
                isKeyboardVisible = false
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: incidentViewModel.wizardStep)
        .overlay {
            if showSuccessOverlay {
                IncidentSuccessOverlayView()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch incidentViewModel.wizardStep {
        case 0:
            IncidentWizardStepOneView(
                submitIssues: $submitIssues,
                didAttemptSubmit: $didAttemptSubmit
            )
        case 1:
            IncidentWizardStepThreeView(bodyMapSide: $bodyMapSide)
        default:
            IncidentWizardStepFourView(
                childNameLabel: childNameLabel,
                witnessSummary: witnessSummary,
                submitIssues: $submitIssues,
                didAttemptSubmit: $didAttemptSubmit,
                managerConfirmed: $managerConfirmed
            )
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

    private var isSubmitDisabled: Bool {
        incidentViewModel.selectedCategory?.isSeriousIncident == true && !managerConfirmed
    }

    private var currentStepTitle: String {
        switch incidentViewModel.wizardStep {
        case 0: return "Basics & Details"
        case 1: return "Body Map"
        default: return "Review & Submit"
        }
    }

    /// Submits the report via view model and dismisses when successful.
    private func handleSubmit() {
        didAttemptSubmit = true
        submitIssues = incidentViewModel.attemptSubmit()
        if submitIssues.isEmpty {
            notificationsViewModel.addNotification(
                AppNotification(
                    id: UUID(),
                    type: .incidentSubmitted,
                    title: "Incident submitted",
                    body: "A new incident report was submitted for manager review.",
                    timestamp: Date(),
                    isRead: false,
                    relatedEntityId: latestSubmittedIncidentId?.uuidString,
                    relatedEntityType: .incident
                )
            )
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.easeOut(duration: 0.18)) {
                showSuccessOverlay = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                if showSuccessOverlay {
                    withAnimation(.easeIn(duration: 0.14)) {
                        showSuccessOverlay = false
                    }
                    dismiss()
                }
            }
        }
    }

    private var latestSubmittedIncidentId: UUID? {
        incidentViewModel.incidents
            .filter { $0.keyworkerName == AppConstants.currentKeyworkerName }
            .max(by: { $0.reportedAt < $1.reportedAt })?
            .id
    }

}

#Preview {
    NavigationStack {
        NewIncidentReportView(selectedRootTab: .constant(1), isIncidentFlowActive: .constant(true))
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .environmentObject(NotificationsViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
