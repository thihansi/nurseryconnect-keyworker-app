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
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var bodyMapSide = BodySide.front
    @State private var submitIssues: [String: String] = [:]
    @State private var didAttemptSubmit = false
    @State private var showSuccessOverlay = false
    @State private var isKeyboardVisible = false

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
            .safeAreaInset(edge: .bottom) {
                if !isKeyboardVisible {
                    navigationControls
                        .padding(.top, 8)
                        .padding(.bottom, proxy.safeAreaInsets.bottom + Spacing.md)
                        .background(Color.softBackground)
                }
            }
        }
        .navigationTitle("New Incident")
        .navigationBarTitleDisplayMode(.inline)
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
                onSubmit: handleSubmit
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
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    incidentViewModel.advanceStep(totalSteps: totalSteps)
                }
                label: {
                    HStack(spacing: Spacing.sm) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Next")
                            .font(.ncSubheadline)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .padding(.horizontal, Spacing.lg)
                    .foregroundStyle(.white)
                    .background(
                        LinearGradient(
                            colors: nextEnabled
                                ? [Color(hex: "#7B68EE"), Color(hex: "#5A4FCF")]
                                : [Color(hex: "#B8B0F7"), Color(hex: "#A9A2F0")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
                            .stroke(Color.white.opacity(nextEnabled ? 0.28 : 0.18), lineWidth: 1)
                    }
                    .shadow(color: Color(hex: "#7B68EE").opacity(nextEnabled ? 0.32 : 0.12), radius: 10, x: 0, y: 4)
                }
                .buttonStyle(.plain)
                .disabled(!nextEnabled)
                .opacity(nextEnabled ? 1 : 0.9)
                .frame(maxWidth: 180)
                .accessibilityIdentifier("IncidentWizardNext")
            }
        }
    }

    private var nextEnabled: Bool {
        incidentViewModel.canAdvanceFromCurrentStep()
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

}

#Preview {
    NavigationStack {
        NewIncidentReportView()
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(ChildListViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
