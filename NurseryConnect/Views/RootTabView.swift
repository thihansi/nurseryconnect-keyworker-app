//
//  RootTabView.swift
//  NurseryConnect
//
//  Purpose: Tab shell with custom floating glass pill tab bar and shared view models.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftData
import SwiftUI

// MARK: - Tab definition

private enum AppTab: Int, CaseIterable {
    case myChildren = 0
    case incidents  = 1
    case profile    = 2

    var icon: String {
        switch self {
        case .myChildren: return "person.2.fill"
        case .incidents:  return "exclamationmark.triangle.fill"
        case .profile:    return "person.circle.fill"
        }
    }

    var label: String {
        switch self {
        case .myChildren: return "My Children"
        case .incidents:  return "Incidents"
        case .profile:    return "Profile"
        }
    }
}

// MARK: - RootTabView

/// Application root containing the primary feature tabs with a custom floating glass tab bar.
struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var childListViewModel = ChildListViewModel()
    @StateObject private var incidentViewModel = IncidentViewModel()
    @State private var attendanceViewModel: AttendanceViewModel?
    @State private var selectedTab: AppTab = .myChildren
    @State private var myChildrenNavigationPath = NavigationPath()

    var body: some View {
        ZStack(alignment: .bottom) {
            // ── Content ──
            Group {
                if let attendanceViewModel {
                    switch selectedTab {
                    case .myChildren:
                        NavigationStack(path: $myChildrenNavigationPath) {
                            MyChildrenListView(
                                navigationPath: $myChildrenNavigationPath,
                                selectedRootTab: Binding(
                                    get: { selectedTab.rawValue },
                                    set: { newValue in
                                        selectedTab = AppTab(rawValue: newValue) ?? .myChildren
                                    }
                                )
                            )
                        }
                        .environment(attendanceViewModel)
                    case .incidents:
                        NavigationStack {
                            IncidentListView()
                        }
                    case .profile:
                        NavigationStack {
                            ProfileView(
                                childListViewModel: childListViewModel,
                                incidentViewModel: incidentViewModel,
                                attendanceViewModel: attendanceViewModel
                            )
                        }
                    }
                } else {
                    ProgressView("Loading...")
                    }
            }
            .ignoresSafeArea(edges: .bottom)

            // ── Floating tab bar ──
            FloatingTabBar(
                selectedTab: $selectedTab,
                incidentBadgeCount: overdueIncidentBadgeValue,
                childrenBadgeCount: awaitingAttendanceBadgeValue
            )
        }
        .environmentObject(childListViewModel)
        .environmentObject(incidentViewModel)
        .onAppear {
            childListViewModel.bind(modelContext: modelContext)
            incidentViewModel.bind(modelContext: modelContext)
            if attendanceViewModel == nil {
                attendanceViewModel = AttendanceViewModel(modelContext: modelContext)
            }
            attendanceViewModel?.fetchTodayRecords()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            childListViewModel.refresh()
            incidentViewModel.refresh()
            incidentViewModel.updateStaleDraftBanner()
            attendanceViewModel?.fetchTodayRecords()
        }
    }

    private var overdueIncidentBadgeValue: Int {
        let count = incidentViewModel.overdueIncidentCount()
        return count > 0 ? count : 0
    }

    private var awaitingAttendanceBadgeValue: Int {
        guard let attendanceViewModel else { return 0 }
        let count = childListViewModel.children.filter { attendanceViewModel.attendanceStatus(for: $0) == .awaitingArrival }.count
        return count > 0 ? count : 0
    }
}

// MARK: - FloatingTabBar

/// Premium frosted glass pill tab bar — lavender active, neutral inactive.
private struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    let incidentBadgeCount: Int
    let childrenBadgeCount: Int

    // Design tokens
    private let activeColor   = Color(hex: "#A898FF")   // brand.primary.default
    private let inactiveColor = Color(hex: "#8E96B8")   // muted gray — inactive tabs

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background {
            // Frosted glass pill background
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().fill(Color.white.opacity(0.55))
                }
                // Top-edge highlight border
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.80), Color.clear],
                                startPoint: .top,
                                endPoint: .init(x: 0.5, y: 0.5)
                            )
                        )
                        .frame(height: 1)
                        .padding(.horizontal, 12)
                }
                .overlay {
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.75), Color.white.opacity(0.20)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
        }
        // Layered shadow — lifted glass pill (lavender glow + depth)
        .shadow(color: Color(hex: "#A898FF").opacity(0.18), radius: 28, x: 0, y: -4)
        .shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private func tabButton(for tab: AppTab) -> some View {
        let isActive = selectedTab == tab

        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: isActive ? .semibold : .regular))
                        .foregroundStyle(isActive ? activeColor : inactiveColor)
                        .scaleEffect(isActive ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isActive)

                    // Incident badge dot
                    if tab == .incidents && incidentBadgeCount > 0 {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "#FF8880"))   // coral — incidents module accent
                                .frame(width: 16, height: 16)
                            Text("\(min(incidentBadgeCount, 9))")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        .offset(x: 8, y: -8)
                    }
                    if tab == .myChildren && childrenBadgeCount > 0 {
                        ZStack {
                            Circle()
                                .fill(Color.warningAmber)
                                .frame(width: 16, height: 16)
                            Text("\(min(childrenBadgeCount, 9))")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        .offset(x: 8, y: -8)
                    }
                }

                Text(tab.label)
                    .font(.system(size: 10, weight: isActive ? .semibold : .medium, design: .rounded))
                    .foregroundStyle(isActive ? activeColor : inactiveColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.label)
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }
}

#Preview {
    RootTabView()
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}

// MARK: - ProfileView

/// Lightweight profile screen for navigation completeness.
private struct ProfileView: View {
    @AppStorage("nc.keyworker.name") private var keyworkerName = "Your Name"
    let childListViewModel: ChildListViewModel
    let incidentViewModel: IncidentViewModel
    let attendanceViewModel: AttendanceViewModel
    @State private var showGDPRNotice = false

    var body: some View {
        ZStack {
            // Background matches the main screen palette
            Color(hex: "#EDE8F8").ignoresSafeArea()
            Circle()
                .fill(Color(hex: "#C9B8F0").opacity(0.45))
                .frame(width: 300)
                .blur(radius: 70)
                .offset(x: 140, y: -260)
            Circle()
                .fill(Color(hex: "#FAD9C1").opacity(0.40))
                .frame(width: 260)
                .blur(radius: 60)
                .offset(x: -80, y: 300)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Profile")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 12) {
                        Label(keyworkerName, systemImage: "person.crop.circle.fill")
                        Label("Keyworker", systemImage: "briefcase.fill")
                        Label("Assigned children access only", systemImage: "lock.shield.fill")
                    }
                    .font(.headline)
                    .foregroundStyle(Color(hex: "#252A5A"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.75), Color.white.opacity(0.20)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: Color(hex: "#A898FF").opacity(0.10), radius: 16, y: 6)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Today's Quick Stats").font(.headline)
                        Text("Children present: \(childListViewModel.children.filter { attendanceViewModel.attendanceStatus(for: $0) == .present }.count)")
                        Text("Entries logged today: \(childListViewModel.dailySummaries.values.reduce(0) { $0 + $1.entryCount })")
                        Text("Pending incidents: \(incidentViewModel.filteredIncidents().count)")
                        Text("Children awaiting check-in: \(childListViewModel.children.filter { attendanceViewModel.attendanceStatus(for: $0) == .awaitingArrival }.count)")
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color(hex: "#252A5A"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Settings").font(.headline)
                        Text("App Version: 1.0")
                        Button("GDPR Notice") { showGDPRNotice = true }
                            .buttonStyle(NCGhostButtonStyle())
                        Button("Clear all data (debug)") {
                            // Debug action placeholder.
                        }
                        .buttonStyle(NCGhostButtonStyle())
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color(hex: "#252A5A"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .padding(LayoutConstants.horizontalPadding)
                .padding(.top, 20)
                .padding(.bottom, 120) // clear the floating tab bar
            }
        }
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showGDPRNotice) {
            NavigationStack {
                ScrollView {
                    Text("NurseryConnect stores child and incident records for safeguarding and care compliance. Access is role-based and all timestamps are auto-recorded for audit requirements.")
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .navigationTitle("GDPR Notice")
                .navigationBarTitleDisplayMode(.inline)
            }
            .presentationDetents([.medium, .large])
        }
    }
}
