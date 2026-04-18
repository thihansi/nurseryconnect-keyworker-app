//
//  IncidentWizardStepFourView.swift
//  NurseryConnect
//
//  Purpose: Wizard step 4 (review, regulatory notice, submit action).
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
    @Binding var managerConfirmed: Bool
    @State private var showLearnMore = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IncidentUI.sectionSpacing) {
                groupedSummaryCard
                if incidentViewModel.selectedCategory?.isSeriousIncident == true {
                    ofstedWarningBanner
                }
                verbalConfirmationCard
                regulatoryNotice
                if didAttemptSubmit {
                    ForEach(Array(submitIssues.keys), id: \.self) { key in
                        if let message = submitIssues[key] {
                            Text(message)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.ncDanger)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color.ncBackground)
    }

    private var groupedSummaryCard: some View {
        VStack(spacing: 0) {
            summaryRow(title: "CHILD", value: childNameLabel)
            Divider().overlay(Color.ncBorder)
            summaryRow(title: "CATEGORY", value: incidentViewModel.selectedCategory?.displayTitle ?? "—", showsSafeguardingTag: incidentViewModel.selectedCategory == .safeguardingConcern)
            Divider().overlay(Color.ncBorder)
            summaryRow(title: "LOCATION", value: incidentViewModel.incidentLocation)
            Divider().overlay(Color.ncBorder)
            summaryRow(title: "DESCRIPTION", value: incidentViewModel.incidentDescription)
            Divider().overlay(Color.ncBorder)
            summaryRow(title: "IMMEDIATE ACTION", value: incidentViewModel.immediateActionTaken)
            Divider().overlay(Color.ncBorder)
            summaryRow(title: "WITNESSES", value: witnessSummary)
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(Color.ncSurface)
        .overlay(
            RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous)
                .stroke(Color.ncBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private func summaryRow(title: String, value: String, showsSafeguardingTag: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundStyle(Color.ncTextSecondary)
                if showsSafeguardingTag {
                    Text("SAFEGUARDING")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.ncDanger)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.ncDanger.opacity(0.15), in: Capsule())
                }
            }
            Text(value)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.ncTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ofstedWarningBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ncWarning)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Ofsted Notification May Be Required")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.ncTextPrimary)
                    Text("This incident category may require formal Ofsted notification under RIDDOR 2013. The Setting Manager must review and submit the relevant form.")
                        .font(.subheadline)
                        .foregroundStyle(Color.ncTextSecondary)
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showLearnMore.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Text("Learn More")
                                .font(.subheadline.weight(.semibold))
                            Image(systemName: "arrow.right")
                                .font(.caption.weight(.bold))
                        }
                        .foregroundStyle(Color.ncPrimary)
                    }
                    .buttonStyle(.plain)
                    if showLearnMore {
                        Text("Notify manager immediately, keep clear records, and submit the RIDDOR report within statutory timelines.")
                            .font(.caption)
                            .foregroundStyle(Color.ncTextSecondary)
                    }
                }
            }
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(Color(hex: "#FFF8E7"))
        .overlay(alignment: .leading) {
            Rectangle().fill(Color.ncWarning).frame(width: 3)
        }
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private var verbalConfirmationCard: some View {
        HStack {
            Text("I confirm the information provided in this incident report is accurate to the best of my knowledge")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.ncTextPrimary)
            Spacer()
            Toggle("", isOn: $managerConfirmed)
                .labelsHidden()
                .tint(Color.ncSuccess)
                .frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(Color.ncSurface)
        .overlay(
            RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous)
                .stroke(Color.ncBorder, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private var regulatoryNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ncSuccess)
                    .accessibilityHidden(true)
                Text("Regulatory Notice")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ncTextPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(
                "Under EYFS statutory requirements, parents must be notified of all incidents on the same day. Submitting this report will flag it for manager review and trigger parent notification."
            )
            .font(.subheadline)
            .foregroundStyle(Color.ncTextSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, IncidentUI.cardHorizontalPadding)
        .padding(.vertical, IncidentUI.cardVerticalPadding)
        .background(Color(hex: "#EDF7F0"))
        .overlay(alignment: .leading) {
            Rectangle().fill(Color.ncSuccess).frame(width: 3)
        }
        .clipShape(RoundedRectangle(cornerRadius: IncidentUI.cardCornerRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    struct Holder: View {
        @State var issues: [String: String] = [:]
        @State var attempted = false
        @State var managerConfirmed = false
        var body: some View {
            IncidentWizardStepFourView(
                childNameLabel: "Thihansi Gunawardena",
                witnessSummary: "None recorded",
                submitIssues: $issues,
                didAttemptSubmit: $attempted,
                managerConfirmed: $managerConfirmed
            )
            .environmentObject(IncidentViewModel())
        }
    }
    return Holder()
        .padding()
}

