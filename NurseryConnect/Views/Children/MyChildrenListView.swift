//
//  MyChildrenListView.swift
//  NurseryConnect
//
//  Purpose: Assigned children grid with quick log entry point.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-02
//

import SwiftData
import SwiftUI

// MARK: - MyChildrenListView

/// Root list of children visible to the keyworker.
struct MyChildrenListView: View {
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var selectedFilter: ChildrenFilter = .all
    @State private var isPresentingQuickLogPicker = false
    @State private var selectedQuickLogChild: Child?
    
    private var assignedCount: Int {
        childListViewModel.children.count
    }
    
    private var checkedInCount: Int {
        childListViewModel.children.filter { childListViewModel.isCheckedIn(for: $0.id) }.count
    }
    
    private var allergyCount: Int {
        childListViewModel.children.filter { !$0.allergies.isEmpty }.count
    }

    private var filteredChildren: [Child] {
        childListViewModel.children.filter { child in
            child.matchesSearch(searchText) && matchesSelectedFilter(for: child)
        }
    }

    private var contentState: ChildrenContentState {
        if childListViewModel.isLoading {
            return .loading
        }
        if childListViewModel.didFailToLoad {
            return .loadError
        }
        if childListViewModel.children.isEmpty {
            return .noAssignedChildren
        }
        if filteredChildren.isEmpty {
            return .noSearchResults
        }
        return .content
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.softBackground,
                    Color.primaryTeal.opacity(0.16),
                    Color.warningAmber.opacity(0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.primaryTeal.opacity(0.20))
                .frame(width: 300, height: 300)
                .blur(radius: 68)
                .offset(x: 160, y: -300)
                .allowsHitTesting(false)

            Circle()
                .fill(Color.warningAmber.opacity(0.18))
                .frame(width: 240, height: 240)
                .blur(radius: 62)
                .offset(x: -130, y: -190)
                .allowsHitTesting(false)
            
            Circle()
                .fill(Color.alertRed.opacity(0.16))
                .frame(width: 260, height: 260)
                .blur(radius: 74)
                .offset(x: 0, y: 420)
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 18) {
                    secondaryHeader
                    searchAndFilterSection
                    staleIncidentBanner
                    contentSection
                    complianceNote
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.vertical, 12)
            }
            .accessibilityIdentifier("MyChildrenList")
            .refreshable {
                childListViewModel.refresh()
            }
            fabButton
        }
        .navigationTitle("My Children")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            childListViewModel.refresh()
            incidentViewModel.updateStaleDraftBanner()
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

    private func matchesSelectedFilter(for child: Child) -> Bool {
        switch selectedFilter {
        case .all:
            return true
        case .checkedIn:
            return childListViewModel.isCheckedIn(for: child.id)
        case .allergy:
            return !child.allergies.isEmpty
        case .noEntries:
            return childListViewModel.todayEntryCount(for: child.id) == 0
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        switch contentState {
        case .loading:
            ProgressView("Loading children...")
                .frame(maxWidth: .infinity, alignment: .leading)
        case .loadError:
            EmptyStateView(
                icon: "exclamationmark.triangle",
                title: "Could not load children",
                message: "Pull to refresh or reopen the app to try again."
            )
        case .noAssignedChildren:
            EmptyStateView(
                icon: "person.2.slash",
                title: "No assigned children",
                message: "When children are assigned to you they will appear here."
            )
        case .noSearchResults:
            EmptyStateView(
                icon: "magnifyingglass",
                title: "No children match",
                message: "Try clearing search or changing filters."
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
            }
        }
    }

    private var secondaryHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(Date().ncFormattedFullDayDate()) • \(AppConstants.currentKeyworkerName)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
            if let lastRefreshedAt = childListViewModel.lastRefreshedAt {
                Text("Last updated \(lastRefreshedAt.ncFormattedShortTime())")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var searchAndFilterSection: some View {
        VStack(spacing: 10) {
            TextField("Search children", text: $searchText)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .padding(12)
                .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.74), lineWidth: 0.8)
                )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChildrenFilter.allCases, id: \.self) { filter in
                        Button {
                            selectedFilter = filter
                        } label: {
                            Text(filterChipTitle(for: filter))
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(minHeight: LayoutConstants.minimumTapTarget)
                                .background(
                                    selectedFilter == filter ? Color.primaryTeal.opacity(0.22) : Color.white.opacity(0.01),
                                    in: Capsule()
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(selectedFilter == filter ? Color.primaryTeal.opacity(0.65) : Color.white.opacity(0.5), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var staleIncidentBanner: some View {
        if incidentViewModel.showDraftStaleBanner {
            HStack(spacing: 8) {
                Text("⚠️")
                Text("Unsubmitted Incident Pending")
                    .font(.caption.weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.alertRed)
            .padding(12)
            .background(Color.alertRed.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.alertRed.opacity(0.45), lineWidth: 1)
            )
        }
    }

    private var complianceNote: some View {
        Text("Viewing assigned children only (UK GDPR Data Minimisation)")
        .font(.caption.weight(.semibold))
        .foregroundStyle(Color.textSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func filterChipTitle(for filter: ChildrenFilter) -> String {
        switch filter {
        case .all:
            return "All (\(assignedCount))"
        case .checkedIn:
            return "Checked In (\(checkedInCount))"
        case .allergy:
            return "Allergy (\(allergyCount))"
        case .noEntries:
            let noEntries = childListViewModel.children.filter { childListViewModel.todayEntryCount(for: $0.id) == 0 }.count
            return "No Entries (\(noEntries))"
        }
    }

    private var fabButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button {
                    isPresentingQuickLogPicker = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.primaryTeal)
                        .frame(width: 56, height: 56)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.75), lineWidth: 1)
                        )
                        .shadow(color: Color.primaryTeal.opacity(0.24), radius: 20, y: 10)
                }
                .accessibilityIdentifier("QuickLogButton")
                .disabled(childListViewModel.children.isEmpty)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 28)
        }
    }
}

// MARK: - ChildSummaryCard

private struct ChildSummaryCard: View {
    let child: Child
    let todayCount: Int
    let isCheckedIn: Bool
    let latestEntry: DiaryEntry?
    @State private var shimmerOffset: CGFloat = -1.2

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.58), Color.white.opacity(0.16)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 66, height: 66)
                    ChildAvatarView(
                        name: child.preferredName.isEmpty ? child.fullName : child.preferredName,
                        colorHex: child.profileColorHex,
                        size: 58
                    )
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(displayName)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.textPrimary)
                    Text(ageSummary)
                        .font(.headline.weight(.medium))
                        .foregroundStyle(Color.textSecondary)
                    Text(child.roomName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryTeal)
                    Text(todayCount == 1 ? "1 entry today" : "\(todayCount) entries today")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 6) {
                    statusPill
                    if !child.hasPhotographyConsent {
                        statusCapsule(
                            Label("No Photography", systemImage: "camera.fill")
                                .foregroundStyle(Color.alertRed),
                            stroke: Color.alertRed.opacity(0.7)
                        )
                        .background(Color.alertRed.opacity(0.24), in: Capsule())
                    }
                }
            }
            detailCard
        }
        .padding(16)
        .background(glassBackground, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .blur(radius: 0.25)
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.75), cardStroke],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.16), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.25),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .scaleEffect(x: 1.6, y: 1)
                .offset(x: shimmerOffset * 220)
                .blendMode(.screen)
                .mask(RoundedRectangle(cornerRadius: 24, style: .continuous))
        )
        .shadow(color: shadowTint, radius: 16, y: 8)
        .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
        .onAppear {
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) {
                shimmerOffset = 1.2
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            Text("\(displayName), \(ageSummary), \(isCheckedIn ? "checked in" : "absent"), \(todayCount) diary entries today\(child.allergies.isEmpty ? "" : ", allergy alert")")
        )
    }

    private var displayName: String {
        child.displayName
    }

    private var ageSummary: String {
        let components = Calendar.current.dateComponents([.year, .month], from: child.dateOfBirth, to: Date())
        let years = max(components.year ?? 0, 0)
        let months = max(components.month ?? 0, 0)
        return "\(years)y \(months)m"
    }

    private var glassBackground: some ShapeStyle {
        .ultraThinMaterial
    }

    private var cardStroke: Color {
        child.allergies.isEmpty ? Color.white.opacity(0.42) : Color.alertRed.opacity(0.2)
    }

    private var shadowTint: Color {
        child.allergies.isEmpty ? Color.primaryTeal.opacity(0.16) : Color.alertRed.opacity(0.15)
    }

    @ViewBuilder
    private var statusPill: some View {
        if !isCheckedIn {
            statusCapsule(
                Text("Absent").foregroundStyle(Color.textSecondary),
                stroke: Color.white.opacity(0.5)
            )
        } else if child.allergies.isEmpty {
            statusCapsule(
                Label("Checked In", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Color.primaryTeal),
                stroke: Color.primaryTeal.opacity(0.34)
            )
        } else {
            statusCapsule(
                Label("Allergy", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.alertRed),
                stroke: Color.alertRed.opacity(0.6)
            )
            .background(Color.alertRed.opacity(0.22), in: Capsule())
        }
    }

    @ViewBuilder
    private var detailCard: some View {
        if isCheckedIn {
            VStack(alignment: .leading, spacing: 8) {
                Text(child.allergies.isEmpty ? "NEXT SCHEDULED ITEMS" : "CURRENT ACTIVITY")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.textSecondary)
                if let latestEntry {
                    HStack {
                        Label("LATEST", systemImage: "clock.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        HStack(spacing: 4) {
                            Text(latestEntry.timestamp.ncFormattedShortTime())
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.textPrimary)
                            TimestampComplianceInfoButton(
                                message: "Recorded automatically per EYFS 2024 requirements"
                            )
                        }
                    }
                    HStack(spacing: 8) {
                        Image(systemName: "text.bubble.fill")
                            .font(.title3)
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(latestEntry.entryType?.displayTitle ?? "Update")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.textSecondary)
                            Text(latestEntry.details.isEmpty ? "No notes added" : latestEntry.details)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(2)
                        }
                    }
                } else {
                    HStack {
                        Label("ROOM", systemImage: "door.left.hand.open")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        Text(child.roomName)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                    HStack {
                        Label("TODAY", systemImage: "clock.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.textSecondary)
                        Spacer(minLength: 0)
                        Text("\(todayCount) entries")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.62), Color.white.opacity(0.24)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
        }
    }
    
    private func statusCapsule<Content: View>(_ content: Content, stroke: Color) -> some View {
        content
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(stroke, lineWidth: 1)
            )
            .accessibilityElement(children: .combine)
    }
}

private enum ChildrenContentState {
    case loading
    case loadError
    case noAssignedChildren
    case noSearchResults
    case content
}

private enum ChildrenFilter: CaseIterable {
    case all
    case checkedIn
    case allergy
    case noEntries

    var title: String {
        switch self {
        case .all:
            return "All"
        case .checkedIn:
            return "Checked In"
        case .allergy:
            return "Allergy"
        case .noEntries:
            return "No Entries"
        }
    }
}

private extension Child {
    var displayName: String {
        preferredName.isEmpty ? fullName : preferredName
    }

    func matchesSearch(_ text: String) -> Bool {
        text.isEmpty
            || preferredName.localizedCaseInsensitiveContains(text)
            || fullName.localizedCaseInsensitiveContains(text)
    }
}

private extension Date {
    func ncFormattedFullDayDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE, d MMM yyyy"
        return formatter.string(from: self)
    }
}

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
                    VStack(alignment: .leading, spacing: 2) {
                        Text(child.displayName)
                            .font(.headline)
                        Text(child.fullName)
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search child")
            .navigationTitle("Quick Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MyChildrenListView()
    }
    .environmentObject(ChildListViewModel())
    .environmentObject(IncidentViewModel())
    .modelContainer(for: [Child.self, DiaryEntry.self, IncidentReport.self, BodyMapMarker.self], inMemory: true)
}
