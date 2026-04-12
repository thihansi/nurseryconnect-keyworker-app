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
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @State private var showNewIncident = false
    @State private var showNotifications = false
    @State private var headerAppeared = false
    @Namespace private var filterNamespace

    var body: some View {
        let rows = incidentViewModel.filteredIncidents()
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                // ── Soft lavender canvas — matches ncBackgroundBase/Canvas tokens ──
                LinearGradient(
                    stops: [
                        .init(color: Color.ncBackgroundCanvas, location: 0.0),
                        .init(color: Color.ncBackgroundBase, location: 0.50),
                        .init(color: Color.ncSurfacePrimary, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Soft ncPrimary glow orb — matches child list screens
                Circle()
                    .fill(Color.ncPrimary.opacity(0.10))
                    .frame(width: 280)
                    .blur(radius: 65)
                    .offset(x: 110, y: -90)
                    .ignoresSafeArea()

                // Secondary warm coral shadow (incidents module accent)
                Circle()
                    .fill(Color.ncIncidentsAccent.opacity(0.07))
                    .frame(width: 220)
                    .blur(radius: 55)
                    .offset(x: -80, y: 200)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: Spacing.md) {

                        // ── Stat cards ──
                        IncidentStatisticsStripView(
                            total: incidentViewModel.incidents.count,
                            overdue: incidentViewModel.overdueCount,
                            awaitingReview: incidentViewModel.incidents.filter {
                                $0.incidentStatus == .submittedForReview
                                    || $0.incidentStatus == .countersigned
                                    || $0.incidentStatus == .parentNotified
                            }.count,
                            resolved: incidentViewModel.incidents.filter {
                                $0.incidentStatus == .acknowledged
                            }.count,
                            onTapTotal: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    incidentViewModel.listFilter = .all
                                }
                            },
                            onTapOverdue: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    incidentViewModel.listFilter = .overdue
                                }
                            },
                            onTapAwaitingReview: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    incidentViewModel.listFilter = .awaitingReview
                                }
                            },
                            onTapResolved: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    incidentViewModel.listFilter = .resolved
                                }
                            }
                        )
                        .opacity(headerAppeared ? 1 : 0)
                        .offset(y: headerAppeared ? 0 : -12)

                        // ── Animated segmented pill filter ──
                        IncidentFilterPillControl(
                            selectedFilter: Binding(
                                get: { incidentViewModel.listFilter },
                                set: { newFilter in
                                    withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
                                        incidentViewModel.listFilter = newFilter
                                    }
                                }
                            ),
                            namespace: filterNamespace
                        )
                        .opacity(headerAppeared ? 1 : 0)
                        .offset(y: headerAppeared ? 0 : -8)

                        // ── Gradient CTA button ──
                        GradientCTAButton(title: "Report New Incident", icon: "plus.circle.fill") {
                            showNewIncident = true
                        }
                        .opacity(headerAppeared ? 1 : 0)
                        .offset(y: headerAppeared ? 0 : -6)

                        // ── Incident cards ──
                        if rows.isEmpty {
                            EmptyStateView(
                                icon: emptyStateIcon,
                                title: emptyStateTitle,
                                message: emptyStateMessage
                            )
                            .padding(.top, Spacing.xl)
                        } else {
                            ForEach(Array(rows.enumerated()), id: \.element.id) { index, report in
                                NavigationLink {
                                    IncidentDetailView(reportId: report.id, selectedRootTab: $selectedRootTab)
                                } label: {
                                    IncidentCard(report: report, index: index)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, Spacing.sm)
                    .padding(.bottom, proxy.safeAreaInsets.bottom + 90)
                }
                .safeAreaInset(edge: .bottom) {
                    Color.clear.frame(height: proxy.safeAreaInsets.bottom)
                }
            }
        }
        .accessibilityIdentifier("IncidentReportsList")
        .navigationTitle("Incident Reports")
        .navigationBarTitleDisplayMode(.large)
        .tint(Color.ncPrimary)                   // uses system brand lavender
        .navigationDestination(isPresented: $showNewIncident) {
            NewIncidentReportView(selectedRootTab: $selectedRootTab)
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
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                headerAppeared = true
            }
        }
    }
}

// MARK: - Empty state helpers

private extension IncidentListView {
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

// MARK: - IncidentFilterPillControl

private struct IncidentFilterPillControl: View {
    @Binding var selectedFilter: IncidentListFilter
    var namespace: Namespace.ID

    var body: some View {
        HStack(spacing: 4) {
            ForEach(IncidentListFilter.allCases) { filter in
                Button {
                    selectedFilter = filter
                } label: {
                    Text(filter.title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        // Active: navy text on lavender pill; inactive: tertiary text
                        .foregroundStyle(
                            selectedFilter == filter ? Color.ncTextPrimary : Color.ncTextSecondary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background {
                            if selectedFilter == filter {
                                Capsule()
                                    // ncPrimary → ncPrimaryPressed — soft lavender gradient
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.ncPrimary, Color.ncPrimaryPressed],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(
                                        color: Color.ncPrimary.opacity(0.35),
                                        radius: 6, x: 0, y: 3
                                    )
                                    .matchedGeometryEffect(id: "filterPill", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background {
            Capsule()
                .fill(Color.ncSurfacePrimary.opacity(0.88))
                .background(Capsule().fill(.ultraThinMaterial))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 3)
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.80), Color.ncBorderSubtle],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
    }
}

// MARK: - GradientCTAButton

private struct GradientCTAButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button {
            action()
        } label: {
            Label(title, systemImage: icon)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                // White text pops on the soft lavender gradient
                .foregroundStyle(.white)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.ncPrimary, Color.ncPrimaryPressed],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.30), lineWidth: 1)
                }
                // Soft lavender glow (not harsh)
                .shadow(color: Color.ncPrimary.opacity(0.40), radius: 14, x: 0, y: 6)
                .shadow(color: Color.ncPrimaryPressed.opacity(0.18), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .scaleEffect(pressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.65), value: pressed)
        ._onButtonGesture(
            pressing: { isPressing in
                pressed = isPressing
            },
            perform: {}
        )
    }
}

#Preview {
    NavigationStack {
        IncidentListView(selectedRootTab: .constant(1))
    }
    .environmentObject(IncidentViewModel())
    .environmentObject(NotificationsViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
