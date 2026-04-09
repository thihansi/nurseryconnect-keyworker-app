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
                Picker("Filter", selection: $incidentViewModel.listFilter) {
                    ForEach(IncidentListFilter.allCases) { filter in
                        Text("\(filter.title) (\(count(for: filter)))").tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .font(.ncBody)
                .listRowBackground(Color.clear)
            }

            if rows.isEmpty {
                Section {
                    EmptyStateView(
                        icon: "checkmark.shield.fill",
                        title: "No incidents match this filter",
                        message: "Create a report whenever safety or wellbeing concerns arise."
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
                                .overlay(alignment: .leading) {
                                    Rectangle()
                                        .fill(borderColor(for: report))
                                        .frame(width: 4)
                                }
                        }
                        .listRowInsets(EdgeInsets(
                            top: 8,
                            leading: LayoutConstants.horizontalPadding,
                            bottom: 8,
                            trailing: LayoutConstants.horizontalPadding
                        ))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.softBackground)
        .overlay(alignment: .bottomTrailing) {
            NavigationLink {
                NewIncidentReportView(resumeReport: nil)
            } label: {
                Label("Report", systemImage: "plus")
                    .font(.ncHeadline)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.ncPrimary, in: Capsule())
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 2)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 12)
        }
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 82)
        }
        .accessibilityIdentifier("IncidentReportsList")
        .navigationTitle("Incident Reports")
        .navigationBarTitleDisplayMode(.large)
        .refreshable {
            incidentViewModel.refresh()
        }
        .onAppear {
            incidentViewModel.refresh()
        }
    }

    private func count(for filter: IncidentListFilter) -> Int {
        switch filter {
        case .all:
            return incidentViewModel.incidents.count
        case .today:
            return incidentViewModel.incidents.filter { Calendar.current.isDateInToday($0.reportedAt) }.count
        case .pendingReview:
            return incidentViewModel.incidents.filter { $0.incidentStatus == .draft || $0.incidentStatus == .submittedForReview }.count
        case .overdue:
            return incidentViewModel.overdueIncidentCount()
        }
    }

    private func borderColor(for report: IncidentReport) -> Color {
        switch report.incidentStatus {
        case .draft:
            return .textSecondary
        case .submittedForReview:
            return .warningAmber
        case .parentNotified:
            return report.parentNotifiedAt == nil && Date().timeIntervalSince(report.reportedAt) > (4 * 60 * 60) ? .alertRed : .primaryTeal
        case .acknowledged:
            return .successGreen
        case nil:
            return .textSecondary
        }
    }
}

#Preview {
    NavigationStack {
        IncidentListView()
    }
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}
