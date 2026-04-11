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
        List {
            Section {
                IncidentStatisticsStripView(
                    total: incidentViewModel.incidents.count,
                    overdue: incidentViewModel.overdueCount,
                    draft: incidentViewModel.incidents.filter { $0.incidentStatus == .draft }.count,
                    resolved: incidentViewModel.incidents.filter { $0.incidentStatus == .acknowledged }.count
                )
                .listRowBackground(Color.clear)
                Picker("Filter", selection: $incidentViewModel.listFilter) {
                    ForEach(IncidentListFilter.allCases) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
            }

            Section {
                NavigationLink {
                    NewIncidentReportView(resumeReport: nil)
                } label: {
                    NCButton(title: "Report New Incident", icon: "plus.circle.fill", variant: .ncPrimary) {}
                }
                .accessibilityIdentifier("ReportNewIncidentButton")
                .listRowInsets(EdgeInsets(
                    top: 8,
                    leading: LayoutConstants.horizontalPadding,
                    bottom: 8,
                    trailing: LayoutConstants.horizontalPadding
                ))
                .listRowBackground(Color.clear)
            }

            if rows.isEmpty {
                Section {
                    EmptyStateView(
                        icon: emptyStateIcon,
                        title: emptyStateTitle,
                        message: emptyStateMessage
                    )
                    .listRowBackground(Color.clear)
                }
            } else {
                Section {
                    ForEach(rows, id: \.id) { report in
                        NavigationLink {
                            IncidentDetailView(reportId: report.id)
                        } label: {
                            IncidentCard(report: report)
                        }
                        .listRowInsets(EdgeInsets(
                            top: 8,
                            leading: LayoutConstants.horizontalPadding,
                            bottom: 8,
                            trailing: LayoutConstants.horizontalPadding
                        ))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                // Navigation available by tapping row.
                            } label: {
                                Label("View Details", systemImage: "eye")
                            }
                            .tint(.blue)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if report.incidentStatus == .draft {
                                Button(role: .destructive) {
                                    // Draft delete to be implemented with model context action.
                                } label: {
                                    Label("Delete Draft", systemImage: "trash")
                                }
                            }
                            if report.incidentStatus == .countersigned {
                                Button {
                                    _ = incidentViewModel.markParentNotified(report: report)
                                } label: {
                                    Label("Mark Parent Notified", systemImage: "bell")
                                }
                                .tint(.warningAmber)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.softBackground)
        .accessibilityIdentifier("IncidentReportsList")
        .navigationTitle("Incident Reports")
        .navigationBarTitleDisplayMode(.large)
        .tint(.primaryTeal)
        .onAppear {
            incidentViewModel.refresh()
        }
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
