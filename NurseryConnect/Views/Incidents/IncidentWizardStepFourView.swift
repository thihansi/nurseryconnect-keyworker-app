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

    let onSubmit: () -> Void
    let onSaveDraft: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summarySection(title: "Child", text: childNameLabel)
                summarySection(title: "Category", text: incidentViewModel.selectedCategory?.displayTitle ?? "—")
                summarySection(title: "Location", text: incidentViewModel.incidentLocation)
                summarySection(title: "Description", text: incidentViewModel.incidentDescription)
                summarySection(title: "Immediate action", text: incidentViewModel.immediateActionTaken)
                summarySection(title: "Witnesses", text: witnessSummary)
                regulatoryNotice
                complianceChecklist
                if didAttemptSubmit {
                    ForEach(Array(submitIssues.keys), id: \.self) { key in
                        if let message = submitIssues[key] {
                            Text(message)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.alertRed)
                        }
                    }
                }
                Button(action: onSubmit) {
                    Text("Submit for Manager Review")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.successGreen)
                        .foregroundStyle(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                }
                .accessibilityIdentifier("IncidentSubmitReview")

                Button(action: onSaveDraft) {
                    Text("Save as Draft")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.clear)
                        .foregroundStyle(Color.primaryTeal)
                }
            }
        }
    }

    private var complianceChecklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Compliance checklist")
                .font(.headline.weight(.semibold))
            Text("✓ Incident time auto-recorded (EYFS compliant)")
            Text("✓ Body map documentation included")
            Text("✓ Immediate action recorded")
            Text("✓ Parent will be notified same-day (EYFS requirement)")
        }
        .font(.subheadline)
        .foregroundStyle(Color.textPrimary)
        .padding()
        .ncCardStyle()
    }

    private var regulatoryNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.warningAmber)
                    .accessibilityHidden(true)
                Text("Regulatory Notice")
                    .font(.headline.weight(.semibold))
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
        .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
    }

    /// Renders a single review row as a card.
    private func summarySection(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(text)
                .font(.body)
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .ncCardStyle()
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

