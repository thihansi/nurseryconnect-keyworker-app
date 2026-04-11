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
        static let cardSpacing: CGFloat = 12
        static let topHeaderSpacer: CGFloat = 164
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
    @State private var showCheckInPage = false
    @State private var showCheckOutPage = false
    @State private var checkInDraft = AttendanceCheckInDraft()
    @State private var checkOutDraft = AttendanceCheckOutDraft()
    @State private var sheetCollectors: [AuthorisedCollector] = []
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
                VStack(spacing: Layout.cardSpacing) {
                    ScrollOffsetReaderView()
                    Color.clear.frame(height: Layout.topHeaderSpacer)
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
            .background { diaryBackgroundLayer }
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                scrollOffset = value
            }

            VStack(spacing: 0) {
                CollapsingChildHeaderView(
                    child: child,
                    scrollOffset: scrollOffset,
                    attendanceRecord: attendanceViewModel.todaysRecord,
                    onTapCheckIn: openCheckInFlow,
                    onTapCheckOut: openCheckOutFlow
                )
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
        .navigationDestination(isPresented: $showCheckInPage) {
            CheckInSheet(
                childFirstName: childFirstName,
                checkInTime: capturedCheckInTime,
                collectors: sheetCollectors,
                showsDragHandle: false,
                draft: $checkInDraft,
                onSelectCollector: { collector in
                    checkInDraft.isUsingSomeoneElse = false
                    checkInDraft.selectedCollectorId = collector.id
                    checkInDraft.selectedCollectorRelationship = collector.relationship
                    checkInDraft.droppedOffBy = collector.name
                },
                onUseSomeoneElse: {
                    let shouldUseSomeoneElse = !checkInDraft.isUsingSomeoneElse
                    checkInDraft.isUsingSomeoneElse = shouldUseSomeoneElse
                    if shouldUseSomeoneElse {
                        checkInDraft.selectedCollectorId = nil
                        checkInDraft.selectedCollectorRelationship = nil
                        checkInDraft.droppedOffBy = ""
                    }
                }
            ) {
                if attendanceViewModel.confirmCheckIn(checkInDraft, at: capturedCheckInTime) {
                    showCheckInPage = false
                    checkInDraft = AttendanceCheckInDraft()
                }
            }
            .navigationTitle("Check In")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationDestination(isPresented: $showCheckOutPage) {
            CheckOutSheet(
                childFirstName: childFirstName,
                checkOutTime: capturedCheckOutTime,
                collectors: sheetCollectors,
                showsDragHandle: false,
                draft: $checkOutDraft,
                onSelectCollector: { collector in
                    checkOutDraft.isUsingSomeoneElse = false
                    checkOutDraft.selectedCollectorId = collector.id
                    checkOutDraft.selectedCollectorRelationship = collector.relationship
                    checkOutDraft.pickedUpBy = collector.name
                    checkOutDraft.unauthorisedPickupReason = ""
                },
                onUseSomeoneElse: {
                    let shouldUseSomeoneElse = !checkOutDraft.isUsingSomeoneElse
                    checkOutDraft.isUsingSomeoneElse = shouldUseSomeoneElse
                    if shouldUseSomeoneElse {
                        checkOutDraft.selectedCollectorId = nil
                        checkOutDraft.selectedCollectorRelationship = nil
                        checkOutDraft.pickedUpBy = ""
                        checkOutDraft.unauthorisedPickupReason = ""
                    }
                },
                onConfirm: {
                    if attendanceViewModel.confirmCheckOut(checkOutDraft, at: capturedCheckOutTime) {
                        showCheckOutPage = false
                        checkOutDraft = AttendanceCheckOutDraft()
                    }
                }
            )
            .navigationTitle("Check Out")
            .navigationBarTitleDisplayMode(.inline)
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
            VStack(spacing: Layout.cardSpacing) {
                DiaryDashboardStripView(entries: viewModel.entries, child: child)
                Text("DIARY ENTRIES")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.1)
                    .foregroundStyle(Color.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, LayoutConstants.horizontalPadding)
                    .padding(.top, 2)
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
            Circle()
                .fill(Color(hex: "#534AB7"))
                .frame(width: Layout.fabSize, height: Layout.fabSize)
                .overlay {
                    Circle().stroke(Color.white.opacity(0.4), lineWidth: 1)
                }
                .overlay {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.white)
                }
        }
        .padding(.trailing, Layout.fabTrailingPadding)
        .padding(.bottom, Layout.fabBottomPadding)
        .accessibilityLabel("Add Entry")
        .accessibilityIdentifier("DiaryAddEntryButton")
    }

    private var diaryBackgroundLayer: some View {
        GeometryReader { geo in
            ZStack {
                Color(hex: "#EEF0FF")

                LinearGradient(
                    colors: [
                        Color(hex: "#F4F5FF").opacity(0.92),
                        Color(hex: "#EEF0FF").opacity(0.82)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#FF8AC6").opacity(0.22), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 170
                        )
                    )
                    .frame(width: 320, height: 320)
                    .blur(radius: 62)
                    .position(x: geo.size.width * 0.15, y: geo.size.height * 0.12)
                    .allowsHitTesting(false)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#A898FF").opacity(0.20), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 190
                        )
                    )
                    .frame(width: 360, height: 360)
                    .blur(radius: 68)
                    .position(x: geo.size.width * 0.88, y: geo.size.height * 0.32)
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()
        }
    }

    /// Binds model context and primes the first fetch.
    private func refreshEntries() {
        viewModel.bind(modelContext: modelContext)
        viewModel.refreshEntries()
        attendanceViewModel.bind(modelContext: modelContext)
        attendanceViewModel.refresh()
        sheetCollectors = fetchAuthorisedCollectors()
    }

    private func openCheckInFlow() {
        attendanceViewModel.bind(modelContext: modelContext)
        attendanceViewModel.refresh()
        sheetCollectors = fetchAuthorisedCollectors()
        capturedCheckInTime = Date()
        checkInDraft = AttendanceCheckInDraft()
        showCheckInPage = true
    }

    private func openCheckOutFlow() {
        attendanceViewModel.bind(modelContext: modelContext)
        attendanceViewModel.refresh()
        sheetCollectors = fetchAuthorisedCollectors()
        capturedCheckOutTime = Date()
        checkOutDraft = AttendanceCheckOutDraft()
        showCheckOutPage = true
    }

    private var childFirstName: String {
        if !child.preferredName.isEmpty {
            return child.preferredName
        }
        return child.fullName.split(separator: " ").first.map(String.init) ?? child.fullName
    }

    private func fetchAuthorisedCollectors() -> [AuthorisedCollector] {
        let childId = child.id
        let descriptor = FetchDescriptor<AuthorisedCollector>(
            predicate: #Predicate { collector in
                collector.childId == childId
            },
            sortBy: [SortDescriptor(\AuthorisedCollector.name, order: .forward)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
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
