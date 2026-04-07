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
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var selectedFilter: ChildrenFilter = .all
    @State private var isPresentingQuickLogPicker = false
    @State private var selectedQuickLogChild: Child?
    
    private var assignedCount: Int {
        filteredChildren.count
    }
    
    private var checkedInCount: Int {
        filteredChildren.filter { childListViewModel.isCheckedIn(for: $0.id) }.count
    }
    
    private var allergyCount: Int {
        filteredChildren.filter { !$0.allergies.isEmpty }.count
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
                    titleBlock
                    header
                    searchAndFilterSection
                    quickInsightRow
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
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            childListViewModel.refresh()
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

    private var titleBlock: some View {
        HStack(spacing: 8) {
            Text("My Children")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Color.primaryTeal)
            Spacer(minLength: 0)
            Button("Quick Log") {
                isPresentingQuickLogPicker = true
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: LayoutConstants.minimumTapTarget)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.55), lineWidth: 1)
            )
            .disabled(childListViewModel.children.isEmpty)
            .accessibilityIdentifier("QuickLogButton")
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.primaryTeal.opacity(0.85),
                                Color.warningAmber.opacity(0.75)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                Image(systemName: "person.2.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.white.opacity(0.95))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(Date().ncFormattedMediumDate())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textSecondary)
                Text("Keyworker: \(AppConstants.currentKeyworkerName)")
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
                if let lastRefreshedAt = childListViewModel.lastRefreshedAt {
                    Text("Last updated \(lastRefreshedAt.ncFormattedShortTime())")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.textSecondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.72), Color.white.opacity(0.24)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.primaryTeal.opacity(0.12), radius: 16, y: 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var quickInsightRow: some View {
        HStack(spacing: 10) {
            InsightChip(
                title: "Assigned",
                value: "\(assignedCount)",
                icon: "person.2.fill",
                tint: Color.primaryTeal
            )
            InsightChip(
                title: "Checked In",
                value: "\(checkedInCount)",
                icon: "checkmark.circle.fill",
                tint: Color.successGreen
            )
            InsightChip(
                title: "Allergies",
                value: "\(allergyCount)",
                icon: "allergens.fill",
                tint: Color.alertRed
            )
        }
    }

    private var searchAndFilterSection: some View {
        VStack(spacing: 10) {
            TextField("Search children", text: $searchText)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.62), lineWidth: 1)
                )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChildrenFilter.allCases, id: \.self) { filter in
                        Button {
                            selectedFilter = filter
                        } label: {
                            Text(filter.title)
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

    private var complianceNote: some View {
        DisclosureGroup("Data access notice") {
            Text(
                "You are viewing only the children assigned to you in compliance with UK GDPR data minimisation principles."
            )
            .font(.caption)
            .foregroundStyle(Color.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(Color.textSecondary)
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.55), lineWidth: 1)
        )
    }
}

// MARK: - ChildSummaryCard

private struct ChildSummaryCard: View {
    let child: Child
    let todayCount: Int
    let isCheckedIn: Bool
    let latestEntry: DiaryEntry?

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
                    Text(todayCount == 1 ? "1 entry today" : "\(todayCount) entries today")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer(minLength: 0)
                statusPill
            }
            detailCard
        }
        .padding(16)
        .background(glassBackground, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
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
        .shadow(color: shadowTint, radius: 16, y: 8)
        .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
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
                        Text(latestEntry.timestamp.ncFormattedShortTime())
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.textPrimary)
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
                } else if child.allergies.isEmpty {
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
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "paintpalette.fill")
                            .font(.title3)
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Room Activity")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.textSecondary)
                            Text("Observing and participating")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.textPrimary)
                        }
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

private struct InsightChip: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.68), Color.white.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: tint.opacity(0.18), radius: 10, y: 5)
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
