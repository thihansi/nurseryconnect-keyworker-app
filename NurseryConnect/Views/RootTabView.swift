//
//  RootTabView.swift
//  NurseryConnect
//
//  Purpose: Tab shell with regulatory draft banner and shared view models.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-02
//

import SwiftData
import SwiftUI

// MARK: - RootTabView

/// Application root containing the primary feature tabs.
struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var childListViewModel = ChildListViewModel()
    @StateObject private var incidentViewModel = IncidentViewModel()
    @State private var selectedTab = 0
    @State private var myChildrenNavigationPath = NavigationPath()

    var body: some View {
        VStack(spacing: 0) {
            if incidentViewModel.showDraftStaleBanner {
                draftBanner
            }
            TabView(selection: $selectedTab) {
                NavigationStack(path: $myChildrenNavigationPath) {
                    MyChildrenListView(
                        navigationPath: $myChildrenNavigationPath,
                        selectedRootTab: $selectedTab
                    )
                }
                .tabItem {
                    Label("My Children", systemImage: "person.2.fill")
                }
                .tag(0)

                NavigationStack {
                    IncidentListView()
                }
                .tabItem {
                    Label("Incidents", systemImage: "exclamationmark.triangle.fill")
                }
                .badge(draftBadgeValue)
                .tag(1)

                NavigationStack {
                    ProfileView()
                }
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                .tag(2)
            }
            .toolbarBackground(.ultraThinMaterial, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
        }
        .tint(Color.primaryTeal)
        .environmentObject(childListViewModel)
        .environmentObject(incidentViewModel)
        .onAppear {
            childListViewModel.bind(modelContext: modelContext)
            incidentViewModel.bind(modelContext: modelContext)
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else {
                return
            }
            childListViewModel.refresh()
            incidentViewModel.refresh()
            incidentViewModel.updateStaleDraftBanner()
        }
    }

    private var draftBadgeValue: Int {
        let count = incidentViewModel.draftBadgeCount()
        return count > 0 ? count : 0
    }

    private var draftBanner: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color.warningAmber)
                .accessibilityHidden(true)
            Text(
                "You have an unsubmitted incident report. EYFS requires same-day parent notification."
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, LayoutConstants.horizontalPadding)
        .padding(.vertical, LayoutConstants.verticalPadding)
        .background(Color.warningAmber.opacity(0.18))
    }
}

#Preview {
    RootTabView()
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}

// MARK: - ProfileView

/// Lightweight profile screen for navigation completeness.
private struct ProfileView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.softBackground,
                    Color.primaryTeal.opacity(0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Profile")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color.primaryTeal)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        Label(AppConstants.currentKeyworkerName, systemImage: "person.crop.circle.fill")
                        Label("Keyworker", systemImage: "briefcase.fill")
                        Label("Assigned children access only", systemImage: "lock.shield.fill")
                    }
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.55), lineWidth: 1)
                    )
                }
                .padding(LayoutConstants.horizontalPadding)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
