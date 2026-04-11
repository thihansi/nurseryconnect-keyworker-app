//
//  IncidentListView.swift
//  NurseryConnect
//
//  Purpose: Filterable incident queue with navigation to detail and creation.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftData
import SwiftUI

// MARK: - IncidentListView

/// Tab listing incidents for review and follow-up.
struct IncidentListView: View {
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @State private var showNewIncident = false

    var body: some View {
        let rows = incidentViewModel.filteredIncidents()
        GeometryReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    IncidentStatisticsStripView(
                        total: incidentViewModel.incidents.count,
                        overdue: incidentViewModel.overdueCount,
                        awaitingReview: incidentViewModel.incidents.filter {
                            $0.incidentStatus == .submittedForReview || $0.incidentStatus == .countersigned || $0.incidentStatus == .parentNotified
                        }.count,
                        resolved: incidentViewModel.incidents.filter { $0.incidentStatus == .acknowledged }.count,
                        onTapTotal: { incidentViewModel.listFilter = .all },
                        onTapOverdue: { incidentViewModel.listFilter = .awaitingReview },
                        onTapAwaitingReview: { incidentViewModel.listFilter = .awaitingReview },
                        onTapResolved: { incidentViewModel.listFilter = .acknowledged }
                    )

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(IncidentListFilter.allCases) { filter in
                                Button {
                                    incidentViewModel.listFilter = filter
                                } label: {
                                    FilterChip(
                                        title: filter.title,
                                        isSelected: incidentViewModel.listFilter == filter
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button {
                        showNewIncident = true
                    } label: {
                        Label("Report New Incident", systemImage: "plus.circle.fill")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundStyle(.white)
                            .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    if rows.isEmpty {
                        EmptyStateView(
                            icon: emptyStateIcon,
                            title: emptyStateTitle,
                            message: emptyStateMessage
                        )
                    } else {
                        ForEach(rows, id: \.id) { report in
                            NavigationLink {
                                IncidentDetailView(reportId: report.id)
                            } label: {
                                IncidentCard(report: report)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, Spacing.sm)
                .padding(.bottom, proxy.safeAreaInsets.bottom + 16)
                .safeAreaPadding(.bottom, proxy.safeAreaInsets.bottom)
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: proxy.safeAreaInsets.bottom)
            }
            .accessibilityIdentifier("IncidentReportsList")
            .background(Color.softBackground)
            .onAppear {
                incidentViewModel.refresh()
            }
        }
        .background(Color.softBackground)
        .navigationTitle("Incident Reports")
        .navigationBarTitleDisplayMode(.large)
        .tint(.primaryTeal)
        .navigationDestination(isPresented: $showNewIncident) {
            NewIncidentReportView()
        }
    }
}

private extension IncidentListView {
    var emptyStateIcon: String {
        switch incidentViewModel.listFilter {
        case .all: return "exclamationmark.shield"
        case .awaitingReview: return "tray"
        case .acknowledged: return "checkmark.seal"
        }
    }

    var emptyStateTitle: String {
        switch incidentViewModel.listFilter {
        case .all: return "No incidents recorded"
        case .awaitingReview: return "No incidents awaiting review"
        case .acknowledged: return "No acknowledged reports yet"
        }
    }

    var emptyStateMessage: String {
        switch incidentViewModel.listFilter {
        case .all:
            return "Tap 'Report New Incident' if you need to log an accident, near miss, or safeguarding concern."
        case .awaitingReview:
            return "Incidents moving through review and parent notification appear here."
        case .acknowledged:
            return "Reports acknowledged by parents will appear here."
        }
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.system(.subheadline, design: .default, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? Color.white : Color.primaryTeal)
            .background(
                Capsule()
                    .fill(isSelected ? Color.primaryTeal : Color.primaryTeal.opacity(0.08))
            )
            .overlay {
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.primaryTeal.opacity(0.35), lineWidth: 1)
            }
    }
}

#Preview {
    NavigationStack {
        IncidentListView()
    }
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
