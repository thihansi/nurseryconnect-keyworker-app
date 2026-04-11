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
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                Text(report.childName)
                    .font(.system(.headline, design: .default, weight: .medium))
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: Spacing.sm)
                statusBadge
            }

            HStack(spacing: Spacing.sm) {
                Label(report.incidentLocation, systemImage: "mappin")
                Text("·")
                Text(timeLineText)
            }
            .font(.system(.caption, design: .default, weight: .regular))
            .foregroundStyle(Color.textSecondary)

            Text(report.incidentCategory?.displayTitle ?? "Category")
                .font(.system(.title3, design: .default, weight: .bold))
                .foregroundStyle(Color.textPrimary)

            Divider().opacity(0.4)

            HStack {
                Text(relativeReportedText)
                    .font(.system(.caption, design: .default, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(statusColor)
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .ncCardShadow()
    }

    private var statusBadge: some View {
        Text(statusLabel)
            .font(.system(.caption, design: .default, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .foregroundStyle(.white)
            .background(statusColor, in: Capsule())
    }

    private var timeLineText: String {
        report.reportedAt.formatted(date: .abbreviated, time: .shortened)
    }

    private var relativeReportedText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return "Reported \(formatter.localizedString(for: report.reportedAt, relativeTo: Date()))"
    }

    private var statusLabel: String {
        if report.isParentNotificationOverdue {
            return "Overdue"
        }
        if report.incidentStatus == .acknowledged {
            return "Resolved"
        }
        return "Submitted"
    }

    private var statusColor: Color {
        if report.isParentNotificationOverdue {
            return .alertRed
        }
        if report.incidentStatus == .acknowledged {
            return .successGreen
        }
        return .blue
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
