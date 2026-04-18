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
        static let fabSize: CGFloat = 52
        static let fabTrailingPadding: CGFloat = 20
        static let fabBottomPadding: CGFloat = 124
        static let scrollBottomInset: CGFloat = 150
        static let cardSpacing: CGFloat = 12
        static let topHeaderSpacer: CGFloat = 222
        static let headerBackdropHeight: CGFloat = 222
    }

    /// Child profile shown by the screen.
    let child: Child
    /// Optional initial tab index supplied by navigation.
    let initialSegment: Int
    @Binding var selectedRootTab: Int

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @EnvironmentObject private var notificationsViewModel: NotificationsViewModel
    @StateObject private var viewModel: DiaryViewModel
    @StateObject private var attendanceViewModel: AttendanceViewModel
    @State private var selectedTab: DiaryTab
    @State private var scrollOffset: CGFloat = 0
    @State private var showAddEntrySheet = false
    @State private var showCheckInPage = false
    @State private var showCheckOutPage = false
    @State private var showNotifications = false
    @State private var checkInDraft = AttendanceCheckInDraft()
    @State private var checkOutDraft = AttendanceCheckOutDraft()
    @State private var sheetCollectors: [AuthorisedCollector] = []
    @State private var capturedCheckInTime = Date()
    @State private var capturedCheckOutTime = Date()

    /// Creates the diary screen for a child.
    /// - Parameters:
    ///   - child: Target child profile.
    ///   - initialSegment: Optional incoming segment index (`0` diary, `1` profile).
    init(child: Child, initialSegment: Int = 0, selectedRootTab: Binding<Int> = .constant(0)) {
        self.child = child
        self.initialSegment = initialSegment
        _selectedRootTab = selectedRootTab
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
                    GlassSegmentedControl(selection: $selectedTab)
                        .padding(.horizontal, LayoutConstants.horizontalPadding)
                    contentView
                }
                .padding(.top, 8)
                .padding(.bottom, Layout.scrollBottomInset)
            }
            .coordinateSpace(name: "scroll")
            .background(Color.ncBackgroundCanvas)
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                scrollOffset = value
            }

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.ncBackgroundCanvas)
                    .frame(height: Layout.headerBackdropHeight)
                    .overlay(alignment: .top) {
                        CollapsingChildHeaderView(
                            child: child,
                            scrollOffset: scrollOffset,
                            attendanceRecord: attendanceViewModel.todaysRecord,
                            onTapCheckIn: openCheckInFlow,
                            onTapCheckOut: openCheckOutFlow
                        )
                        .padding(.horizontal, LayoutConstants.horizontalPadding)
                        .padding(.top, 8)
                    }
                Spacer(minLength: 0)
            }

            if selectedTab == .todaysDiary {
                VStack {
                    Spacer(minLength: 0)
                    HStack {
                        Spacer(minLength: 0)
                        addEntryButton
                    }
                }
            }
        }
        .navigationTitle("Daily Diary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .nurseryNavBar(
            notificationCount: notificationsViewModel.unreadCount,
            initials: keyworkerInitials,
            nurseryName: AppConstants.currentNurseryName,
            isRootScreen: false,
            onNotifications: { showNotifications = true },
            onProfile: { selectedRootTab = 2 }
        )
        .navigationDestination(isPresented: $showNotifications) {
            NotificationsView(selectedRootTab: $selectedRootTab)
        }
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
            .nurseryNavBar(
                notificationCount: notificationsViewModel.unreadCount,
                initials: keyworkerInitials,
                nurseryName: AppConstants.currentNurseryName,
                isRootScreen: false,
                onNotifications: { showNotifications = true },
                onProfile: { selectedRootTab = 2 }
            )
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
            .nurseryNavBar(
                notificationCount: notificationsViewModel.unreadCount,
                initials: keyworkerInitials,
                nurseryName: AppConstants.currentNurseryName,
                isRootScreen: false,
                onNotifications: { showNotifications = true },
                onProfile: { selectedRootTab = 2 }
            )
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
                DiaryDashboardStripView(entries: viewModel.entries)
                Text("DIARY ENTRIES")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(Color.ncTextTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, LayoutConstants.horizontalPadding)
                    .padding(.top, 2)
                    .padding(.bottom, 6)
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
                    .foregroundStyle(Color.white)
                    .shadow(color: Color.white.opacity(0.4), radius: 2, x: 0, y: 0)
            }
            .frame(width: Layout.fabSize, height: Layout.fabSize)
            .shadow(color: Color(hex: "#A898FF").opacity(0.42), radius: 16, x: 0, y: 10)
            .shadow(color: Color.black.opacity(0.16), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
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

    private var keyworkerInitials: String {
        let parts = AppConstants.currentKeyworkerName.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)).uppercased() }.joined()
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
        .environmentObject(NotificationsViewModel())
        .modelContainer(
            for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self, AuthorisedCollector.self],
            inMemory: true
        )
}

#Preview("Profile") {
    ChildDiaryPreviewHost(initialSegment: 1)
        .environmentObject(NotificationsViewModel())
        .modelContainer(
            for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self, AttendanceRecord.self, AuthorisedCollector.self],
            inMemory: true
        )
}
