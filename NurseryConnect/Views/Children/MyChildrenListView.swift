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
    static let scrollBottomInset: CGFloat = 120   // clearance above floating tab bar
    static let fabTrailingPadding: CGFloat = 22
    static let fabBottomPadding: CGFloat = 36
    static let heroTopOverlap: CGFloat = 0
    static let heroCardCornerRadius: CGFloat = 26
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

    /// Staggered list entrance — row ids shown after delay.
    @State private var staggeredRowShown: Set<UUID> = []

    // Animated mesh gradient phase
    @State private var meshPhase: CGFloat = 0

    // MARK: Computed helpers

    private var assignedCount: Int   { childListViewModel.children.count }
    private var checkedInCount: Int  { childListViewModel.children.filter { childListViewModel.isCheckedIn(for: $0.id) }.count }
    private var allergyCount: Int    { childListViewModel.children.filter { !$0.allergies.isEmpty }.count }
    private var absentTodayCount: Int {
        childListViewModel.children.filter { !childListViewModel.isCheckedIn(for: $0.id) }.count
    }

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
                    absentTodayGhostButton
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

    // MARK: - Background
    //
    // semantic.background.canvas.light = #EEF0FF (page-level canvas behind cards)
    // Animated orbs use the four brand gradient stops:
    //   orb-1  blossom  #FF8AC6   (brand.gradient.start)
    //   orb-2  lavender #A898FF   (brand.gradient.mid / brand.primary.default)
    //   orb-3  sky      #6DD0FF   (brand.gradient.end)
    //   orb-4  mint     #5EFFC0   (modules.activities.accent.light)

    @ViewBuilder
    private var backgroundLayer: some View {
        ZStack {
            // semantic.background.canvas.light — #EEF0FF
            Color(hex: "#EEF0FF")

            // semantic.background.base.light — #F3F4FF whisper overlay
            LinearGradient(
                colors: [
                    Color(hex: "#F3F4FF").opacity(0.90),
                    Color(hex: "#EEF0FF").opacity(0.80)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Orb-1: blossom #FF8AC6 — top-left (brand.gradient.start)
            Circle()
            .fill(RadialGradient(
                colors: [Color(hex: "#FF8AC6").opacity(0.50), Color.clear],
                center: .center, startRadius: 0, endRadius: 250
            ))
            .frame(width: 500, height: 500)
            .blur(radius: 80)
            .offset(x: -100 + meshPhase * 30, y: -100 - meshPhase * 40)
            .allowsHitTesting(false)

            // Orb-2: lavender #A898FF — upper-right (brand.primary.default)
            Circle()
            .fill(RadialGradient(
                colors: [Color(hex: "#A898FF").opacity(0.45), Color.clear],
                center: .center, startRadius: 0, endRadius: 300
            ))
            .frame(width: 600, height: 600)
            .blur(radius: 80)
            .offset(x: 150 - meshPhase * 20, y: 200 - meshPhase * 15)
            .allowsHitTesting(false)

            // Orb-3: sky #6DD0FF — centre-bottom (brand.gradient.end)
            Circle()
            .fill(RadialGradient(
                colors: [Color(hex: "#6DD0FF").opacity(0.35), Color.clear],
                center: .center, startRadius: 0, endRadius: 225
            ))
            .frame(width: 450, height: 450)
            .blur(radius: 80)
            .offset(x: 120 + meshPhase * 15, y: -300 + meshPhase * 20)
            .allowsHitTesting(false)

            // Orb-4: mint #5EFFC0 — bottom-right (modules.activities)
            Circle()
            .fill(RadialGradient(
                colors: [Color(hex: "#5EFFC0").opacity(0.30), Color.clear],
                center: .center, startRadius: 0, endRadius: 150
            ))
            .frame(width: 300, height: 300)
            .blur(radius: 80)
            .offset(x: 160 - meshPhase * 10, y: 400 + meshPhase * 12)
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }

    // MARK: - Hero Header Card

    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Lavender 300 — brand.primary.default
            Text("YOUR ROSTER")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#A898FF"))
                .tracking(2.2)
                .padding(.bottom, 8)

            HStack(alignment: .center, spacing: 14) {
                heroBrandIcon

                VStack(alignment: .leading, spacing: 5) {
                    // typography.on_glass_light.primary — #252A5A
                    Text(AppConstants.currentKeyworkerName)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    // typography.on_glass_light.secondary — #6B74A8
                    Text("\(heroShiftGreeting) · \(Date().ncFormattedFullDayDate())")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(hex: "#6B74A8"))
                        .fixedSize(horizontal: false, vertical: true)

                    Group {
                        if childListViewModel.showUpdatedJustNow {
                            Text(Strings.ChildList.updatedJustNow)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Color.successGreen)
                                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        } else if let ts = childListViewModel.lastRefreshedAt {
                            // typography.on_glass_light.tertiary — #9BA3C8
                            Text("\(Strings.ChildList.lastUpdatedPrefix) \(ts.ncFormattedShortTime())")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(Color(hex: "#9BA3C8"))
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
            ZStack {
                // glass.card.backdrop_blur — .ultraThinMaterial (24px)
                RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                // glass.tint.light.card — rgba(255,255,255,0.62)
                RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.62))
            }
            .overlay(alignment: .top) {
                // glass.card.inner_highlight.light — inset 0 1px 0 rgba(255,255,255,0.9)
                RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color.white.opacity(0.90), Color.clear],
                        startPoint: .top, endPoint: .init(x: 0.5, y: 0.30)
                    ))
            }
            .overlay {
                // glass.border.light.standard — rgba(255,255,255,0.85) @ 1px
                RoundedRectangle(cornerRadius: MyChildrenListLayout.heroCardCornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.85), Color.white.opacity(0.30)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        }
        // semantic.shadow.card.light — rgba(168,152,255,0.18) + rgba(168,152,255,0.10)
        .shadow(color: Color(hex: "#A898FF").opacity(0.18), radius: 16, x: 0, y: 8)
        .shadow(color: Color(hex: "#A898FF").opacity(0.10), radius: 4,  x: 0, y: 2)
        .padding(.top, MyChildrenListLayout.heroTopOverlap)
    }

    // MARK: Brand icon
    //
    // Avatar circle uses full brand gradient: blossom → lavender
    // semantic.shadow.floating_action.light applied

    private var heroBrandIcon: some View {
        ZStack {
            // Glow halo — shadow.floating_action.light: rgba(255,138,198,0.35)
            Circle()
                .fill(Color(hex: "#FF8AC6").opacity(0.35))
                .frame(width: 68, height: 68)
                .blur(radius: 14)

            // Brand gradient circle (blossom 300 → lavender 300)
            Circle()
                .fill(LinearGradient(
                    colors: [Color(hex: "#FF8AC6"), Color(hex: "#A898FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 54, height: 54)
                .overlay {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.80), Color.white.opacity(0.20)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
                .shadow(color: Color(hex: "#FF8AC6").opacity(0.38), radius: 14, y: 5)

            // typography.on_gradient.primary — white
            Image(systemName: "person.2.fill")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.15), radius: 2, y: 1)
        }
        .accessibilityHidden(true)
    }

    // MARK: Attendance pill

    // MARK: Attendance pill
    //
    // glass.tint.light.chip — rgba(255,255,255,0.50); token border lavender.300 opacity 0.35
    // text: neutral.700 #252A5A (number) + neutral.400 #9BA3C8 (label)

    private var attendancePill: some View {
        VStack(spacing: 3) {
            Text("\(checkedInCount)/\(assignedCount)")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(hex: "#252A5A"))   // neutral.700
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(Strings.ChildList.presentLabel)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(Color(hex: "#9BA3C8"))   // neutral.400
                .textCase(.uppercase)
                .kerning(0.5)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background {
            // glass.tint.light.chip — rgba(255,255,255,0.50) + border lavender 300
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay { Capsule().fill(Color.white.opacity(0.50)) }
                .overlay {
                    Capsule().stroke(
                        LinearGradient(
                            colors: [Color(hex: "#A898FF").opacity(0.35), Color(hex: "#6DD0FF").opacity(0.20)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                }
        }
        // shadow.card.light — rgba(168,152,255,0.18)
        .shadow(color: Color(hex: "#A898FF").opacity(0.18), radius: 8, y: 3)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(checkedInCount) of \(assignedCount) children present today")
    }

    // MARK: - Search Bar

    // MARK: - Search Bar
    //
    // glass.tint.light.card — rgba(255,255,255,0.62) fill
    // glass.border.light.standard — rgba(255,255,255,0.85)
    // text: neutral.700 input; neutral.400 placeholder

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: "#A898FF").opacity(0.75))  // brand.primary.default

            TextField("", text: $searchText, prompt:
                Text(Strings.ChildList.searchPlaceholder)
                    .foregroundStyle(Color(hex: "#9BA3C8"))  // ios_safe.placeholder.light
            )
            .textInputAutocapitalization(.words)
            .disableAutocorrection(true)
            .foregroundStyle(Color(hex: "#252A5A"))           // typography.on_glass_light.primary
            .font(.system(.body, design: .rounded).weight(.medium))

            if !searchText.isEmpty {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        searchText = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(hex: "#9BA3C8"))   // neutral.400
                        .font(.body)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)                             // glass.blur.md
                .overlay { Capsule().fill(Color.white.opacity(0.62)) }// glass.tint.light.card
                .overlay {
                    Capsule()
                        .stroke(
                            searchText.isEmpty
                                ? Color.white.opacity(0.85)           // glass.border.light.standard
                                : Color(hex: "#A898FF").opacity(0.50),// brand.primary focused
                            lineWidth: 1
                        )
                }
        }
        // shadow.card.light
        .shadow(color: Color(hex: "#A898FF").opacity(0.12), radius: 10, x: 0, y: 3)
        .animation(.easeInOut(duration: 0.2), value: searchText.isEmpty)
    }

    // MARK: - Filter Chips

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ChildrenFilter.allCases, id: \.self) { filter in
                    PremiumFilterChip(
                        title: filterChipTitle(for: filter),
                        isSelected: selectedFilter == filter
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
                            .fill(Color(hex: "#FF8880").opacity(0.16))
                            .frame(minWidth: 34, minHeight: 34)
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color(hex: "#FF8880"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Strings.ChildList.unsubmittedIncidentTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color(hex: "#FF8880"))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(Strings.ChildList.unsubmittedIncidentMessage)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color(hex: "#FF8880").opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color(hex: "#FF8880").opacity(0.50))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(hex: "#FF8880").opacity(0.07))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color(hex: "#FF8880").opacity(0.30), lineWidth: 1)
                        }
                }
                .shadow(color: Color(hex: "#FF8880").opacity(0.14), radius: 12, y: 4)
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
                iconColor: Color(hex: "#FF8880"),
                title: Strings.ChildList.loadErrorTitle,
                message: Strings.ChildList.loadErrorMessage,
                retryTitle: Strings.ChildList.loadErrorRetry,
                onRetry: { childListViewModel.refresh() }
            )
        case .noAssignedChildren:
            EmptyStateView(
                icon: "person.2.slash",
                iconColor: Color(hex: "#A898FF"),
                title: Strings.ChildList.noAssignedTitle,
                message: Strings.ChildList.noAssignedMessage
            )
        case .noSearchResults:
            EmptyStateView(
                icon: "magnifyingglass",
                iconColor: Color(hex: "#A898FF"),
                title: Strings.ChildList.noSearchTitle,
                message: Strings.ChildList.noSearchMessage
            )
        case .content:
            ForEach(Array(filteredChildren.enumerated()), id: \.element.id) { index, child in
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
                .buttonStyle(ChildCardPressStyle())
                .id(child.id)
                .opacity(staggeredRowShown.contains(child.id) ? 1 : 0)
                .offset(y: staggeredRowShown.contains(child.id) ? 0 : 14)
                .task(id: "\(child.id.uuidString)|\(selectedFilter)|\(searchText)") {
                    let ms = min(index, 15)
                    try? await Task.sleep(nanoseconds: UInt64(ms) * 100_000_000)
                    await MainActor.run {
                        _ = withAnimation(.spring(response: 0.45, dampingFraction: 0.84)) {
                            staggeredRowShown.insert(child.id)
                        }
                    }
                }
                .onDisappear {
                    staggeredRowShown.remove(child.id)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button {
                        selectedQuickLogChild = child
                    } label: {
                        Label(Strings.QuickLog.swipeQuickLog, systemImage: "plus.circle.fill")
                    }
                    .tint(Color(hex: "#A898FF"))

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

    // MARK: - Absent Today (ghost control)

    private var absentTodayGhostButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                selectedFilter = selectedFilter == .absentToday ? .all : .absentToday
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 13, weight: .semibold))
                Text("Absent Today")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
            }
            .foregroundStyle(Color(hex: "#9BA3C8").opacity(selectedFilter == .absentToday ? 0.88 : 0.52))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Filters the roster to children not checked in today")
    }

    // MARK: - Compliance Footer

    private var complianceFooter: some View {
        HStack(spacing: 7) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#9BA3C8").opacity(0.60))
            Text(Strings.ChildList.complianceFooter)
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#9BA3C8").opacity(0.60))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.15))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.22), lineWidth: 1)
                }
        }
        .padding(.top, 4)
    }

    // MARK: - FAB (Quick Log)

    private var fabButton: some View {
        VStack(spacing: 4) {
            Button {
                isPresentingQuickLogPicker = true
            } label: {
                ZStack {
                    // Blossom-pink glow halo — matches shadow.floating_action.light token
                    Circle()
                        .fill(Color(hex: "#FF8AC6").opacity(0.28))
                        .frame(width: 56, height: 56)
                        .blur(radius: 14)

                    // Main button — brand gradient (blossom → lavender)
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#FF8AC6"), Color(hex: "#A898FF")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .overlay {
                            Circle()
                                .stroke(Color.white.opacity(0.32), lineWidth: 1.5)
                        }
                        .shadow(color: Color(hex: "#FF8AC6").opacity(0.40), radius: 18, x: 0, y: 7)
                        .shadow(color: Color(hex: "#A898FF").opacity(0.22), radius: 8,  x: 0, y: 3)

                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(minWidth: 56, minHeight: 56)
            }
            .accessibilityIdentifier("QuickLogButton")
            .accessibilityLabel(Strings.QuickLog.fabAccessibilityLabel)
            .disabled(childListViewModel.children.isEmpty)
            .scaleEffect(childListViewModel.children.isEmpty ? 0.85 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: childListViewModel.children.isEmpty)

            Text("Quick Log")
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(Color(hex: "#6B74A8"))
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
        case .absentToday: return !childListViewModel.isCheckedIn(for: child.id)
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
        case .absentToday:
            return "Absent Today (\(countOrPlaceholder(absentTodayCount)))"
        }
    }

    private func countOrPlaceholder(_ count: Int) -> String {
        childListViewModel.isLoading ? "—" : "\(count)"
    }
}

// MARK: - PremiumFilterChip
// Active state: lavender fill only (brand.primary.default). No per-filter accent colours.

// MARK: - PremiumFilterChip
//
// Active:   brand.primary.default #A898FF solid fill, white text
// Inactive: glass.tint.light.chip rgba(255,255,255,0.50) + glass.border.light.standard
// text:     neutral.700 #252A5A inactive; white active

private struct PremiumFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(
                    isSelected
                        ? Color.white                           // typography.on_gradient.primary
                        : Color(hex: "#252A5A").opacity(0.75)  // neutral.700
                )
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.22), value: title)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(minHeight: LayoutConstants.minimumTapTarget - 6)
                .background {
                    if isSelected {
                        // Active: lavender 300 — brand.primary.default
                        Capsule()
                            .fill(Color(hex: "#A898FF"))
                            .shadow(color: Color(hex: "#A898FF").opacity(0.38), radius: 10, y: 4)
                    } else {
                        // Inactive: glass.tint.light.chip
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay { Capsule().fill(Color.white.opacity(0.62)) }
                            .overlay {
                                Capsule()
                                    .stroke(Color.white.opacity(0.85), lineWidth: 1)
                            }
                    }
                }
        }
        .buttonStyle(.plain)
        // motion.easing.spring
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Supporting enums

private enum ChildrenContentState {
    case loading, loadError, noAssignedChildren, noSearchResults, content
}

private enum ChildrenFilter: CaseIterable {
    case all, checkedIn, allergy, absentToday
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
