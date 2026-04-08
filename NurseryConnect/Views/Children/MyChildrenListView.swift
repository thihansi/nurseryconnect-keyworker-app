//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: Assigned children list — Liquid Glass aesthetic; colours from Assets.xcassets.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-17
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
    static let sectionSpacing: CGFloat = 18
}

// MARK: - MyChildrenListView

/// Root list of children visible to the keyworker — Liquid Glass redesign.
struct MyChildrenListView: View {
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Environment(\.modelContext) private var modelContext

    @State private var searchText = ""
    @State private var selectedFilter: ChildrenFilter = .all
    @State private var isPresentingQuickLogPicker = false
    @State private var selectedQuickLogChild: Child?
    @State private var headerVisible = false

    // MARK: Computed helpers
    private var assignedCount: Int   { childListViewModel.children.count }
    private var checkedInCount: Int  { childListViewModel.children.filter { childListViewModel.isCheckedIn(for: $0.id) }.count }
    private var allergyCount: Int    { childListViewModel.children.filter { !$0.allergies.isEmpty }.count }
    private var noEntriesCount: Int {
        childListViewModel.children.filter { childListViewModel.todayEntryCount(for: $0.id) == 0 }.count
    }

    private var filteredChildren: [Child] {
        childListViewModel.children.filter { child in
            child.matchesSearch(searchText) && matchesSelectedFilter(for: child)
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
        .navigationTitle("My Children")
        .navigationBarTitleDisplayMode(.large)
        .scrollContentBackground(.hidden)
        .background { backgroundLayer }
        .overlay(alignment: .bottomTrailing) { fabButton }
        .accessibilityIdentifier("MyChildrenList")
        .refreshable { childListViewModel.refresh() }
        .toolbarBackground(Color.softBackground, for: .navigationBar)
        .toolbarBackground(.automatic, for: .navigationBar)
        .onAppear {
            incidentViewModel.updateStaleDraftBanner()
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1)) {
                headerVisible = true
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

    // MARK: - Background Layer
    @ViewBuilder
    private var backgroundLayer: some View {
        // Solid base
        Color.softBackground.ignoresSafeArea()

        // Blossom orb — top-right
        Circle()
            .fill(Color.nurseryBlossom.opacity(0.28))
            .frame(width: 340, height: 340)
            .blur(radius: 80)
            .offset(x: 160, y: -280)
            .allowsHitTesting(false)

        // Primary brand orb — top-left
        Circle()
            .fill(Color.primaryTeal.opacity(0.22))
            .frame(width: 300, height: 300)
            .blur(radius: 80)
            .offset(x: -130, y: -200)
            .allowsHitTesting(false)

        // Sky orb — bottom
        Circle()
            .fill(Color.nurserySky.opacity(0.20))
            .frame(width: 320, height: 320)
            .blur(radius: 90)
            .offset(x: 40, y: 500)
            .allowsHitTesting(false)

        // Mint accent — mid-right
        Circle()
            .fill(Color.successGreen.opacity(0.15))
            .frame(width: 200, height: 200)
            .blur(radius: 60)
            .offset(x: 160, y: 200)
            .allowsHitTesting(false)
    }

    // MARK: - Hero Header Card
    private var heroHeaderCard: some View {
        HStack(spacing: 16) {
            // Brand gradient icon with glow
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.nurseryBlossom.opacity(0.55), Color.primaryTeal.opacity(0.45)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)
                    .blur(radius: 10)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.nurseryBlossom, Color.primaryTeal, Color.nurserySky],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.55), lineWidth: 1.5)
                    )
                    .shadow(color: Color.nurseryBlossom.opacity(0.5), radius: 12, y: 4)
                Image(systemName: "person.2.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(AppConstants.currentKeyworkerName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.textPrimary)
                Text(Date().ncFormattedFullDayDate())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                if let ts = childListViewModel.lastRefreshedAt {
                    Text("Last updated \(ts.ncFormattedShortTime())")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.textTertiary)
                }
            }
            Spacer(minLength: 0)

            // Live attendance pill
            VStack(spacing: 3) {
                Text("\(checkedInCount)/\(assignedCount)")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.textPrimary)
                    .monospacedDigit()
                Text("present")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.textTertiary)
                    .textCase(.uppercase)
                    .kerning(0.4)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.primaryTeal.opacity(0.13), in: Capsule())
            .overlay(Capsule().stroke(Color.primaryTeal.opacity(0.38), lineWidth: 1))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .glassCard(radius: 24)
        .shadow(color: Color.primaryTeal.opacity(0.16), radius: 24, y: 10)
        .offset(y: headerVisible ? 0 : -14)
        .opacity(headerVisible ? 1 : 0)
        .padding(.top, MyChildrenListLayout.heroTopOverlap)
    }

    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
            TextField("Search children…", text: $searchText)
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
                        .font(.system(size: 17))
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .glassCard(radius: 18)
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
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.alertRed.opacity(0.20))
                        .frame(width: 34, height: 34)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.alertRed)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("Unsubmitted Incident")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.alertRed)
                    Text("A draft incident report is pending review")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.alertRed.opacity(0.75))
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
    }

    // MARK: - Content Section
    @ViewBuilder
    private var contentSection: some View {
        switch contentState {
        case .loading:
            GlassLoadingView()
        case .loadError:
            GlassEmptyState(
                icon: "exclamationmark.triangle.fill",
                iconColor: Color.alertRed,
                title: "Could not load children",
                message: "Pull to refresh or reopen the app to try again."
            )
        case .noAssignedChildren:
            GlassEmptyState(
                icon: "person.2.slash",
                iconColor: Color.primaryTeal,
                title: "No assigned children",
                message: "When children are assigned to you they will appear here."
            )
        case .noSearchResults:
            GlassEmptyState(
                icon: "magnifyingglass",
                iconColor: Color.nurserySky,
                title: "No children match",
                message: "Try clearing your search or changing the filter."
            )
        case .content:
            ForEach(filteredChildren, id: \.id) { child in
                NavigationLink {
                    ChildDiaryView(child: child)
                } label: {
                    ChildSummaryCard(
                        child: child,
                        todayCount: childListViewModel.todayEntryCount(for: child.id),
                        isCheckedIn: childListViewModel.isCheckedIn(for: child.id),
                        latestEntry: childListViewModel.latestEntry(for: child.id)
                    )
                }
                .buttonStyle(.plain)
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
            Text("Viewing assigned children only · UK GDPR Data Minimisation")
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.textTertiary.opacity(0.7))
                .multilineTextAlignment(.center)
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
                    .frame(width: 72, height: 72)
                    .scaleEffect(fabPulse ? 1.18 : 1.0)
                    .opacity(fabPulse ? 0 : 0.55)
                    .animation(
                        .easeInOut(duration: 1.8).repeatForever(autoreverses: false),
                        value: fabPulse
                    )

                // Main button
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.nurseryBlossom, Color.primaryTeal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.45), lineWidth: 1.5)
                    )
                    .shadow(color: Color.nurseryBlossom.opacity(0.55), radius: 18, y: 8)
                    .shadow(color: Color.primaryTeal.opacity(0.30), radius: 6, y: 2)

                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .accessibilityIdentifier("QuickLogButton")
        .accessibilityLabel("Quick log entry")
        .disabled(childListViewModel.children.isEmpty)
        .scaleEffect(childListViewModel.children.isEmpty ? 0.85 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: childListViewModel.children.isEmpty)
        .onAppear { fabPulse = true }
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
        case .all:       return "All (\(assignedCount))"
        case .checkedIn: return "Checked In (\(checkedInCount))"
        case .allergy:   return "Allergy (\(allergyCount))"
        case .noEntries:
            return "No Entries (\(noEntriesCount))"
        }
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
                .foregroundStyle(isSelected ? accentColor : Color.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: 40)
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

    @State private var shimmerPhase: CGFloat = -1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 14) {

                // Avatar with glow ring
                avatarStack

                // Name + meta
                VStack(alignment: .leading, spacing: 5) {
                    Text(child.displayName)
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Text(ageSummary)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                    }
                    Label(child.roomName, systemImage: "door.right.hand.open")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.primaryTeal)
                    Text(todayCount == 1 ? "1 entry today" : "\(todayCount) entries today")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.textTertiary)
                }

                Spacer(minLength: 0)

                // Status pill (right-aligned)
                VStack(alignment: .trailing, spacing: 6) {
                    statusPill
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)

            if isCheckedIn {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.clear, Color.white.opacity(0.35), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
                    .padding(.horizontal, LayoutConstants.horizontalPadding)

                activityMiniCard
                    .padding(16)
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(cardBorderGradient, lineWidth: 1.2)
        }
        .overlay {
            shimmerOverlay
        }
        .shadow(color: shadowTint, radius: 18, y: 8)
        .shadow(color: Color.primaryTeal.opacity(0.10), radius: 6, y: 2)
        .overlay(alignment: .leading) {
            accentStripe
        }
        .onAppear {
            withAnimation(.linear(duration: 2.6).repeatForever(autoreverses: false)) {
                shimmerPhase = 1.2
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilitySummary))
    }

    private var accessibilitySummary: String {
        let allergy = child.allergies.isEmpty ? "" : ", has allergy recorded"
        return "\(child.displayName), \(ageSummary), \(isCheckedIn ? "checked in" : "absent"), \(todayCount) diary entries today\(allergy)"
    }

    // MARK: Avatar Stack
    private var avatarStack: some View {
        ZStack {
            // Soft glow halo
            Circle()
                .fill(avatarGlowColor.opacity(0.25))
                .frame(width: 68, height: 68)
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
                .frame(width: 64, height: 64)

            ChildAvatarView(
                name: child.preferredName.isEmpty ? child.fullName : child.preferredName,
                colorHex: child.profileColorHex,
                size: 56
            )
        }
    }

    // MARK: Status Pill
    @ViewBuilder
    private var statusPill: some View {
        if !isCheckedIn {
            pillView(
                icon: "moon.fill",
                label: "Absent",
                fg: Color.textTertiary,
                bg: Color.white.opacity(0.25),
                border: Color.white.opacity(0.45)
            )
        } else if child.allergies.isEmpty {
            pillView(
                icon: "checkmark.circle.fill",
                label: "Checked In",
                fg: Color.successGreen,
                bg: Color.successGreen.opacity(0.15),
                border: Color.successGreen.opacity(0.45)
            )
        } else {
            pillView(
                icon: "exclamationmark.triangle.fill",
                label: "Allergy",
                fg: Color.alertRed,
                bg: Color.alertRed.opacity(0.14),
                border: Color.alertRed.opacity(0.50)
            )
        }
    }

    private func pillView(icon: String, label: String, fg: Color, bg: Color, border: Color) -> some View {
        Label(label, systemImage: icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(fg)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(bg, in: Capsule())
            .overlay(Capsule().stroke(border, lineWidth: 1))
    }

    // MARK: Activity Mini-card
    @ViewBuilder
    private var activityMiniCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.primaryTeal)
                Text("LATEST ACTIVITY")
                    .font(.caption2.weight(.heavy))
                    .foregroundStyle(Color.textTertiary)
                    .kerning(0.8)
                Spacer()
                if let entry = latestEntry {
                    HStack(spacing: 5) {
                        Text(entry.timestamp.ncFormattedShortTime())
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color.textPrimary)
                            .monospacedDigit()
                        TimestampComplianceInfoButton(
                            message: "Recorded automatically per EYFS 2024 requirements"
                        )
                    }
                }
            }

            if let entry = latestEntry {
                HStack(spacing: 12) {
                    // Entry type icon pill
                    ZStack {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(entryTypeColor(entry).opacity(0.18))
                            .frame(width: 40, height: 40)
                        Image(systemName: entryTypeIcon(entry))
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(entryTypeColor(entry))
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(entry.entryType?.displayTitle ?? "Update")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.textTertiary)
                            .textCase(.uppercase)
                            .kerning(0.5)
                        Text(entry.details.isEmpty ? "No notes added" : entry.details)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                            .lineLimit(2)
                    }
                }
            } else {
                HStack(spacing: 20) {
                    miniStat(icon: "door.right.hand.open", label: "Room", value: child.roomName, color: Color.primaryTeal)
                    miniStat(icon: "note.text", label: "Today", value: "\(todayCount) entries", color: Color.nurserySky)
                }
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

    private var activity_bgFill: some ShapeStyle {
        AnyShapeStyle(Color.white.opacity(0.25))
    }

    private func miniStat(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(label.uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.textTertiary)
                    .kerning(0.4)
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.textPrimary)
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

    // MARK: Shimmer Overlay
    private var shimmerOverlay: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.clear, Color.white.opacity(0.22), Color.clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .scaleEffect(x: 1.8)
            .offset(x: shimmerPhase * 240)
            .blendMode(.screen)
            .mask(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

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

// MARK: - Glass Loading View

private struct GlassLoadingView: View {
    @State private var pulse = false
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryTeal.opacity(0.15))
                    .frame(width: 72, height: 72)
                    .scaleEffect(pulse ? 1.18 : 1.0)
                    .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
                ProgressView()
                    .tint(Color.primaryTeal)
                    .scaleEffect(1.3)
            }
            Text("Loading children…")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .glassCard(radius: 22)
        .onAppear { pulse = true }
    }
}

// MARK: - Glass Empty State

private struct GlassEmptyState: View {
    let icon: String
    let iconColor: Color
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.14))
                    .frame(width: 72, height: 72)
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(iconColor)
            }
            VStack(spacing: 6) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .glassCard(radius: 22)
    }
}

// MARK: - View Modifier: Glass Card

private extension View {
    func glassCard(radius: CGFloat = 24) -> some View {
        self
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.26), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(0.75), lineWidth: 1)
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
                            Text(child.fullName)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            .scrollContentBackground(.hidden)
            .background(Color.softBackground.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search child…")
            .navigationTitle("Quick Log")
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

#Preview {
    NavigationStack {
        MyChildrenListView()
    }
    .environmentObject(ChildListViewModel())
    .environmentObject(IncidentViewModel())
    .modelContainer(
        for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self],
        inMemory: true
    )
}
