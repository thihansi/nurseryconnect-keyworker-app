//
//  ChildDiaryView.swift
//  NurseryConnect
//
//  Purpose: Refactored child diary shell with collapsing header and tabbed content.
//

import SwiftData
import SwiftUI

// MARK: - ChildDiaryView

/// Diary and profile screen for a single child.
struct ChildDiaryView: View {
    /// Child profile shown by the screen.
    let child: Child
    /// Optional initial tab index supplied by navigation.
    let initialSegment: Int

    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: DiaryViewModel
    @State private var selectedTab: DiaryTab
    @State private var scrollOffset: CGFloat = 0
    @State private var showAddEntrySheet = false

    /// Creates the diary screen for a child.
    /// - Parameters:
    ///   - child: Target child profile.
    ///   - initialSegment: Optional incoming segment index (`0` diary, `1` profile).
    init(child: Child, initialSegment: Int = 0) {
        self.child = child
        self.initialSegment = initialSegment
        _viewModel = StateObject(wrappedValue: DiaryViewModel(childId: child.id))
        _selectedTab = State(initialValue: initialSegment == 1 ? .profile : .todaysDiary)
    }

    /// Main screen body.
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 16) {
                    ScrollOffsetReaderView()
                    Color.clear.frame(height: 116)
                    AllergyWarningBanner(allergies: child.allergies)
                        .padding(.horizontal, LayoutConstants.horizontalPadding)
                    GlassSegmentedControl(selection: $selectedTab)
                        .padding(.horizontal, LayoutConstants.horizontalPadding)
                    contentView
                }
                .padding(.top, 8)
                .padding(.bottom, 110)
            }
            .coordinateSpace(name: "scroll")
            .background(Color.softBackground)
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                scrollOffset = value
            }

            VStack(spacing: 0) {
                CollapsingChildHeaderView(child: child, scrollOffset: scrollOffset)
                    .padding(.horizontal, LayoutConstants.horizontalPadding)
                    .padding(.top, 8)
                Spacer(minLength: 0)
            }

            VStack {
                Spacer(minLength: 0)
                addEntryButton
            }
        }
        .navigationTitle(child.preferredName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .onAppear(perform: refreshEntries)
        .sheet(isPresented: $showAddEntrySheet, onDismiss: refreshEntries) {
            AddDiaryEntryView(modelContext: modelContext, child: child, initialType: .activity)
        }
    }

    /// Currently visible list of entries from the view model.
    private var todaysEntries: [DiaryEntry] {
        viewModel.fetchEntriesForChild()
    }

    /// Conditional content switch between diary and profile tabs.
    @ViewBuilder
    private var contentView: some View {
        switch selectedTab {
        case .todaysDiary:
            VStack(spacing: 16) {
                DiaryDashboardStripView(entries: todaysEntries, child: child)
                DiaryEntryListView(entries: todaysEntries)
                    .padding(.horizontal, LayoutConstants.horizontalPadding)
            }
        case .profile:
            ChildProfileTabView(child: child)
                .padding(.horizontal, LayoutConstants.horizontalPadding)
        }
    }

    /// Floating add-entry button anchored above the tab bar.
    private var addEntryButton: some View {
        Button(action: { showAddEntrySheet = true }) {
            Text("+ Add Entry")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Color.primaryTeal, in: Capsule())
                .shadow(color: Color.primaryTeal.opacity(0.45), radius: 12, x: 0, y: 6)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .accessibilityIdentifier("DiaryAddEntryButton")
    }

    /// Binds model context and primes the first fetch.
    private func refreshEntries() {
        viewModel.bind(modelContext: modelContext)
        _ = viewModel.fetchEntriesForChild()
    }
}

// MARK: - Preview

/// Preview host that seeds and resolves sample child data.
private struct ChildDiaryPreviewHost: View {
    @Environment(\.modelContext) private var modelContext
    @State private var child: Child?
    let initialSegment: Int

    /// Body content.
    var body: some View {
        NavigationStack {
            Group {
                if let child {
                    ChildDiaryView(child: child, initialSegment: initialSegment)
                } else {
                    ProgressView("Loading preview data...")
                }
            }
        }
        .task {
            await SeedDataService.seedIfNeeded(modelContext: modelContext)
            child = loadSampleChild()
        }
    }

    /// Fetches the seeded diary sample child.
    /// - Returns: Child model if available.
    private func loadSampleChild() -> Child? {
        guard let diaryId = SeedDataService.diarySampleChildId else { return nil }
        let descriptor = FetchDescriptor<Child>(predicate: #Predicate { $0.id == diaryId })
        do {
            return try modelContext.fetch(descriptor).first
        } catch {
            return nil
        }
    }
}

#Preview("Today's Diary") {
    ChildDiaryPreviewHost(initialSegment: 0)
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}

#Preview("Profile") {
    ChildDiaryPreviewHost(initialSegment: 1)
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self], inMemory: true)
}
