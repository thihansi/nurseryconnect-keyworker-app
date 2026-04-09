//
//  ChildDiaryView.swift
//  NurseryConnect
//
//  Purpose: Refactored child diary shell with collapsing header and tabbed content.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftData
import SwiftUI

// MARK: - ChildDiaryView

/// Diary and profile screen for a single child.
struct ChildDiaryView: View {
    /// Bottom clearance so diary controls stay above the root floating tab bar.
    private enum Layout {
        static let fabSize: CGFloat = 56
        static let fabTrailingPadding: CGFloat = 20
        static let fabBottomPadding: CGFloat = 124
        static let scrollBottomInset: CGFloat = 180
    }

    /// Child profile shown by the screen.
    let child: Child

    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: DiaryViewModel
    @State private var selectedTab: DiaryTab
    @State private var scrollOffset: CGFloat = 0
    @State private var showAddEntrySheet = false
    @State private var selectedEntryForSheet: DiaryEntry?
    @State private var showParentSummaryAlert = false
    @State private var fabPulse = false

    /// Creates the diary screen for a child.
    /// - Parameters:
    ///   - child: Target child profile.
    ///   - initialSegment: Optional incoming segment index (`0` diary, `1` profile).
    init(child: Child, initialSegment: Int = 0) {
        self.child = child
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
                .padding(.bottom, Layout.scrollBottomInset)
            }
            .coordinateSpace(name: "scroll")
            .background(Color.softBackground)
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                scrollOffset = value
            }

            VStack(spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    CollapsingChildHeaderView(child: child, scrollOffset: scrollOffset)
                    DayProgressRing(
                        completedCount: viewModel.completedEntries.count,
                        totalCount: viewModel.entries.count,
                        progress: viewModel.progressFraction
                    )
                    .padding(10)
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.top, 8)
                Spacer(minLength: 0)
            }

            VStack {
                Spacer(minLength: 0)
                HStack {
                    Spacer(minLength: 0)
                    addEntryButton
                }
            }
        }
        .navigationTitle(child.preferredName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .onAppear(perform: refreshEntries)
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72).repeatForever(autoreverses: true)) {
                fabPulse = true
            }
        }
        .sheet(isPresented: $showAddEntrySheet, onDismiss: refreshEntries) {
            AddDiaryEntryView(modelContext: modelContext, child: child, initialType: .activity)
        }
        .sheet(item: $selectedEntryForSheet) { entry in
            TaskEntrySheet(
                entry: entry,
                onSaveAndComplete: {
                    viewModel.markComplete(entryId: entry.id)
                    viewModel.refreshEntries()
                },
                onSaveOnly: {
                    viewModel.updateNotes(entryId: entry.id, notes: entry.notes)
                    viewModel.refreshEntries()
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .alert("Summary sent to parent.", isPresented: $showParentSummaryAlert) {
            Button("OK", role: .cancel) {}
        }
    }

    /// Conditional content switch between diary and profile tabs.
    @ViewBuilder
    private var contentView: some View {
        switch selectedTab {
        case .todaysDiary:
            VStack(spacing: 16) {
                MoodTimelineCard(mood: viewModel.currentMood) { emoji in
                    viewModel.recordMoodCheckIn(emoji: emoji)
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)

                ScheduledTaskCardStack(
                    pendingEntries: viewModel.pendingEntries,
                    completedEntries: viewModel.completedEntries,
                    newEntryAnimationToken: viewModel.entries.count,
                    onPromote: { viewModel.promoteEntryToTop($0) },
                    onMarkComplete: { viewModel.markComplete(entryId: $0) },
                    onMarkPending: { viewModel.markPending(entryId: $0) },
                    onUpdateNotes: { id, notes in viewModel.updateNotes(entryId: id, notes: notes) },
                    onDelete: { viewModel.deleteEntry(entryId: $0) },
                    onAddNote: { viewModel.appendAutoNote(entryId: $0) },
                    onEdit: { _ in showAddEntrySheet = true },
                    onOpenEntry: { entry in selectedEntryForSheet = entry }
                )
                .padding(.horizontal, LayoutConstants.horizontalPadding)

                Button {
                    showParentSummaryAlert = true
                } label: {
                    Text("Send Parent Summary")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.primaryTeal, in: Capsule())
                }
                .buttonStyle(.plain)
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
            ZStack {
                Circle()
                    .fill(Color.primaryTeal.opacity(0.30))
                    .frame(width: Layout.fabSize, height: Layout.fabSize)
                    .blur(radius: 12)
                    .scaleEffect(fabPulse ? 1.35 : 0.9)
                    .opacity(fabPulse ? 0.14 : 0.34)
                Circle()
                    .fill(Color.primaryTeal)
                    .frame(width: Layout.fabSize, height: Layout.fabSize)
                    .overlay {
                        Circle().stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                    }
                    .shadow(color: Color.primaryTeal.opacity(0.45), radius: 12, x: 0, y: 6)
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.white)
            }
            .frame(width: Layout.fabSize, height: Layout.fabSize)
        }
        .padding(.trailing, Layout.fabTrailingPadding)
        .padding(.bottom, Layout.fabBottomPadding)
        .accessibilityLabel("Add Entry")
        .accessibilityIdentifier("DiaryAddEntryButton")
    }

    /// Binds model context and primes the first fetch.
    private func refreshEntries() {
        viewModel.bind(modelContext: modelContext)
        viewModel.refreshEntries()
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
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}

#Preview("Profile") {
    ChildDiaryPreviewHost(initialSegment: 1)
        .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
