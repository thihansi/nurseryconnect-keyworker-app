//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: Assigned children list — Liquid Glass aesthetic; colours from Assets.xcassets.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftData
import SwiftUI

// MARK: - Layout (screen-specific)

private enum MyChildrenListLayout {
    /// Space for tab bar and floating action button above home indicator.
    static let scrollBottomInset: CGFloat = 110
    static let fabTrailingPadding: CGFloat = 22
    static let fabBottomPadding: CGFloat = 28
    static let heroTopOverlap: CGFloat = -4
    /// Hero card uses a slightly larger radius than standard glass tiles (design brief: ~32pt heroes).
    static let heroCardCornerRadius: CGFloat = 28
    static let sectionSpacing: CGFloat = 18
}

// MARK: - DiaryRoute (navigation)

private struct DiaryRoute: Hashable {
    let childId: UUID
    let initialSegment: Int
}

// MARK: - MyChildrenListView

/// Root list of children visible to the keyworker — Liquid Glass redesign.
struct MyChildrenListView: View {
    @Binding var navigationPath: NavigationPath
    @Binding var selectedRootTab: Int
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Environment(\.modelContext) private var modelContext

    @State private var searchText = ""
    @State private var selectedFilter: ChildrenFilter = .all
    @State private var isPresentingQuickLogPicker = false
    @State private var selectedQuickLogChild: Child?
    @State private var scrollRestoreChildID: UUID?
    @State private var headerVisible = false
    @ScaledMetric(relativeTo: .body) private var fabPulseSize: CGFloat = 72
    @ScaledMetric(relativeTo: .body) private var fabMainSize: CGFloat = 58

    // MARK: Computed helpers
    private var assignedCount: Int   { childListViewModel.children.count }
    private var checkedInCount: Int  { childListViewModel.children.filter { childListViewModel.isCheckedIn(for: $0.id) }.count }
    private var allergyCount: Int    { childListViewModel.children.filter { !$0.allergies.isEmpty }.count }
    private var noEntriesCount: Int {
        childListViewModel.children.filter { childListViewModel.todayEntryCount(for: $0.id) == 0 }.count
    }

    private var filteredChildren: [Child] {
        childListViewModel.children
            .filter { child in
                child.matchesSearch(searchText) && matchesSelectedFilter(for: child)
            }
            .sorted { a, b in
                let aPresent = childListViewModel.isCheckedIn(for: a.id)
                let bPresent = childListViewModel.isCheckedIn(for: b.id)
                if aPresent != bPresent {
                    return aPresent
                }
                return a.displayName.localizedStandardCompare(b.displayName) == .orderedAscending
            }
    }

    /// Time-of-day greeting for the roster hero (UK-style day boundaries).
    private var heroShiftGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5 ..< 12: return Strings.ChildList.heroGreetingMorning
        case 12 ..< 17: return Strings.ChildList.heroGreetingAfternoon
        case 17 ..< 22: return Strings.ChildList.heroGreetingEvening
        default: return Strings.ChildList.heroGreetingNight
        }
    }

    private var contentState: ChildrenContentState {
        if childListViewModel.isLoading        { return .loading }
        if childListViewModel.didFailToLoad    { return .loadError }
        if childListViewModel.children.isEmpty { return .noAssignedChildren }
        if filteredChildren.isEmpty            { return .noSearchResults }
        return .content
    }

    // MARK: Body
    var body: some View {
        // ScrollView must be the structural root (not inside a ZStack) so the
        // navigation large title tracks scroll position and paints on first layout.
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: MyChildrenListLayout.sectionSpacing) {
                    heroHeaderCard
                    searchBar
                    filterChips
                    staleIncidentBanner
                    contentSection
                    complianceFooter
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.bottom, MyChildrenListLayout.scrollBottomInset)
            }
            .navigationTitle(Strings.ChildList.navigationTitle)
            .navigationBarTitleDisplayMode(.large)
            .scrollContentBackground(.hidden)
            .background { backgroundLayer }
            .overlay(alignment: .bottomTrailing) { fabButton }
            .accessibilityIdentifier("MyChildrenList")
            .navigationDestination(for: DiaryRoute.self) { route in
                if let child = childListViewModel.children.first(where: { $0.id == route.childId }) {
                    ChildDiaryView(child: child, initialSegment: route.initialSegment)
                } else {
                    EmptyStateView(
                        icon: "person.crop.circle.badge.questionmark",
                        iconColor: Color.textTertiary,
                        title: Strings.ChildList.noAssignedTitle,
                        message: Strings.ChildList.loadErrorMessage
                    )
                }
            }
            .refreshable {
                guard !childListViewModel.isLoading else { return }
                await Task { @MainActor in
                    childListViewModel.refresh(fromPullToRefresh: true)
                }.value
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .onAppear {
                incidentViewModel.updateStaleDraftBanner()
                headerVisible = true
            }
            .onChange(of: navigationPath.count) { oldCount, newCount in
                if newCount < oldCount {
                    childListViewModel.recomputeAggregatesFromStore()
                    if newCount == 0, let id = scrollRestoreChildID {
                        let scrollID = id
                        scrollRestoreChildID = nil
                        Task { @MainActor in
                            await Task.yield()
                            proxy.scrollTo(scrollID, anchor: UnitPoint(x: 0.5, y: 0.15))
                        }
                    }
                }
            }
            .onChange(of: selectedQuickLogChild) { _, new in
                if new == nil {
                    childListViewModel.recomputeAggregatesFromStore()
                }
            }
            .sheet(isPresented: $isPresentingQuickLogPicker) {
                QuickLogChildPickerView(children: childListViewModel.children) { child in
                    selectedQuickLogChild = child
                }
            }
            .sheet(item: $selectedQuickLogChild) { child in
                AddDiaryEntryView(
                    modelContext: modelContext,
                    child: child,
                    initialType: .activity
                )
            }
        }
    }

    // MARK: - Background Layer
    @ViewBuilder
    private var backgroundLayer: some View {
        // Solid base
        Color.softBackground.ignoresSafeArea()

        // Blossom orb — top-right (more saturated for iOS 18-style depth)
        Circle()
            .fill(Color.nurseryBlossom.opacity(0.50))
            .frame(width: 340, height: 340)
            .blur(radius: 72)
            .offset(x: 160, y: -280)
            .allowsHitTesting(false)

        // Primary brand orb — top-left
        Circle()
            .fill(Color.primaryTeal.opacity(0.42))
            .frame(width: 300, height: 300)
            .blur(radius: 72)
            .offset(x: -130, y: -200)
            .allowsHitTesting(false)

        // Sky orb — bottom
        Circle()
            .fill(Color.nurserySky.opacity(0.38))
            .frame(width: 320, height: 320)
            .blur(radius: 80)
            .offset(x: 40, y: 500)
            .allowsHitTesting(false)

        // Mint accent — mid-right
        Circle()
            .fill(Color.successGreen.opacity(0.28))
            .frame(width: 200, height: 200)
            .blur(radius: 55)
            .offset(x: 160, y: 200)
            .allowsHitTesting(false)
    }

    // MARK: - Hero Header Card
    private var heroHeaderCard: some View {
        ViewThatFits(in: .horizontal) {
            heroHeaderWide
            heroHeaderStacked
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.80))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.55), lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(0.20), radius: 32, x: 0, y: 8)
        .shadow(color: Color.primaryTeal.opacity(0.10), radius: 14, x: 0, y: 4)
        .padding(.top, MyChildrenListLayout.heroTopOverlap)
    }

    private var heroBrandIcon: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.nurseryBlossom.opacity(0.55), Color.primaryTeal.opacity(0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 58)
                .blur(radius: 12)
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.nurseryBlossom, Color.primaryTeal, Color.nurserySky],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 54, height: 54)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.75), Color.white.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5,
                        )
                )
                .shadow(color: Color.nurseryBlossom.opacity(0.45), radius: 14, y: 5)
            Image(systemName: "person.2.fill")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.18), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }

    private var heroTitleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Strings.ChildList.heroRosterEyebrow)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color(hex: "#555577"))
                .tracking(1.1)
                .textCase(.uppercase)
            Text(AppConstants.currentKeyworkerName)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(Color(hex: "#1C1C2E"))
                .lineLimit(2)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Text("\(heroShiftGreeting) · \(Date().ncFormattedFullDayDate())")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(hex: "#3A3A5C"))
                .fixedSize(horizontal: false, vertical: true)
            Group {
                if childListViewModel.showUpdatedJustNow {
                    Text(Strings.ChildList.updatedJustNow)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.successGreen)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else if let ts = childListViewModel.lastRefreshedAt {
                    Text("\(Strings.ChildList.lastUpdatedPrefix) \(ts.ncFormattedShortTime())")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            }
            .padding(.top, 2)
            .animation(.easeInOut(duration: 0.35), value: childListViewModel.showUpdatedJustNow)
            .animation(.easeInOut(duration: 0.25), value: childListViewModel.lastRefreshedAt)
        }
    }

    private var attendancePill: some View {
        VStack(spacing: 3) {
            Text("\(checkedInCount)/\(assignedCount)")
                .font(.title3.weight(.heavy))
                .foregroundStyle(Color.textPrimary)
                .monospacedDigit()
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .multilineTextAlignment(.center)
            Text(Strings.ChildList.presentLabel)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.textTertiary)
                .textCase(.uppercase)
                .kerning(0.4)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.primaryTeal.opacity(0.55),
                            Color.nurseryBlossom.opacity(0.35),
                            Color.nurserySky.opacity(0.35),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing,
                    ),
                    lineWidth: 1,
                )
        }
        .shadow(color: Color.primaryTeal.opacity(0.12), radius: 8, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(checkedInCount) of \(assignedCount) children present today")
    }

    private var heroHeaderWide: some View {
        HStack(alignment: .center, spacing: 14) {
            heroBrandIcon
            heroTitleBlock
                .layoutPriority(1)
            Spacer(minLength: 8)
            attendancePill
        }
    }

    private var heroHeaderStacked: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                heroBrandIcon
                Spacer(minLength: 8)
                attendancePill
            }
            heroTitleBlock
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textTertiary)
            TextField(Strings.ChildList.searchPlaceholder, text: $searchText)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .foregroundStyle(Color.textPrimary)
                .font(.body.weight(.medium))
            if !searchText.isEmpty {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.textTertiary)
                        .font(.body)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .ncGlassCard(radius: 18)
    }

    // MARK: - Filter Chips
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ChildrenFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filterChipTitle(for: filter),
                        isSelected: selectedFilter == filter,
                        accentColor: filter.accentColor
                    ) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.vertical, 3)
        }
    }

    // MARK: - Stale Incident Banner
    @ViewBuilder
    private var staleIncidentBanner: some View {
        if incidentViewModel.showDraftStaleBanner {
            Button {
                selectedRootTab = 1
            } label: {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.alertRed.opacity(0.20))
                            .frame(minWidth: 34, minHeight: 34)
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.alertRed)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(Strings.ChildList.unsubmittedIncidentTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color.alertRed)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(Strings.ChildList.unsubmittedIncidentMessage)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.alertRed.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.alertRed.opacity(0.6))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.alertRed.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.alertRed.opacity(0.38), lineWidth: 1)
                )
                .shadow(color: Color.alertRed.opacity(0.15), radius: 12, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Strings.A11y.goToUnsubmittedIncident)
        }
    }

    // MARK: - Content Section
    @ViewBuilder
    private var contentSection: some View {
        switch contentState {
        case .loading:
            LoadingStateView(message: Strings.ChildList.loadingChildren)
        case .loadError:
            EmptyStateView(
                icon: "exclamationmark.triangle.fill",
                iconColor: Color.alertRed,
                title: Strings.ChildList.loadErrorTitle,
                message: Strings.ChildList.loadErrorMessage,
                retryTitle: Strings.ChildList.loadErrorRetry,
                onRetry: { childListViewModel.refresh() }
            )
        case .noAssignedChildren:
            EmptyStateView(
                icon: "person.2.slash",
                iconColor: Color.primaryTeal,
                title: Strings.ChildList.noAssignedTitle,
                message: Strings.ChildList.noAssignedMessage
            )
        case .noSearchResults:
            EmptyStateView(
                icon: "magnifyingglass",
                iconColor: Color.nurserySky,
                title: Strings.ChildList.noSearchTitle,
                message: Strings.ChildList.noSearchMessage
            )
        case .content:
            ForEach(filteredChildren, id: \.id) { child in
                Button {
                    scrollRestoreChildID = child.id
                    navigationPath.append(DiaryRoute(childId: child.id, initialSegment: 0))
                } label: {
                    ChildSummaryCard(
                        child: child,
                        todayCount: childListViewModel.todayEntryCount(for: child.id),
                        isCheckedIn: childListViewModel.isCheckedIn(for: child.id),
                        latestEntry: childListViewModel.latestEntry(for: child.id)
                    )
                }
                .buttonStyle(.plain)
                .id(child.id)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button {
                        selectedQuickLogChild = child
                    } label: {
                        Label(Strings.QuickLog.swipeQuickLog, systemImage: "plus.circle.fill")
                    }
                    .tint(Color.primaryTeal)

                    Button {
                        scrollRestoreChildID = child.id
                        navigationPath.append(DiaryRoute(childId: child.id, initialSegment: 1))
                    } label: {
                        Label(Strings.QuickLog.swipeViewProfile, systemImage: "person.crop.circle")
                    }
                    .tint(Color.nurserySky)
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
    }

    // MARK: - Compliance Footer
    private var complianceFooter: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield.fill")
                .font(.caption)
                .foregroundStyle(Color.textTertiary.opacity(0.7))
            Text(Strings.ChildList.complianceFooter)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.textTertiary.opacity(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .padding(.top, 4)
    }

    // MARK: - FAB
    @State private var fabPulse = false

    private var fabButton: some View {
        Button {
            isPresentingQuickLogPicker = true
        } label: {
            ZStack {
                // Ambient pulse ring
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.nurseryBlossom.opacity(0.45), Color.primaryTeal.opacity(0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: fabPulseSize, height: fabPulseSize)
                    .opacity(0.55)

                // Main button
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.nurseryBlossom, Color.primaryTeal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: fabMainSize, height: fabMainSize)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.45), lineWidth: 1.5)
                    )
                    .shadow(color: Color.nurseryBlossom.opacity(0.55), radius: 18, y: 8)
                    .shadow(color: Color.primaryTeal.opacity(0.30), radius: 6, y: 2)

                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
            }
            .frame(minWidth: LayoutConstants.minimumTapTarget, minHeight: LayoutConstants.minimumTapTarget)
        }
        .accessibilityIdentifier("QuickLogButton")
        .accessibilityLabel(Strings.QuickLog.fabAccessibilityLabel)
        .disabled(childListViewModel.children.isEmpty)
        .scaleEffect(childListViewModel.children.isEmpty ? 0.85 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: childListViewModel.children.isEmpty)
        .padding(.trailing, MyChildrenListLayout.fabTrailingPadding)
        .padding(.bottom, MyChildrenListLayout.fabBottomPadding)
    }

    // MARK: - Helpers
    private func matchesSelectedFilter(for child: Child) -> Bool {
        switch selectedFilter {
        case .all:       return true
        case .checkedIn: return childListViewModel.isCheckedIn(for: child.id)
        case .allergy:   return !child.allergies.isEmpty
        case .noEntries: return childListViewModel.todayEntryCount(for: child.id) == 0
        }
    }

    private func filterChipTitle(for filter: ChildrenFilter) -> String {
        switch filter {
        case .all:
            return "All (\(countOrPlaceholder(assignedCount)))"
        case .checkedIn:
            return "Checked In (\(countOrPlaceholder(checkedInCount)))"
        case .allergy:
            return "Allergy (\(countOrPlaceholder(allergyCount)))"
        case .noEntries:
            return "No Entries (\(countOrPlaceholder(noEntriesCount)))"
        }
    }

    private func countOrPlaceholder(_ count: Int) -> String {
        childListViewModel.isLoading ? "—" : "\(count)"
    }
}

// MARK: - FilterChip

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let accentColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(isSelected ? accentColor : Color(hex: "#3A3A5C"))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.22), value: title)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: LayoutConstants.minimumTapTarget - 4)
                .background {
                    if isSelected {
                        Capsule().fill(accentColor.opacity(0.16))
                    } else {
                        Capsule().fill(Color.white.opacity(0.22))
                    }
                }
                .overlay(
                    Capsule().stroke(
                        isSelected ? accentColor.opacity(0.60) : Color.white.opacity(0.48),
                        lineWidth: 1.2
                    )
                )
                .shadow(
                    color: isSelected ? accentColor.opacity(0.18) : .clear,
                    radius: 8,
                    y: 3
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - ChildSummaryCard

private struct ChildSummaryCard: View {
    let child: Child
    let todayCount: Int
    let isCheckedIn: Bool
    let latestEntry: DiaryEntry?

    // shimmerPhase removed — animations disabled
    @ScaledMetric(relativeTo: .body) private var avatarGlowSize: CGFloat = 68
    @ScaledMetric(relativeTo: .body) private var avatarRingSize: CGFloat = 64
    @ScaledMetric(relativeTo: .body) private var entryTypeIconFrame: CGFloat = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            childCardTopRow
                .padding(.horizontal, 16)
                .padding(.vertical, 18)

            if isCheckedIn {
                Divider()
                    .padding(.horizontal, LayoutConstants.horizontalPadding)

                activityMiniCard
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.75))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.40), lineWidth: 1.5)
        }
        .shadow(color: Color.black.opacity(0.20), radius: 32, x: 0, y: 8)
        .shadow(color: shadowTint, radius: 8, y: 3)
        .overlay(alignment: .leading) {
            accentStripe
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilitySummary))
    }

    private var childNameMetaColumn: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(child.displayName)
                .font(.title3.weight(.heavy))
                .foregroundStyle(Color(hex: "#1C1C2E"))
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Text(ageSummary)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#3A3A5C"))
                .fixedSize(horizontal: false, vertical: true)
            Label(child.roomName, systemImage: "door.right.hand.open")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.primaryTeal)
                .labelStyle(.titleAndIcon)
                .fixedSize(horizontal: false, vertical: true)
            Text(todayCount == 1 ? "1 entry today" : "\(todayCount) entries today")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color(hex: "#555577"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Single top-aligned row keeps the name aligned with the avatar even when multiple
    /// trailing badges stack (e.g. Absent + No Photo Consent).
    private var childCardTopRow: some View {
        HStack(alignment: .top, spacing: 14) {
            avatarStack
            childNameMetaColumn
                .layoutPriority(1)
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 6) {
                statusColumn
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private var accessibilitySummary: String {
        let allergy = child.allergies.isEmpty ? "" : ", has allergy recorded"
        let photo = child.hasPhotographyConsent ? "" : ", photography consent not given"
        return "\(child.displayName), \(ageSummary), \(isCheckedIn ? "checked in" : "absent"), \(todayCount) diary entries today\(allergy)\(photo)"
    }

    // MARK: Avatar Stack
    private var avatarStack: some View {
        ZStack {
            // Soft glow halo
            Circle()
                .fill(avatarGlowColor.opacity(0.25))
                .frame(width: avatarGlowSize, height: avatarGlowSize)
                .blur(radius: 10)

            // Glass ring — thin, bright
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.85),
                            avatarGlowColor.opacity(0.35),
                            Color.white.opacity(0.25)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: avatarRingSize, height: avatarRingSize)

            ChildAvatarView(
                name: child.preferredName.isEmpty ? child.fullName : child.preferredName,
                colorHex: child.profileColorHex,
                size: 56
            )
        }
    }

    // MARK: Status column
    @ViewBuilder
    private var statusColumn: some View {
        statusPill
        if !child.hasPhotographyConsent {
            photoConsentPill
        }
    }

    @ViewBuilder
    private var statusPill: some View {
        if !isCheckedIn {
            pillView(
                icon: "moon.fill",
                label: "Absent",
                fg: Color.textTertiary,
                bg: Color.white.opacity(0.25),
                border: Color.white.opacity(0.45),
                accessibilityLabel: "Child is absent today"
            )
        } else if child.allergies.isEmpty {
            pillView(
                icon: "checkmark.circle.fill",
                label: "Checked In",
                fg: Color.successGreen,
                bg: Color.successGreen.opacity(0.15),
                border: Color.successGreen.opacity(0.45),
                accessibilityLabel: "Checked in, no allergies"
            )
        } else {
            allergyBadge
                .accessibilityLabel("Allergy alert: \(child.allergies.joined(separator: ", "))")
        }
    }

    /// Fully opaque red allergy badge — no glass effect.
    private var allergyBadge: some View {
        Label("Allergy", systemImage: "exclamationmark.triangle.fill")
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(Color(hex: "#FF3B30"), in: Capsule())
    }

    /// Solid capsule — matches allergy badge hierarchy; high contrast (white on orange).
    private var photoConsentPill: some View {
        Label("No Photo Consent", systemImage: SFSymbolCompat.noPhotoConsent)
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(Color(hex: "#FF9500"), in: Capsule())
            .accessibilityLabel(Strings.A11y.photographyConsentNotGiven)
    }

    private func pillView(
        icon: String,
        label: String,
        fg: Color,
        bg: Color,
        border: Color,
        accessibilityLabel: String?
    ) -> some View {
        Label(label, systemImage: icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(fg)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(bg, in: Capsule())
            .overlay(Capsule().stroke(border, lineWidth: 1))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? label)
    }

    // MARK: Activity Mini-card
    private var activityMiniCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            activityMiniHeader

            if let entry = latestEntry {
                activityEntryDetail(entry)
            } else {
                activityEmptyStats
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(activity_bgFill)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.65), Color.white.opacity(0.20)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }

    private var activityMiniHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 8) {
                activityMiniTitleGroup
                Spacer(minLength: 8)
                if let entry = latestEntry {
                    activityTimeAndCompliance(for: entry)
                }
            }
            VStack(alignment: .leading, spacing: 10) {
                activityMiniTitleGroup
                if let entry = latestEntry {
                    activityTimeAndCompliance(for: entry)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var activityMiniTitleGroup: some View {
        HStack(spacing: 6) {
            Image(systemName: "clock.fill")
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.primaryTeal)
            Text("LATEST ACTIVITY")
                .font(.caption2.weight(.heavy))
                .foregroundStyle(Color(hex: "#555577"))
                .kerning(0.8)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func activityTimeAndCompliance(for entry: DiaryEntry) -> some View {
        HStack(spacing: 8) {
            Text(entry.timestamp.ncFormattedShortTime())
                .font(.headline.weight(.bold))
                .foregroundStyle(Color(hex: "#1C1C2E"))
                .monospacedDigit()
            TimestampComplianceInfoButton()
        }
    }

    private func activityEntryDetail(_ entry: DiaryEntry) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) {
                activityEntryTypeIcon(for: entry)
                activityEntryTextColumn(for: entry)
                    .layoutPriority(1)
            }
            VStack(alignment: .leading, spacing: 10) {
                activityEntryTypeIcon(for: entry)
                    .frame(maxWidth: .infinity, alignment: .leading)
                activityEntryTextColumn(for: entry)
            }
        }
    }

    private func activityEntryTypeIcon(for entry: DiaryEntry) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(entryTypeColor(entry).opacity(0.18))
                .frame(minWidth: entryTypeIconFrame, minHeight: entryTypeIconFrame)
            Image(systemName: entryTypeIcon(entry))
                .font(.headline.weight(.semibold))
                .foregroundStyle(entryTypeColor(entry))
        }
    }

    private func activityEntryTextColumn(for entry: DiaryEntry) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.entryType?.displayTitle ?? "Update")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color(hex: "#555577"))
                .textCase(.uppercase)
                .kerning(0.5)
                .fixedSize(horizontal: false, vertical: true)
            Text(entry.details.isEmpty ? "No notes added" : entry.details)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#1C1C2E"))
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var activityEmptyStats: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) {
                miniStat(icon: "door.right.hand.open", label: "Room", value: child.roomName, color: Color.primaryTeal)
                miniStat(icon: "note.text", label: "Today", value: "\(todayCount) entries", color: Color.nurserySky)
            }
            VStack(alignment: .leading, spacing: 12) {
                miniStat(icon: "door.right.hand.open", label: "Room", value: child.roomName, color: Color.primaryTeal)
                miniStat(icon: "note.text", label: "Today", value: "\(todayCount) entries", color: Color.nurserySky)
            }
        }
    }

    private var activity_bgFill: some ShapeStyle {
        AnyShapeStyle(Color.white.opacity(0.45))
    }

    private func miniStat(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(label.uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color(hex: "#555577"))
                    .kerning(0.4)
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color(hex: "#1C1C2E"))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Accent Stripe
    private var accentStripe: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [stripeColor, stripeColor.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 4)
            .padding(.vertical, 16)
            .padding(.leading, 5)
    }

    // Shimmer overlay removed — all animations disabled per design spec.

    // MARK: Computed styling
    private var ageSummary: String {
        let comps = Calendar.current.dateComponents([.year, .month], from: child.dateOfBirth, to: Date())
        let y = max(comps.year ?? 0, 0)
        let m = max(comps.month ?? 0, 0)
        return "\(y)y \(m)m"
    }

    private var avatarGlowColor: Color {
        child.allergies.isEmpty ? Color.primaryTeal : Color.alertRed
    }

    private var stripeColor: Color {
        if !isCheckedIn         { return Color.nurseryCloud }
        if !child.allergies.isEmpty { return Color.alertRed }
        return Color.primaryTeal
    }

    private var cardBorderGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.82),
                child.allergies.isEmpty ? Color.primaryTeal.opacity(0.18) : Color.alertRed.opacity(0.28)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var shadowTint: Color {
        child.allergies.isEmpty
            ? Color.primaryTeal.opacity(0.22)
            : Color.alertRed.opacity(0.20)
    }

    private func entryTypeColor(_ entry: DiaryEntry) -> Color {
        guard let type = entry.entryType else { return Color.nurseryCloud }
        switch type {
        case .meal:      return Color.nurseryPeach
        case .sleep:     return Color.nurserySky
        case .activity:  return Color.successGreen
        case .wellbeing: return Color.warningAmber
        case .nappy:     return Color.primaryTeal
        case .milestone: return Color.nurseryBlossom
        case .arrival, .departure: return Color.nurseryCloud
        }
    }

    private func entryTypeIcon(_ entry: DiaryEntry) -> String {
        guard let type = entry.entryType else { return "text.bubble.fill" }
        switch type {
        case .meal:      return "fork.knife"
        case .sleep:     return "moon.zzz.fill"
        case .activity:  return "figure.play"
        case .wellbeing: return "face.smiling.inverse"
        case .nappy:     return "drop.fill"
        case .milestone: return "star.fill"
        case .arrival:   return "arrow.right.circle.fill"
        case .departure: return "arrow.left.circle.fill"
        }
    }
}

// MARK: - Supporting enums

private enum ChildrenContentState {
    case loading, loadError, noAssignedChildren, noSearchResults, content
}

private enum ChildrenFilter: CaseIterable {
    case all, checkedIn, allergy, noEntries

    var accentColor: Color {
        switch self {
        case .all:       return Color.primaryTeal
        case .checkedIn: return Color.successGreen
        case .allergy:   return Color.alertRed
        case .noEntries: return Color.warningAmber
        }
    }
}

// MARK: - Private Extensions

private extension Child {
    var displayName: String { preferredName.isEmpty ? fullName : preferredName }
    func matchesSearch(_ text: String) -> Bool {
        text.isEmpty
            || preferredName.localizedCaseInsensitiveContains(text)
            || fullName.localizedCaseInsensitiveContains(text)
    }
}

// MARK: - QuickLogChildPickerView

private struct QuickLogChildPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    let children: [Child]
    let onSelect: (Child) -> Void

    private var filteredChildren: [Child] {
        children.filter { $0.matchesSearch(searchText) }
    }

    var body: some View {
        NavigationStack {
            List(filteredChildren, id: \.id) { child in
                Button {
                    onSelect(child)
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        ChildAvatarView(
                            name: child.preferredName.isEmpty ? child.fullName : child.preferredName,
                            colorHex: child.profileColorHex,
                            size: 42
                        )
                        VStack(alignment: .leading, spacing: 3) {
                            Text(child.displayName)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(Color.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(child.fullName)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            .scrollContentBackground(.hidden)
            .background(Color.softBackground.ignoresSafeArea())
            .searchable(text: $searchText, prompt: Strings.QuickLog.searchPlaceholder)
            .navigationTitle(Strings.QuickLog.sheetTitle)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .font(.body.weight(.semibold))
                }
            }
        }
    }
}

// MARK: - Preview

private struct MyChildrenListPreviewHost: View {
    @State private var path = NavigationPath()
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack(path: $path) {
            MyChildrenListView(navigationPath: $path, selectedRootTab: $selectedTab)
        }
        .environmentObject(ChildListViewModel())
        .environmentObject(IncidentViewModel())
        .modelContainer(
            for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self],
            inMemory: true
        )
    }
}

#Preview("Default") {
    MyChildrenListPreviewHost()
}

#Preview("Accessibility XXXL") {
    MyChildrenListPreviewHost()
        .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
}
