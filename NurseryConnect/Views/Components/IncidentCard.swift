//
//  IncidentCard.swift
//  NurseryConnect
//
//  Purpose: Summary card for incident list rows.
//  Created by Thihansi Gunawardena on 2026-03-24.
//

import SwiftUI

// MARK: - IncidentCard

/// List cell for an incident with category tinting.
struct IncidentCard: View {
    /// Backing incident model.
    let report: IncidentReport

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(severityColor)
                .frame(width: 4)
                .padding(.vertical, 8)

            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .top) {
                    Label(report.childName, systemImage: "person.fill")
                        .font(.ncSubheadline)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Spacer(minLength: Spacing.sm)
                    if let status = report.incidentStatus {
                        StatusBadgeView(status: status)
                    }
                }

                HStack(spacing: Spacing.sm) {
                    Label(report.incidentLocation, systemImage: "mappin")
                    Text("·")
                    Label(timeLineText, systemImage: "clock")
                }
                .font(.ncCaption)
                .foregroundStyle(Color.textSecondary)

                Text(report.incidentCategory?.displayTitle ?? "Category")
                    .font(.ncBody)
                    .foregroundStyle(Color.textPrimary)

                Divider().opacity(0.4)

                HStack {
                    if report.incidentStatus != .parentNotified && report.incidentStatus != .acknowledged {
                        ComplianceTimerView(
                            reportedAt: report.reportedAt,
                            parentNotifiedAt: report.parentNotifiedAt,
                            acknowledgedAt: report.acknowledgedAt,
                            compact: true
                        )
                    } else {
                        Label("Complete", systemImage: "checkmark.circle.fill")
                            .font(.ncCaption)
                            .foregroundStyle(Color.successGreen)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.textTertiary)
                }
            }
            .padding(Spacing.lg)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .ncCardShadow()
    }

    private var severityColor: Color {
        switch report.severity {
        case .low: return .successGreen
        case .moderate: return .warningAmber
        case .high: return .orange
        case .critical: return .alertRed
        }
    }

    private var timeLineText: String {
        report.reportedAt.formatted(date: .abbreviated, time: .shortened)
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
