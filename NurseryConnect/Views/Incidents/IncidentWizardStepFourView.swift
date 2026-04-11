//
//  IncidentWizardStepFourView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 4 (review, regulatory notice, submit/draft actions).
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - IncidentWizardStepFourView

/// Step 4 of the incident wizard: read-only review and submission actions.
struct IncidentWizardStepFourView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel

    let childNameLabel: String
    let witnessSummary: String
    @Binding var submitIssues: [String: String]
    @Binding var didAttemptSubmit: Bool
    @State private var managerConfirmed = false
    @State private var showLearnMore = false

    let onSubmit: () -> Void
    let onSaveDraft: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                summarySection(title: "Child", text: childNameLabel)
                summarySection(title: "Category", text: incidentViewModel.selectedCategory?.displayTitle ?? "—")
                summarySection(title: "Location", text: incidentViewModel.incidentLocation)
                summarySection(title: "Description", text: incidentViewModel.incidentDescription)
                summarySection(title: "Immediate action", text: incidentViewModel.immediateActionTaken)
                summarySection(title: "Witnesses", text: witnessSummary)
                if incidentViewModel.selectedCategory?.isSeriousIncident == true {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Ofsted Notification May Be Required", systemImage: "exclamationmark.triangle.fill")
                            .font(.ncSubheadline)
                            .foregroundStyle(Color.textPrimary)
                        Text("This incident category may require formal Ofsted notification under RIDDOR 2013. The Setting Manager must review and submit the relevant RIDDOR form within 10 days. Use the PDF export to prepare documentation.")
                            .font(.ncBody)
                            .foregroundStyle(Color.textSecondary)
                        DisclosureGroup("Learn More", isExpanded: $showLearnMore) {
                            Text("• Notify manager immediately\n• Keep clear records\n• Submit formal RIDDOR report within 10 days when required")
                                .font(.ncCaption)
                                .foregroundStyle(Color.textSecondary)
                        }
                        .tint(Color.primaryTeal)
                    }
                    .padding()
                    .background(Color.warningAmber.opacity(0.15))
                    .overlay(alignment: .leading) {
                        Rectangle().fill(Color.warningAmber).frame(width: 2)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                    Toggle("I confirm this incident has been reported to the Setting Manager verbally", isOn: $managerConfirmed)
                }
                regulatoryNotice
                if didAttemptSubmit {
                    ForEach(Array(submitIssues.keys), id: \.self) { key in
                        if let message = submitIssues[key] {
                            Text(message)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.alertRed)
                        }
                    }
                }
                NCButton(title: "Submit for Manager Review", icon: "paperplane.fill", variant: .ncPrimary, isDisabled: incidentViewModel.selectedCategory?.isSeriousIncident == true && !managerConfirmed) {
                    onSubmit()
                }
                .accessibilityIdentifier("IncidentSubmitReview")

                NCButton(title: "Save as Draft", icon: "tray.and.arrow.down", variant: .ncSecondary) {
                    onSaveDraft()
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
    }

    private var regulatoryNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.warningAmber)
                    .accessibilityHidden(true)
                Text("Regulatory Notice")
                    .font(.ncSubheadline)
                    .foregroundStyle(Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(
                "Under EYFS statutory requirements, parents must be notified of all incidents on the same day. Submitting this report will flag it for manager review and trigger parent notification."
            )
            .font(.subheadline)
            .foregroundStyle(Color.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color.warningAmber.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }

    /// Renders a single review row as a card.
    private func summarySection(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .ncLabelStyle()
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(text)
                .font(.ncBody)
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .ncGlassCard()
    }
}

#Preview {
    struct Holder: View {
        @State var issues: [String: String] = [:]
        @State var attempted = false
        var body: some View {
            IncidentWizardStepFourView(
                childNameLabel: "Thihansi Gunawardena",
                witnessSummary: "None recorded",
                submitIssues: $issues,
                didAttemptSubmit: $attempted,
                onSubmit: {},
                onSaveDraft: {}
            )
            .environmentObject(IncidentViewModel())
        }
    }
    return Holder()
        .padding()
}

