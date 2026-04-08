//
//  IncidentCard.swift
//  NurseryConnect
//
//  Purpose: Summary card for incident list rows.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-24
//

import SwiftUI

// MARK: - IncidentCard

/// List cell for an incident with category tinting.
struct IncidentCard: View {
    /// Backing incident model.
    let report: IncidentReport

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 10) {
                    Text(report.childName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                    Spacer(minLength: 8)
                    if let status = report.incidentStatus {
                        StatusBadgeView(status: status)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(report.childName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let status = report.incidentStatus {
                        StatusBadgeView(status: status)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let category = report.incidentCategory {
                Text(category.displayTitle)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(category.badgeColor.opacity(0.15))
                    .foregroundStyle(category.badgeColor)
                    .clipShape(Capsule())
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(report.reportedAt.ncFormattedDateTime())
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(LayoutConstants.horizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ncCardStyle()
    }
}

#Preview {
    IncidentCard(
        report: IncidentReport(
            id: UUID(),
            childId: UUID(),
            childName: "Suhansi Sansiluni",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Garden",
            incidentDescription: "Minor trip.",
            immediateActionTaken: "Plaster applied.",
            witnesses: [],
            statusRaw: IncidentStatus.submittedForReview.rawValue
        )
    )
    .padding()
    .background(Color.softBackground)
}
