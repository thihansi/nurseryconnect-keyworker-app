//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: iOS 18 "My Children" dashboard — animated mesh gradient, Liquid Glass cards.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftData
import SwiftUI

// MARK: - Layout constants

private enum MyChildrenListLayout {
    static let scrollBottomInset: CGFloat = 120
    static let fabTrailingPadding: CGFloat = 22
    static let fabBottomPadding: CGFloat = 32
    static let heroTopOverlap: CGFloat = 0
    static let heroCardCornerRadius: CGFloat = 24
    static let sectionSpacing: CGFloat = 14
    static let horizontalPadding: CGFloat = 20
}

// MARK: - Navigation route

private struct DiaryRoute: Hashable {
    let childId: UUID
    let initialSegment: Int
}

// MARK: - MyChildrenListView

/// Root list of children for the keyworker — iOS 18 premium Liquid Glass redesign.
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

    // Animated mesh gradient phase
    @State private var meshPhase: CGFloat = 0

    // MARK: Computed helpers

    private var assignedCount: Int   { childListViewModel.children.count }
    private var checkedInCount: Int  { childListViewModel.children.filter { childListViewModel.isCheckedIn(for: $0.id) }.count }
    private var allergyCount: Int    { childListViewModel.children.filter { !$0.allergies.isEmpty }.count }
    private var noEntriesCount: Int  { childListViewModel.children.filter { childListViewModel.todayEntryCount(for: $0.id) == 0 }.count }

    private var filteredChildren: [Child] {
        childListViewModel.children
            .filter { child in
                child.matchesSearch(searchText) && matchesSelectedFilter(for: child)
            }
            .sorted { a, b in
                let aPresent = childListViewModel.isCheckedIn(for: a.id)
                let bPresent = childListViewModel.isCheckedIn(for: b.id)
                if aPresent != bPresent { return aPresent }
                return a.displayName.localizedStandardCompare(b.displayName) == .orderedAscending
            }
    }

    private var heroShiftGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return Strings.ChildList.heroGreetingMorning
        case 12..<17: return Strings.ChildList.heroGreetingAfternoon
        case 17..<22: return Strings.ChildList.heroGreetingEvening
        default:      return Strings.ChildList.heroGreetingNight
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
                .padding(.horizontal, MyChildrenListLayout.horizontalPadding)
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
                // Start slow mesh phase animation
                withAnimation(.linear(duration: 12).repeatForever(autoreverses: true)) {
                    meshPhase = 1
                }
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
                if new == nil { childListViewModel.recomputeAggregatesFromStore() }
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

    // MARK: - Animated Mesh Background

    @ViewBuilder
    private var backgroundLayer: some View {
        // Deep lavender base
        Color(hex: "#EDE8F8").ignoresSafeArea()

        // Animated soft blossom orb — top-right
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(hex: "#F4C6D0").opacity(0.75), Color(hex: "#F4C6D0").opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 180
                )
            )
            .frame(width: 360, height: 360)
            .blur(radius: 48)
            .offset(x: 140 + meshPhase * 18, y: -260 - meshPhase * 12)
            .allowsHitTesting(false)

        // Lavender orb — top-left
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(hex: "#C9B8F0").opacity(0.70), Color(hex: "#C9B8F0").opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 160
                )
            )
            .frame(width: 320, height: 320)
            .blur(radius: 56)
            .offset(x: -120 + meshPhase * 10, y: -180 + meshPhase * 8)
            .allowsHitTesting(false)

        // Mint orb — mid-right
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(hex: "#B8EAE0").opacity(0.55), Color(hex: "#B8EAE0").opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 130
                )
            )
            .frame(width: 260, height: 260)
            .blur(radius: 44)
            .offset(x: 150 - meshPhase * 14, y: 220 + meshPhase * 10)
            .allowsHitTesting(false)

        // Peach orb — bottom-left
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color(hex: "#FAD9C1").opacity(0.55), Color(hex: "#FAD9C1").opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 150
                )
            )
            .frame(width: 300, height: 300)
            .blur(radius: 60)
            .offset(x: -80 - meshPhase * 8, y: 480 - meshPhase * 16)
            .allowsHitTesting(false)
    }

    // MARK: - Hero Header Card

    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // YOUR ROSTER eyebrow
            Text("YOUR ROSTER")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color(hex: "#7C5CFC").opacity(0.75))
                .tracking(2.0)
                .padding(.bottom, 6)

            // Keyworker name + greeting + date row
            HStack(alignment: .center, spacing: 14) {
                heroBrandIcon

                VStack(alignment: .leading, spacing: 5) {
                    Text(AppConstants.currentKeyworkerName)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(Color(hex: "#1A1A2E"))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("\(heroShiftGreeting) · \(Date().ncFormattedFullDayDate())")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color(hex: "#6B6B8A"))
                        .fixedSize(horizontal: false, vertical: true)

                    Group {
                        if childListViewModel.showUpdatedJustNow {
                            Text(Strings.ChildList.updatedJustNow)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Color.successGreen)
                                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        } else if let ts = childListViewModel.lastRefreshedAt {
                            Text("\(Strings.ChildList.lastUpdatedPrefix) \(ts.ncFormattedShortTime())")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(Color.textTertiary)
                                .transition(.opacity)
                        }
                    }
                    .animation(.easeInOut(duration: 0.35), value: childListViewModel.showUpdatedJustNow)
                    .animation(.easeInOut(duration: 0.25), value: childListViewModel.lastRefreshedAt)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                attendancePill
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background {
            RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                        .fill(Color.white.opacity(0.62))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.80), Color.white.opacity(0.25)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: Color.black.opacity(0.08), radius: 32, x: 0, y: 8)
                .shadow(color: Color(hex: "#7C5CFC").opacity(0.08), radius: 12, x: 0, y: 4)
        }
        .padding(.top, MyChildrenListLayout.heroTopOverlap)
    }

    // MARK: Brand icon

    private var heroBrandIcon: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#C9B8F0").opacity(0.60), Color(hex: "#B8EAE0").opacity(0.50)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 62, height: 62)
                .blur(radius: 10)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#A78BFA"), Color(hex: "#6B48D4"), Color(hex: "#7C9FD4")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 54, height: 54)
                .overlay {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.80), Color.white.opacity(0.20)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
                .shadow(color: Color(hex: "#7C5CFC").opacity(0.40), radius: 14, y: 5)

            Image(systemName: "person.2.fill")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.18), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }

    // MARK: Attendance pill

    private var attendancePill: some View {
        VStack(spacing: 3) {
            Text("\(checkedInCount)/\(assignedCount)")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(hex: "#1A1A2E"))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(Strings.ChildList.presentLabel)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#8B8BA8"))
                .textCase(.uppercase)
                .kerning(0.5)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule()
                        .fill(Color.white.opacity(0.35))
                }
                .overlay {
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "#7C5CFC").opacity(0.45), Color(hex: "#B8EAE0").opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
        }
        .shadow(color: Color(hex: "#7C5CFC").opacity(0.12), radius: 8, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(checkedInCount) of \(assignedCount) children present today")
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#7C5CFC").opacity(0.70))

            TextField(Strings.ChildList.searchPlaceholder, text: $searchText)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .foregroundStyle(Color(hex: "#1A1A2E"))
                .font(.body.weight(.medium))

            if !searchText.isEmpty {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(hex: "#8B8BA8"))
                        .font(.body)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule().fill(Color.white.opacity(0.58))
                }
                .overlay {
                    Capsule()
                        .stroke(
                            searchText.isEmpty
                                ? Color.white.opacity(0.65)
                                : Color(hex: "#7C5CFC").opacity(0.45),
                            lineWidth: 1
                        )
                }
        }
        .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 4)
        .animation(.easeInOut(duration: 0.2), value: searchText.isEmpty)
    }

    // MARK: - Filter Chips

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ChildrenFilter.allCases, id: \.self) { filter in
                    PremiumFilterChip(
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
            .padding(.vertical, 4)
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
                            .fill(Color(hex: "#FF4C4C").opacity(0.18))
                            .frame(minWidth: 36, minHeight: 36)
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color(hex: "#FF4C4C"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Strings.ChildList.unsubmittedIncidentTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color(hex: "#FF4C4C"))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(Strings.ChildList.unsubmittedIncidentMessage)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color(hex: "#FF4C4C").opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color(hex: "#FF4C4C").opacity(0.55))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(hex: "#FF4C4C").opacity(0.08))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color(hex: "#FF4C4C").opacity(0.35), lineWidth: 1)
                        }
                }
                .shadow(color: Color(hex: "#FF4C4C").opacity(0.18), radius: 14, y: 4)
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
                iconColor: Color(hex: "#FF4C4C"),
                title: Strings.ChildList.loadErrorTitle,
                message: Strings.ChildList.loadErrorMessage,
                retryTitle: Strings.ChildList.loadErrorRetry,
                onRetry: { childListViewModel.refresh() }
            )
        case .noAssignedChildren:
            EmptyStateView(
                icon: "person.2.slash",
                iconColor: Color(hex: "#7C5CFC"),
                title: Strings.ChildList.noAssignedTitle,
                message: Strings.ChildList.noAssignedMessage
            )
        case .noSearchResults:
            EmptyStateView(
                icon: "magnifyingglass",
                iconColor: Color(hex: "#7C5CFC"),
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
                    .tint(Color(hex: "#7C5CFC"))

                    Button {
                        scrollRestoreChildID = child.id
                        navigationPath.append(DiaryRoute(childId: child.id, initialSegment: 1))
                    } label: {
                        Label(Strings.QuickLog.swipeViewProfile, systemImage: "person.crop.circle")
                    }
                    .tint(Color(hex: "#5BBDAA"))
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
        HStack(spacing: 7) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "#8B8BA8").opacity(0.65))
            Text(Strings.ChildList.complianceFooter)
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "#8B8BA8").opacity(0.65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.18))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                }
        }
        .padding(.top, 4)
    }

    // MARK: - FAB

    private var fabButton: some View {
        VStack(spacing: 4) {
            Button {
                isPresentingQuickLogPicker = true
            } label: {
                ZStack {
                    // Violet glow halo
                    Circle()
                        .fill(Color(hex: "#6B48D4").opacity(0.35))
                        .frame(width: 80, height: 80)
                        .blur(radius: 16)

                    // Main button — radial violet gradient
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "#9B6FFF"), Color(hex: "#6B48D4")],
                                center: .center,
                                startRadius: 0,
                                endRadius: 36
                            )
                        )
                        .frame(width: 64, height: 64)
                        .overlay {
                            Circle()
                                .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                        }
                        .shadow(color: Color(hex: "#6B48D4").opacity(0.55), radius: 24, x: 0, y: 8)

                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(minWidth: 64, minHeight: 64)
            }
            .accessibilityIdentifier("QuickLogButton")
            .accessibilityLabel(Strings.QuickLog.fabAccessibilityLabel)
            .disabled(childListViewModel.children.isEmpty)
            .scaleEffect(childListViewModel.children.isEmpty ? 0.85 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: childListViewModel.children.isEmpty)

            Text("Quick Log")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.85))
                .shadow(color: Color.black.opacity(0.25), radius: 4, y: 2)
        }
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
            return "Allergy Alert (\(countOrPlaceholder(allergyCount)))"
        case .noEntries:
            return "No Entries (\(countOrPlaceholder(noEntriesCount)))"
        }
    }

    private func countOrPlaceholder(_ count: Int) -> String {
        childListViewModel.isLoading ? "—" : "\(count)"
    }
}

// MARK: - PremiumFilterChip

private struct PremiumFilterChip: View {
    let title: String
    let isSelected: Bool
    let accentColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(isSelected ? .white : Color(hex: "#5A3DB0"))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.22), value: title)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: LayoutConstants.minimumTapTarget - 4)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#7C5CFC"), Color(hex: "#A78BFA")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color(hex: "#7C5CFC").opacity(0.45), radius: 10, y: 4)
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay {
                                Capsule().fill(Color.white.opacity(0.48))
                            }
                            .overlay {
                                Capsule()
                                    .stroke(Color(hex: "#7C5CFC").opacity(0.30), lineWidth: 1)
                            }
                    }
                }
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
        case .all:       return Color(hex: "#7C5CFC")
        case .checkedIn: return Color(hex: "#5BBDAA")
        case .allergy:   return Color(hex: "#FF4C4C")
        case .noEntries: return Color(hex: "#F59E0B")
        }
    }
}

// MARK: - Private extensions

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
