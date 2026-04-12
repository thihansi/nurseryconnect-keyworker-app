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
    @Binding var selectedRootTab: Int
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
    @State private var showNotifications = false

    private let totalSteps = 4
    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: Spacing.md) {
                FormStepIndicator(currentStep: incidentViewModel.wizardStep, totalSteps: totalSteps)
                    .padding(.top, 8)
                stepContent
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, LayoutConstants.horizontalPadding)
            .background(Color.softBackground)
        }
        .safeAreaInset(edge: .bottom) {
            if incidentViewModel.wizardStep == totalSteps - 1, !isKeyboardVisible, !showSuccessOverlay {
                NCButton(
                    title: "Submit for Manager Review",
                    icon: "paperplane.fill",
                    variant: .ncPrimary,
                    isDisabled: isSubmitDisabled
                ) {
                    handleSubmit()
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
                        .stroke(Color.ncPrimaryPressed.opacity(0.95), lineWidth: 2)
                }
                .accessibilityIdentifier("IncidentSubmitReview")
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.bottom, 122)
                .background(Color.clear)
            }
        }
        .navigationTitle("New Incident")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(incidentViewModel.wizardStep > 0)
        .toolbar(showSuccessOverlay ? .hidden : .visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                if incidentViewModel.wizardStep > 0 {
                    Button {
                        incidentViewModel.backStep()
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                            .labelStyle(.titleAndIcon)
                    }
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.primaryTeal)
                    .accessibilityIdentifier("IncidentWizardBack")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if incidentViewModel.wizardStep < totalSteps - 1 {
                    Button("Next") {
                        UISelectionFeedbackGenerator().selectionChanged()
                        incidentViewModel.advanceStep(totalSteps: totalSteps)
                    }
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.primaryTeal)
                    .disabled(!incidentViewModel.canAdvanceFromCurrentStep())
                    .opacity(incidentViewModel.canAdvanceFromCurrentStep() ? 1.0 : 0.45)
                    .accessibilityIdentifier("IncidentWizardNext")
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onAppear {
            childListViewModel.refresh()
            incidentViewModel.resetWizard()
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
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: incidentViewModel.wizardStep)
        .nurseryNavBar(
            notificationCount: notificationsViewModel.unreadCount,
            initials: keyworkerInitials,
            nurseryName: AppConstants.currentNurseryName,
            isRootScreen: false,
            onNotifications: { showNotifications = true },
            onProfile: { selectedRootTab = 2 }
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(selectedRootTab: $selectedRootTab)
        }
        .overlay {
            if showSuccessOverlay {
                IncidentSuccessOverlayView()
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
            showSuccessOverlay = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                if showSuccessOverlay {
                    showSuccessOverlay = false
                    dismiss()
                }
            }
        }
    }

    private var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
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
        NewIncidentReportView(selectedRootTab: .constant(1))
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .environmentObject(NotificationsViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
