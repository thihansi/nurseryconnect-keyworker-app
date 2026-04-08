//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: Assigned children list — Liquid Glass aesthetic; colours from Assets.xcassets.
//  Created by Thihansi Gunawardena on 2026-04-03.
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
                    ChildCardView(
                        profile: ChildCardProfile(
                            child: child,
                            summary: childListViewModel.dailySummaries[child.id],
                            hasActiveIncident: incidentViewModel.hasUnresolvedIncident(for: child.id)
                        )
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
