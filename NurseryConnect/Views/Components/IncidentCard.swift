//
//  IncidentCard.swift
//  NurseryConnect
//
//  Purpose: Premium redesigned summary card using the app's pastel design-token palette.
//  Created by Thihansi Gunawardena on 2026-03-24.
//

import SwiftUI

// MARK: - IncidentCard

/// Polished list cell for an incident with left accent bar, avatar initials, and glassy surface.
struct IncidentCard: View {
    /// Backing incident model.
    let report: IncidentReport
    /// Staggered entrance animation index.
    var index: Int = 0

    @State private var appeared = false

    var body: some View {
        HStack(spacing: 0) {
            // ── Left accent bar ──
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(accentBarGradient)
                .frame(width: 4)
                .padding(.vertical, 14)
                .padding(.leading, 14)

            // ── Card content ──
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
        }
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.ncSurfacePrimary.opacity(0.92))
                .shadow(color: statusAccentColor.opacity(0.08), radius: 12, x: 0, y: 4)
                .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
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
                    lineWidth: 1
                )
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

    private var accentBarGradient: LinearGradient {
        LinearGradient(
            colors: [statusAccentColor, statusAccentColor.opacity(0.40)],
            startPoint: .top,
            endPoint: .bottom
        )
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

    private var statusLabel: String {
        if report.isParentNotificationOverdue { return "Overdue" }
        if report.incidentStatus == .acknowledged { return "Resolved" }
        return "Submitted"
    }

    /// Pastel accent colors — all from the NC design token palette
    private var statusAccentColor: Color {
        if report.isParentNotificationOverdue {
            // Coral: ncIncidentsAccent
            return Color.ncIncidentsAccent
        }
        if report.incidentStatus == .acknowledged {
            // Mint green: ncStatusSuccess
            return Color.ncStatusSuccess
        }
        // Soft lavender: ncPrimary (brand token)
        return Color.ncPrimary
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
