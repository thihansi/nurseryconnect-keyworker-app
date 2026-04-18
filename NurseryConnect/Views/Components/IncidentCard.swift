//
//  IncidentCard.swift
//  NurseryConnect
//
//  Purpose: Premium redesigned summary card using the app's pastel design-token palette.
//  Created by Thihansi Gunawardena on 2026-03-24.
//

import SwiftUI

// MARK: - IncidentCard

/// Professional list cell for incident reporting queue.
struct IncidentCard: View {
    let report: IncidentReport
    var index: Int = 0

    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                initialsAvatar
                VStack(alignment: .leading, spacing: 6) {
                    Text(report.childName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.ncTextPrimary)
                        .lineLimit(1)
                    Text(report.incidentCategory?.displayTitle ?? "Incident")
                        .font(.subheadline)
                        .foregroundStyle(Color.incidentMuted)
                        .lineLimit(1)
                }
                Spacer()
                if let status = report.incidentStatus {
                    let style = StatusStyle.for(status)
                    statusChip(statusText(for: style), color: statusChipColor(for: style))
                } else {
                    statusChip("Unknown", color: .incidentMuted)
                }
            }

            HStack(spacing: 8) {
                Label(report.incidentLocation, systemImage: "mappin.and.ellipse")
                    .lineLimit(1)
                Spacer()
                Text(report.reportedAt.formatted(date: .abbreviated, time: .shortened))
                    .monospacedDigit()
            }
            .font(.subheadline)
            .foregroundStyle(Color.incidentMuted)

            HStack {
                Text(relativeReportedText)
                    .font(.caption)
                    .foregroundStyle(Color.incidentMuted)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.incidentMuted)
            }
        }
        .padding(14)
        .background(Color.ncSurface)
        .incidentCardStyle()
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 22)
        .onAppear {
            withAnimation(
                .spring(response: 0.5, dampingFraction: 0.78)
                .delay(Double(index) * 0.07)
            ) {
                appeared = true
            }
        }
    }

    private var initialsAvatar: some View {
        ZStack {
            Circle()
                .fill(Color.incidentAccent.opacity(0.16))
                .frame(width: 38, height: 38)
            Text(initials)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.incidentAccent)
        }
    }

    private var initials: String {
        let parts = report.childName
            .split(separator: " ")
            .compactMap { $0.first.map(String.init) }
        return parts.prefix(2).joined().uppercased()
    }

    private var timeLineText: String {
        report.reportedAt.formatted(date: .abbreviated, time: .shortened)
    }

    private var relativeReportedText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return "Reported \(formatter.localizedString(for: report.reportedAt, relativeTo: Date()))"
    }

    private func statusText(for style: StatusStyle) -> String {
        if report.isAcknowledgementOverdue || report.isParentNotificationOverdue {
            return "Overdue"
        }
        return style.label
    }

    private func statusChipColor(for style: StatusStyle) -> Color {
        if report.isAcknowledgementOverdue || report.isParentNotificationOverdue {
            return .incidentCritical
        }
        return style.color
    }
}

#Preview {
    VStack(spacing: 12) {
        IncidentCard(
            report: IncidentReport(
                id: UUID(),
                childId: UUID(),
                childName: "Suhansi Sansiluni",
                keyworkerName: AppConstants.currentKeyworkerName,
                reportedAt: Date(),
                incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
                incidentLocation: "Garden area",
                incidentDescription: "Minor trip.",
                immediateActionTaken: "Plaster applied.",
                witnesses: [],
                statusRaw: IncidentStatus.submittedForReview.rawValue
            ),
            index: 0
        )
        IncidentCard(
            report: IncidentReport(
                id: UUID(),
                childId: UUID(),
                childName: "Thedeesha Perera",
                keyworkerName: AppConstants.currentKeyworkerName,
                reportedAt: Date().addingTimeInterval(-7200),
                incidentCategoryRaw: IncidentCategory.safeguardingConcern.rawValue,
                incidentLocation: "Quiet room",
                incidentDescription: "Concern raised.",
                immediateActionTaken: "Manager informed.",
                witnesses: [],
                statusRaw: IncidentStatus.acknowledged.rawValue,
                parentNotifiedAt: Date().addingTimeInterval(-3600)
            ),
            index: 1
        )
    }
    .padding()
    .background(Color.ncBackgroundCanvas)
}
