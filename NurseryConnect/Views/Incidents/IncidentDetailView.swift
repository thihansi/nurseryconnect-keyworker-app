//
//  IncidentDetailView.swift
//  NurseryConnect
//
//  Purpose: Read-only incident review with notification simulation and export.
//  Created by Thihansi Gunawardena on 2026-04-01.
//

import SwiftData
import SwiftUI
import Combine

// MARK: - IncidentDetailView

/// Presents a single incident with body map and workflow context.
struct IncidentDetailView: View {
    /// Identifier resolved against the shared incident view model.
    let reportId: UUID
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @State private var bodyMapSide = BodySide.front
    @State private var didCopySummary = false
    @State private var now = Date()
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if let report = resolvedReport {
                content(for: report)
            } else {
                Text("Incident not found.")
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .navigationTitle("Incident")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            incidentViewModel.refresh()
        }
        .onReceive(timer) { tick in
            now = tick
        }
    }

    /// Resolves the latest model instance from the view model cache.
    private var resolvedReport: IncidentReport? {
        incidentViewModel.incidents.first(where: { $0.id == reportId })
    }

    @ViewBuilder
    private func content(for report: IncidentReport) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if report.incidentStatus == .draft {
                    NavigationLink {
                        NewIncidentReportView(resumeReport: report)
                    } label: {
                        Text("Continue editing draft")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.primaryTeal.opacity(0.15))
                            .foregroundStyle(Color.primaryTeal)
                            .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                    }
                }
                IncidentStatusTimelineView(status: report.incidentStatus)
                complianceBanner(for: report)
                InfoCardView(title: "Child", content: report.childName, icon: "person.fill")
                InfoCardView(
                    title: "Category",
                    content: report.incidentCategory?.displayTitle ?? "—",
                    icon: "exclamationmark.bubble.fill"
                )
                InfoCardView(title: "Location", content: report.incidentLocation, icon: "mappin.circle.fill")
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Reported")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer()
                        TimestampComplianceInfoButton()
                    }
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "clock.fill")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Color.primaryTeal)
                            .frame(width: LayoutConstants.minimumTapTarget, height: LayoutConstants.minimumTapTarget)
                            .accessibilityHidden(true)
                        Text(report.reportedAt.ncFormattedDateTime())
                            .font(.body)
                            .foregroundStyle(Color.textPrimary)
                    }
                    .padding(LayoutConstants.horizontalPadding)
                    .ncCardStyle()
                }
                InfoCardView(title: "Reporter", content: report.keyworkerName, icon: "person.crop.circle")
                InfoCardView(title: "Description", content: report.incidentDescription, icon: "text.alignleft")
                InfoCardView(title: "Immediate action", content: report.immediateActionTaken, icon: "cross.case.fill")
                InfoCardView(
                    title: "Witnesses",
                    content: report.witnesses.isEmpty ? "None recorded" : report.witnesses.joined(separator: ", "),
                    icon: "person.3.fill"
                )
                IncidentBodyMapSectionView(markers: report.markers, side: $bodyMapSide)
                if report.incidentStatus == .submittedForReview {
                    Button {
                        let success = incidentViewModel.markParentNotified(report: report)
                        if success {
                            incidentViewModel.refresh()
                        }
                    } label: {
                        Text("Parent Notified")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.warningAmber)
                            .foregroundStyle(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                    }
                    .accessibilityLabel(Text("Simulate parent notification"))
                }
                if report.incidentStatus == .parentNotified {
                    Button {
                        do {
                            try incidentViewModel.markAsAcknowledged(report: report)
                        } catch {
                            // no-op UI for now
                        }
                    } label: {
                        Text("Mark Parent Acknowledged")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(Color.primaryTeal)
                            .background(Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                                    .stroke(Color.primaryTeal, lineWidth: 1.5)
                            )
                    }
                    .accessibilityLabel(Text("Mark parent acknowledged"))
                }
                Button {
                    let text = incidentViewModel.exportSummary(for: report)
                    ClipboardService.copyToPasteboard(text: text)
                    didCopySummary = true
                } label: {
                    Text("Export Text Summary")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.cardBackground)
                        .foregroundStyle(Color.primaryTeal)
                        .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                                .stroke(Color.primaryTeal, lineWidth: 1)
                        )
                }
                if didCopySummary {
                    Text("Copied to clipboard")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.successGreen)
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalPadding)
            .padding(.vertical, LayoutConstants.verticalPadding)
        }
        .background(Color.softBackground)
    }

    @ViewBuilder
    private func complianceBanner(for report: IncidentReport) -> some View {
        if let parentNotifiedAt = report.parentNotifiedAt {
            Text("✓ Parent notified at \(DateFormatter.ncTime.string(from: parentNotifiedAt)). Awaiting acknowledgement.")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.successGreen)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.successGreen.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        } else if report.incidentStatus == .submittedForReview || report.incidentStatus == .parentNotified {
            let elapsed = now.timeIntervalSince(report.reportedAt)
            if elapsed < (2 * 60 * 60) {
                Text("⏱ Parent notification due in \(remainingText(until: report.reportedAt.addingTimeInterval(2 * 60 * 60))). EYFS requires same-day notification.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.warningAmber)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.warningAmber.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            } else {
                Text("⚠️ OVERDUE: Parent has not been notified. EYFS requires same-day notification of all incidents.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.alertRed)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.alertRed.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func remainingText(until dueDate: Date) -> String {
        let remaining = max(0, Int(dueDate.timeIntervalSince(now)))
        let hours = remaining / 3600
        let minutes = (remaining % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
}

#Preview {
    NavigationStack {
        IncidentDetailView(reportId: UUID())
    }
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}
