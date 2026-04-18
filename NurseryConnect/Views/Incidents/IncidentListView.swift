//
//  IncidentListView.swift
//  NurseryConnect
//
//  Purpose: Filterable incident queue — pastel design token palette aligned with app theme.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftData
import SwiftUI

// MARK: - IncidentListView

/// Tab listing incidents for review and follow-up.
struct IncidentListView: View {
    @Binding var selectedRootTab: Int
    @Binding var isIncidentFlowActive: Bool
    @Binding var hideFloatingTabBar: Bool
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @State private var showNewIncident = false
    @State private var showNotifications = false

    var body: some View {
        let rows = incidentViewModel.filteredIncidents()
        ZStack {
            Color.ncBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    filterPills
                    if rows.isEmpty {
                        EmptyStateView(
                            icon: emptyStateIcon,
                            title: emptyStateTitle,
                            message: emptyStateMessage
                        )
                        .padding(.top, 40)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(rows.enumerated()), id: \.element.id) { index, report in
                                NavigationLink {
                                    IncidentDetailView(
                                        reportId: report.id,
                                        selectedRootTab: $selectedRootTab,
                                        hideFloatingTabBar: $hideFloatingTabBar
                                    )
                                } label: {
                                    IncidentCard(report: report, index: index)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 152)
            }
            .overlay(alignment: .bottomTrailing) {
                addIncidentFloatingButton
                    .padding(.trailing, 20)
                    .padding(.bottom, 124)
            }
        }
        .accessibilityIdentifier("IncidentReportsList")
        .navigationTitle("Incident Reports")
        .navigationBarTitleDisplayMode(.large)
        .tint(Color.incidentAccent)
        .navigationDestination(isPresented: $showNewIncident) {
            NewIncidentReportView(
                selectedRootTab: $selectedRootTab,
                isIncidentFlowActive: $isIncidentFlowActive
            )
        }
        .nurseryNavBar(
            notificationCount: notificationsViewModel.unreadCount,
            initials: keyworkerInitials,
            nurseryName: AppConstants.currentNurseryName,
            onNotifications: { showNotifications = true },
            onProfile: { selectedRootTab = 2 }
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(selectedRootTab: $selectedRootTab)
        }
        .onAppear {
            incidentViewModel.refresh()
        }
    }
}

// MARK: - Empty state helpers

private extension IncidentListView {
    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("INCIDENT REPORTS")
                .font(.caption.weight(.semibold))
                .tracking(1.5)
                .foregroundStyle(Color.incidentMuted)
            Text("Safeguarding Log")
                .font(.title2.bold())
                .tracking(-0.5)
                .foregroundStyle(Color.ncTextPrimary)
        }
    }

    var filterPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(IncidentListFilter.allCases) { filter in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                            incidentViewModel.listFilter = filter
                        }
                    } label: {
                        Text("\(filter.title) (\(count(for: filter)))")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(
                                incidentViewModel.listFilter == filter
                                    ? Color.white
                                    : Color(hex: "#6B74A8")
                            )
                            .contentTransition(.numericText())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .frame(minHeight: 38)
                            .background {
                                if incidentViewModel.listFilter == filter {
                                    Capsule().fill(Color(hex: "#A898FF"))
                                } else {
                                    Capsule()
                                        .fill(Color.white)
                                        .overlay {
                                            Capsule()
                                                .stroke(Color(hex: "#E8E5F2"), lineWidth: 1)
                                        }
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 4)
            .padding(.trailing, 20)
        }
    }

    var addIncidentFloatingButton: some View {
        Button {
            showNewIncident = true
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#B7AAFF"),
                                Color(hex: "#8D7DF6")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Circle()
                            .fill(Color.white.opacity(0.22))
                            .blur(radius: 7)
                            .offset(x: -5, y: -6)
                            .mask(Circle())
                    )

                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: Color.white.opacity(0.4), radius: 2, x: 0, y: 0)
            }
            .frame(width: 58, height: 58)
            .shadow(color: Color(hex: "#A898FF").opacity(0.42), radius: 16, x: 0, y: 10)
            .shadow(color: Color.black.opacity(0.16), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Report New Incident")
        .accessibilityIdentifier("IncidentFloatingCreateButton")
    }

    var awaitingReviewCount: Int {
        incidentViewModel.incidents.filter {
            $0.incidentStatus == .submittedForReview || $0.incidentStatus == .countersigned || $0.incidentStatus == .parentNotified
        }.count
    }

    var overdueCount: Int {
        incidentViewModel.incidents.filter { $0.isParentNotificationOverdue || $0.isAcknowledgementOverdue }.count
    }

    func count(for filter: IncidentListFilter) -> Int {
        switch filter {
        case .all:
            return incidentViewModel.incidents.count
        case .awaitingReview:
            return awaitingReviewCount
        case .overdue:
            return overdueCount
        case .resolved:
            return incidentViewModel.incidents.filter { $0.incidentStatus == .acknowledged }.count
        }
    }

    var emptyStateIcon: String {
        switch incidentViewModel.listFilter {
        case .all: return "exclamationmark.shield"
        case .awaitingReview: return "tray"
        case .overdue: return "clock.badge.exclamationmark"
        case .resolved: return "checkmark.seal"
        }
    }

    var emptyStateTitle: String {
        switch incidentViewModel.listFilter {
        case .all: return "No incidents recorded"
        case .awaitingReview: return "No incidents awaiting review"
        case .overdue: return "No overdue parent notifications"
        case .resolved: return "No resolved reports yet"
        }
    }

    var emptyStateMessage: String {
        switch incidentViewModel.listFilter {
        case .all:
            return "Tap 'Report New Incident' if you need to log an accident, near miss, or safeguarding concern."
        case .awaitingReview:
            return "Incidents moving through review and parent notification appear here."
        case .overdue:
            return "Incidents that are waiting beyond the expected parent notification window appear here."
        case .resolved:
            return "Reports acknowledged by parents will appear here."
        }
    }

    var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
    }
}

#Preview {
    NavigationStack {
        IncidentListView(
            selectedRootTab: .constant(1),
            isIncidentFlowActive: .constant(false),
            hideFloatingTabBar: .constant(false)
        )
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(NotificationsViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
