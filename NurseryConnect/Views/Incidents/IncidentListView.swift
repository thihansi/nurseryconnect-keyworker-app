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

    var body: some View {
        let rows = incidentViewModel.filteredIncidents()
        GeometryReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    IncidentStatisticsStripView(
                        total: incidentViewModel.incidents.count,
                        overdue: incidentViewModel.overdueCount,
                        draft: incidentViewModel.incidents.filter { $0.incidentStatus == .draft }.count,
                        resolved: incidentViewModel.incidents.filter { $0.incidentStatus == .acknowledged }.count
                    )

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            ForEach(IncidentListFilter.allCases) { filter in
                                Button {
                                    incidentViewModel.listFilter = filter
                                } label: {
                                    Text(filter.title)
                                        .font(.ncLabel)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(incidentViewModel.listFilter == filter ? Color.primaryTeal : Color.primaryTeal.opacity(0.12))
                                        )
                                        .foregroundStyle(incidentViewModel.listFilter == filter ? Color.white : Color.primaryTeal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    NavigationLink {
                        NewIncidentReportView(resumeReport: nil)
                    } label: {
                        NCButton(title: "Report New Incident", icon: "plus.circle.fill", variant: .ncPrimary) {}
                    }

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
    }
}

private extension IncidentListView {
    var emptyStateIcon: String {
        switch incidentViewModel.listFilter {
        case .all: return "exclamationmark.shield"
        case .draft: return "hourglass"
        case .submitted: return "tray"
        case .parentNotified: return "checkmark.circle"
        }
    }

    var emptyStateTitle: String {
        switch incidentViewModel.listFilter {
        case .all: return "No incidents recorded"
        case .draft: return "No saved drafts"
        case .submitted: return "No incidents awaiting action"
        case .parentNotified: return "All incidents are up to date"
        }
    }

    var emptyStateMessage: String {
        switch incidentViewModel.listFilter {
        case .all:
            return "Tap 'Report New Incident' if you need to log an accident, near miss, or safeguarding concern."
        case .draft:
            return "Incidents you save for later will appear here."
        case .submitted:
            return "Submitted and countersigned incidents will appear here."
        case .parentNotified:
            return "Great work!"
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
