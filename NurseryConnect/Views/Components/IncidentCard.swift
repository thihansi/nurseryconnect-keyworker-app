//
//  IncidentCard.swift
//  NurseryConnect
//
//  Purpose: Premium redesigned summary card using the app's pastel design-token palette.
//  Created by Thihansi Gunawardena on 2026-03-24.
//

import SwiftUI

// MARK: - IncidentCard

/// Polished list cell for an incident with status-tinted surface.
struct IncidentCard: View {
    /// Backing incident model.
    let report: IncidentReport
    /// Staggered entrance animation index.
    var index: Int = 0

    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // Row 1: Avatar + Name + Status badge
            HStack(alignment: .center, spacing: 10) {
                initialsCircle
                Text(report.childName)
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color.ncTextPrimary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                statusBadge
            }

            // Row 2: Location · Time
            HStack(spacing: 5) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(statusAccentColor.opacity(0.75))
                Text(report.incidentLocation)
                    .lineLimit(1)
                Text("·")
                Text(timeLineText)
                    .lineLimit(1)
            }
            .font(.system(.caption, design: .default, weight: .regular))
            .foregroundStyle(Color.ncTextSecondary)

            // Row 3: Incident category (prominent)
            Text(report.incidentCategory?.displayTitle ?? "Incident")
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(Color.ncTextPrimary)

            Divider()
                .background(Color.ncBorderSubtle)

            // Row 4: Relative time + Chevron
            HStack {
                Image(systemName: "clock")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color.ncTextTertiary)
                Text(relativeReportedText)
                    .font(.system(.caption2, design: .rounded, weight: .medium))
                    .foregroundStyle(Color.ncTextTertiary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.ncTextTertiary.opacity(0.6))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            statusAccentColor.opacity(0.28),
                            statusAccentColor.opacity(0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.ncSurfacePrimary.opacity(0.86))
                )
                .shadow(color: statusAccentColor.opacity(0.32), radius: 22, x: 0, y: 12)
                .shadow(color: Color.black.opacity(0.18), radius: 16, x: 0, y: 10)
                .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.90), Color.ncBorderSubtle],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        }
        .overlay(alignment: .top) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.08), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 54)
                .padding(.horizontal, 1)
                .allowsHitTesting(false)
        }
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

    // MARK: - Subviews

    private var initialsCircle: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [statusAccentColor.opacity(0.22), statusAccentColor.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 36, height: 36)
            Text(initials)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(statusAccentColor)
        }
    }

    private var statusBadge: some View {
        Text(statusLabel)
            .font(.system(.caption2, design: .rounded, weight: .bold))
            .kerning(0.3)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(.white)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [statusAccentColor, statusAccentColor.opacity(0.72)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
    }

    // MARK: - Computed helpers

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

    private var statusLabel: String {
        switch statusKind {
        case .overdue: return "Overdue"
        case .resolved: return "Resolved"
        case .awaitingReview: return "Awaiting Review"
        }
    }

    private var statusKind: IncidentCardStatusKind {
        if report.isParentNotificationOverdue { return .overdue }
        if report.incidentStatus == .acknowledged { return .resolved }
        return .awaitingReview
    }

    /// Status accent colors by requested redesign mapping.
    private var statusAccentColor: Color {
        switch statusKind {
        case .awaitingReview:
            return Color.warningAmber
        case .overdue:
            return Color.alertRed
        case .resolved:
            return Color.ncStatusSuccess
        }
    }
}

private enum IncidentCardStatusKind {
    case awaitingReview
    case overdue
    case resolved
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
