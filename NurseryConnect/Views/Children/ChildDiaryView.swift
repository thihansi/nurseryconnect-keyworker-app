//
//  ChildDiaryView.swift
//  NurseryConnect
//
//  Purpose: Refactored child diary shell with collapsing header and tabbed content.
//  Created by Thihansi Gunawardena on 2026-04-11.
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
        static let scrollBottomInset: CGFloat = 150
    }

    /// Child profile shown by the screen.
    let child: Child
    /// Optional initial tab index supplied by navigation.
    let initialSegment: Int

    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: DiaryViewModel
    @StateObject private var attendanceViewModel: AttendanceViewModel
    @State private var selectedTab: DiaryTab
    @State private var scrollOffset: CGFloat = 0
    @State private var showAddEntrySheet = false
    @State private var showCheckInSheet = false
    @State private var showCheckOutSheet = false
    @State private var checkInDraft = AttendanceCheckInDraft()
    @State private var checkOutDraft = AttendanceCheckOutDraft()
    @State private var capturedCheckInTime = Date()
    @State private var capturedCheckOutTime = Date()

    /// Creates the diary screen for a child.
    /// - Parameters:
    ///   - child: Target child profile.
    ///   - initialSegment: Optional incoming segment index (`0` diary, `1` profile).
    init(child: Child, initialSegment: Int = 0) {
        self.child = child
        self.initialSegment = initialSegment
        _viewModel = StateObject(wrappedValue: DiaryViewModel(childId: child.id))
        _attendanceViewModel = StateObject(wrappedValue: AttendanceViewModel(childId: child.id))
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
                CollapsingChildHeaderView(child: child, scrollOffset: scrollOffset)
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
        .sheet(isPresented: $showAddEntrySheet, onDismiss: refreshEntries) {
            AddDiaryEntryView(modelContext: modelContext, child: child, initialType: .activity)
        }
        .sheet(isPresented: $showCheckInSheet) {
            CheckInSheet(
                childFirstName: childFirstName,
                checkInTime: capturedCheckInTime,
                collectors: attendanceViewModel.authorisedCollectors,
                draft: $checkInDraft,
                onSelectCollector: { collector in
                    checkInDraft.isUsingSomeoneElse = false
                    checkInDraft.selectedCollectorId = collector.id
                    checkInDraft.selectedCollectorRelationship = collector.relationship
                    checkInDraft.droppedOffBy = collector.name
                },
                onUseSomeoneElse: {
                    checkInDraft.isUsingSomeoneElse = true
                    checkInDraft.selectedCollectorId = nil
                    checkInDraft.selectedCollectorRelationship = nil
                    checkInDraft.droppedOffBy = ""
                }
            ) {
                if attendanceViewModel.confirmCheckIn(checkInDraft, at: capturedCheckInTime) {
                    showCheckInSheet = false
                    checkInDraft = AttendanceCheckInDraft()
                }
            }
            .presentationDetents([.height(470), .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showCheckOutSheet) {
            CheckOutSheet(
                childFirstName: childFirstName,
                checkOutTime: capturedCheckOutTime,
                collectors: attendanceViewModel.authorisedCollectors,
                draft: $checkOutDraft,
                onSelectCollector: { collector in
                    checkOutDraft.isUsingSomeoneElse = false
                    checkOutDraft.selectedCollectorId = collector.id
                    checkOutDraft.selectedCollectorRelationship = collector.relationship
                    checkOutDraft.pickedUpBy = collector.name
                    checkOutDraft.unauthorisedPickupReason = ""
                },
                onUseSomeoneElse: {
                    checkOutDraft.isUsingSomeoneElse = true
                    checkOutDraft.selectedCollectorId = nil
                    checkOutDraft.selectedCollectorRelationship = nil
                    checkOutDraft.pickedUpBy = ""
                    checkOutDraft.unauthorisedPickupReason = ""
                },
                onConfirm: {
                    if attendanceViewModel.confirmCheckOut(checkOutDraft, at: capturedCheckOutTime) {
                        showCheckOutSheet = false
                        checkOutDraft = AttendanceCheckOutDraft()
                    }
                }
            )
            .presentationDetents([.height(620), .large])
            .presentationDragIndicator(.visible)
        }
        .alert("Parent Notified", isPresented: $attendanceViewModel.showMockParentNotificationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(attendanceViewModel.lastMockParentNotificationMessage)
        }
    }

    /// Conditional content switch between diary and profile tabs.
    @ViewBuilder
    private var contentView: some View {
        switch selectedTab {
        case .todaysDiary:
            VStack(spacing: 16) {
                DiaryDashboardStripView(entries: viewModel.entries, child: child)
                AttendanceCardView(
                    record: attendanceViewModel.todaysRecord,
                    showCheckInSuccess: attendanceViewModel.showCheckInSuccess,
                    onTapCheckIn: {
                        attendanceViewModel.refresh()
                        capturedCheckInTime = Date()
                        checkInDraft = AttendanceCheckInDraft()
                        showCheckInSheet = true
                    },
                    onTapCheckOut: {
                        attendanceViewModel.refresh()
                        capturedCheckOutTime = Date()
                        checkOutDraft = AttendanceCheckOutDraft()
                        showCheckOutSheet = true
                    }
                )
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                DiaryEntryListView(entries: viewModel.entries)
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
        attendanceViewModel.bind(modelContext: modelContext)
        attendanceViewModel.refresh()
    }

    private var childFirstName: String {
        if !child.preferredName.isEmpty {
            return child.preferredName
        }
        return child.fullName.split(separator: " ").first.map(String.init) ?? child.fullName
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
        .modelContainer(
            for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self, AuthorisedCollector.self],
            inMemory: true
        )
}

#Preview("Profile") {
    ChildDiaryPreviewHost(initialSegment: 1)
        .modelContainer(
            for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self, AuthorisedCollector.self],
            inMemory: true
        )
}
