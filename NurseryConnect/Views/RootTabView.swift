//
//  RootTabView.swift
//  NurseryConnect
//
//  Purpose: Tab shell with custom floating glass pill tab bar and shared view models.
//  Created by Thihansi Gunawardena on 2026-04-02.
//

import SwiftData
import SwiftUI
import UIKit

// MARK: - Tab definition

private enum AppTab: Int, CaseIterable {
    case myChildren = 0
    case incidents  = 1
    case profile    = 2

    var icon: String {
        switch self {
        case .myChildren: return "person.2.fill"
        case .incidents:  return "exclamationmark.triangle.fill"
        case .profile:    return "person.crop.circle.fill"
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
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @State private var selectedTab: AppTab = .myChildren
    @State private var myChildrenNavigationPath = NavigationPath()
    @State private var hasRunInitialSeedSync = false
    @State private var isIncidentFlowActive = false
    @State private var keyboardHeight: CGFloat = 0
    @State private var hideFloatingTabBar = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                // ── Content ──
                Group {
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
                    case .incidents:
                        NavigationStack {
                            IncidentListView(
                                selectedRootTab: Binding(
                                    get: { selectedTab.rawValue },
                                    set: { newValue in
                                        selectedTab = AppTab(rawValue: newValue) ?? .myChildren
                                    }
                                ),
                                isIncidentFlowActive: $isIncidentFlowActive,
                                hideFloatingTabBar: $hideFloatingTabBar
                            )
                        }
                    case .profile:
                        NavigationStack {
                            ProfileView(
                                selectedRootTab: Binding(
                                    get: { selectedTab.rawValue },
                                    set: { newValue in
                                        selectedTab = AppTab(rawValue: newValue) ?? .myChildren
                                    }
                                ),
                                notificationCount: notificationsViewModel.unreadCount,
                                keyworkerInitials: keyworkerInitials,
                                nurseryName: AppConstants.currentNurseryName,
                                onProfileTap: { selectedTab = .profile }
                            )
                        }
                    }
                }
                .ignoresSafeArea(edges: .bottom)

                // ── Floating tab bar ──
                if !hideFloatingTabBar && !(isIncidentFlowActive && keyboardHeight > 0) {
                    FloatingTabBar(
                        selectedTab: $selectedTab,
                        incidentBadgeCount: draftBadgeValue,
                        useIncidentFlowStyle: selectedTab == .incidents && isIncidentFlowActive,
                        bottomSafeAreaInset: proxy.safeAreaInsets.bottom,
                        keyboardOffset: keyboardHeight
                    )
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .environmentObject(childListViewModel)
        .environmentObject(incidentViewModel)
        .onAppear {
            childListViewModel.bind(modelContext: modelContext)
            incidentViewModel.bind(modelContext: modelContext)
            guard !hasRunInitialSeedSync else { return }
            hasRunInitialSeedSync = true
            Task { @MainActor in
                await SeedDataService.seedIfNeeded(modelContext: modelContext)
                childListViewModel.refresh()
                incidentViewModel.refresh()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            childListViewModel.refresh()
            incidentViewModel.refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
            guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
                keyboardHeight = 0
                return
            }
            let overlap = max(0, UIScreen.main.bounds.maxY - frame.minY)
            withAnimation(.easeInOut(duration: 0.2)) {
                keyboardHeight = overlap
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeInOut(duration: 0.2)) {
                keyboardHeight = 0
            }
        }
    }

    private var draftBadgeValue: Int {
        let count = incidentViewModel.pendingBadgeCount()
        return count > 0 ? count : 0
    }

    private var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName
            .split(separator: " ")
            .prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
    }
}

// MARK: - FloatingTabBar

/// Premium frosted glass pill tab bar — lavender active, neutral inactive.
private struct FloatingTabBar: View {
    @Binding var selectedTab: AppTab
    let incidentBadgeCount: Int
    let useIncidentFlowStyle: Bool
    let bottomSafeAreaInset: CGFloat
    let keyboardOffset: CGFloat
    @State private var shimmerTrigger = 0

    // Design tokens
    private let activeColor = Color(hex: "#A78BFA")
    private let activeGlowColor = Color(hex: "#A78BFA")
    private let inactiveColor = Color.ncTextSecondary

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases.filter { $0 != .profile }, id: \.rawValue) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            floatingGlassBackground
        }
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 8)
        .padding(.horizontal, useIncidentFlowStyle ? 16 : 28)
        .padding(.bottom, max(12, bottomSafeAreaInset) + (keyboardOffset > 0 ? keyboardOffset + 8 : 0))
    }

    @ViewBuilder
    private var floatingGlassBackground: some View {
        let shape = Capsule(style: .continuous)
        if #available(iOS 26.0, *) {
            shape
                .fill(Color.white.opacity(0.02))
                .glassEffect()
                .overlay {
                    shape.stroke(Color.white.opacity(0.26), lineWidth: 0.8)
                }
        } else {
            shape
                .fill(.ultraThinMaterial)
                .overlay {
                    shape
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.30), Color.white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    shape.stroke(Color.white.opacity(0.25), lineWidth: 0.8)
                }
        }
    }

    @ViewBuilder
    private func tabButton(for tab: AppTab) -> some View {
        let isActive = selectedTab == tab

        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                selectedTab = tab
                shimmerTrigger += 1
            }
        } label: {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    // Active icon glow
                    if isActive {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(activeGlowColor)
                            .blur(radius: useIncidentFlowStyle ? 0 : 8)
                            .opacity(useIncidentFlowStyle ? 0 : 0.7)
                    }

                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: isActive ? .semibold : .medium))
                        .foregroundStyle(
                            isActive
                                ? activeColor
                                : inactiveColor
                        )
                        .scaleEffect(isActive ? 1.1 : 1.0)
                        .shadow(color: isActive && !useIncidentFlowStyle ? activeGlowColor.opacity(0.42) : .clear, radius: 8, x: 0, y: 0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isActive)

                    // Incident badge dot
                    if tab == .incidents && incidentBadgeCount > 0 {
                        ZStack {
                            Capsule()
                                .fill(Color.ncDanger)
                                .frame(width: 18, height: 16)
                            Text("\(min(incidentBadgeCount, 9))")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        .offset(x: 8, y: -8)
                    }
                }

                Text(tab.label)
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(0.8)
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
        .environmentObject(NotificationsViewModel())
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}

// MARK: - ProfileView

/// Lightweight profile screen for navigation completeness.
private struct ProfileView: View {
    @Binding var selectedRootTab: Int
    @State private var showNotifications = false
    let notificationCount: Int
    let keyworkerInitials: String
    let nurseryName: String
    let onProfileTap: () -> Void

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
                    VStack(alignment: .leading, spacing: 12) {
                        Label(AppConstants.currentKeyworkerName, systemImage: "person.crop.circle.fill")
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
                }
                .padding(LayoutConstants.horizontalPadding)
                .padding(.top, 20)
                .padding(.bottom, 120) // clear the floating tab bar
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.large)
        .nurseryNavBar(
            notificationCount: notificationCount,
            initials: keyworkerInitials,
            nurseryName: nurseryName,
            onNotifications: {
                showNotifications = true
            },
            onProfile: onProfileTap
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(selectedRootTab: $selectedRootTab)
        }
    }
}
