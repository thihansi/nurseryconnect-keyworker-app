import SwiftData
import SwiftUI

private struct ChildRoute: Hashable {
    let childId: UUID
}

struct MyChildrenListView: View {
    @Binding var navigationPath: NavigationPath
    @Binding var selectedRootTab: Int
    @EnvironmentObject private var childListViewModel: ChildListViewModel
    @EnvironmentObject private var incidentViewModel: IncidentViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(AttendanceViewModel.self) private var attendanceViewModel

    @State private var searchText = ""
    @State private var selectedFilter: AttendanceStatusFilter = .all
    @State private var selectedQuickLogChild: Child?
    @State private var selectedCheckInChild: Child?
    @State private var selectedCheckOutChild: Child?

    private var filteredChildren: [Child] {
        childListViewModel.children.filter { child in
            let matchesText = searchText.isEmpty
                || child.fullName.localizedCaseInsensitiveContains(searchText)
                || child.preferredName.localizedCaseInsensitiveContains(searchText)
            let status = attendanceViewModel.attendanceStatus(for: child)
            let matchesFilter = selectedFilter.matches(status: status, child: child)
            return matchesText && matchesFilter
        }
    }

    var body: some View {
        List {
            headerSection
            filterSection
            staleIncidentSection
            contentSection
            complianceSection
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .searchable(text: $searchText)
        .navigationTitle("My Children")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: ChildRoute.self) { route in
            if let child = childListViewModel.children.first(where: { $0.id == route.childId }) {
                ChildDailyHubView(child: child)
                    .environment(attendanceViewModel)
            }
        }
        .sheet(item: $selectedQuickLogChild) { child in
            AddDiaryEntryView(modelContext: modelContext, child: child, initialType: .activity)
        }
        .sheet(item: $selectedCheckInChild) { child in
            AttendanceCheckInSheet(child: child) { _ in
                childListViewModel.recomputeAggregatesFromStore()
            }
            .environment(attendanceViewModel)
        }
        .sheet(item: $selectedCheckOutChild) { child in
            AttendanceCheckOutSheet(child: child) { _ in
                childListViewModel.recomputeAggregatesFromStore()
            }
                .environment(attendanceViewModel)
        }
        .refreshable {
            childListViewModel.refresh(fromPullToRefresh: true)
            attendanceViewModel.fetchTodayRecords()
            incidentViewModel.refresh()
        }
        .onAppear {
            attendanceViewModel.fetchTodayRecords()
            incidentViewModel.updateStaleDraftBanner()
        }
    }

    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Today, \(DateFormatter.ncDayOfWeek.string(from: Date()))")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                HStack {
                    statChip(title: "Checked In", value: attendanceCount(for: .checkedIn), tint: .successGreen)
                    statChip(title: "Awaiting", value: attendanceCount(for: .notCheckedIn), tint: .warningAmber)
                    statChip(title: "Checked Out", value: attendanceCount(for: .checkedOut), tint: .alertRed)
                }
            }
            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
        }
    }

    private var filterSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(AttendanceStatusFilter.allCases, id: \.self) { filter in
                        Button {
                            selectedFilter = filter
                        } label: {
                            Text("\(filter.title) \(badgeCount(for: filter))")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(selectedFilter == filter ? Color.primaryTeal.opacity(0.2) : Color.clear, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
        }
    }

    @ViewBuilder
    private var staleIncidentSection: some View {
        if incidentViewModel.showDraftStaleBanner {
            Section {
                Button {
                    selectedRootTab = 1
                } label: {
                    Text("⚠️ Some incidents are stale and need action.")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.alertRed)
                }
            }
        }
    }

    private var contentSection: some View {
        Section {
            if childListViewModel.isLoading {
                ProgressView("Loading children...")
                    .tint(.primaryTeal)
            } else if filteredChildren.isEmpty {
                EmptyStateView(icon: "person.2.fill", title: "No children to show", message: "Try changing your filters.")
            } else {
                ForEach(filteredChildren, id: \.id) { child in
                    childRow(child)
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            if attendanceViewModel.attendanceStatus(for: child) == .checkedIn {
                                Button {
                                    selectedQuickLogChild = child
                                } label: {
                                    Label("Quick Log", systemImage: "plus.circle.fill")
                                }
                                .tint(.purple)
                            }
                        }
                }
            }
        }
    }

    private func childRow(_ child: Child) -> some View {
        let status = attendanceViewModel.attendanceStatus(for: child)
        let profile = ChildCardProfile(
            child: child,
            summary: childListViewModel.dailySummaries[child.id],
            hasActiveIncident: incidentViewModel.hasUnresolvedIncident(for: child.id)
        )
        return VStack(alignment: .leading, spacing: 8) {
            Button {
                switch status {
                case .notCheckedIn:
                    selectedCheckInChild = child
                case .checkedIn, .checkedOut:
                    navigationPath.append(ChildRoute(childId: child.id))
                }
            } label: {
                ChildCardView(profile: profile)
            }
            .buttonStyle(ChildCardPressStyle())
            HStack {
                attendanceTimestamp(for: child)
                Spacer(minLength: 12)
                actionButton(for: child, status: status)
            }
            .padding(.horizontal, 8)
        }
    }

    @ViewBuilder
    private func attendanceTimestamp(for child: Child) -> some View {
        if let record = attendanceViewModel.todayRecord(for: child) {
            if let checkOut = record.checkOutTime {
                timestampChip(label: "Out", time: checkOut)
            } else if let checkIn = record.checkInTime {
                timestampChip(label: "In", time: checkIn)
            }
        }
    }

    private func timestampChip(label: String, time: Date) -> some View {
        HStack(spacing: 6) {
            Image(systemName: label == "Out" ? "arrow.up.right.circle.fill" : "arrow.down.left.circle.fill")
                .font(.caption.weight(.semibold))
            Text("\(label): \(DateFormatter.ncTime.string(from: time))")
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(Color.textSecondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }

    @ViewBuilder
    private func actionButton(for child: Child, status: AttendanceStatus) -> some View {
        switch status {
        case .notCheckedIn:
            compactActionButton(
                title: "Check In",
                systemImage: "checkmark.circle.fill",
                tint: .successGreen
            ) { selectedCheckInChild = child }
        case .checkedIn:
            compactActionButton(
                title: "Check Out",
                systemImage: "arrow.right.circle.fill",
                tint: .alertRed
            ) { selectedCheckOutChild = child }
        case .checkedOut:
            compactActionButton(
                title: "View Diary",
                systemImage: "book.closed.fill",
                tint: .primaryTeal
            ) { navigationPath.append(ChildRoute(childId: child.id)) }
        }
    }

    private func compactActionButton(
        title: String,
        systemImage: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .foregroundStyle(tint)
                .background(tint.opacity(0.12), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var complianceSection: some View {
        Section {
            Text(Strings.ChildList.complianceFooter)
                .font(.caption2)
                .foregroundStyle(Color.textSecondary)
        }
    }

    private func statChip(title: String, value: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(Color.textSecondary)
            Text("\(value)").font(.headline.weight(.bold)).foregroundStyle(tint)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private func attendanceCount(for status: AttendanceStatus) -> Int {
        childListViewModel.children.filter { attendanceViewModel.attendanceStatus(for: $0) == status }.count
    }

    private func badgeCount(for filter: AttendanceStatusFilter) -> Int {
        switch filter {
        case .all: return childListViewModel.children.count
        case .checkedIn: return attendanceCount(for: .checkedIn)
        case .allergyAlert: return childListViewModel.children.filter { !$0.allergies.isEmpty }.count
        }
    }
}

private enum AttendanceStatusFilter: CaseIterable {
    case all, checkedIn, allergyAlert

    var title: String {
        switch self {
        case .all: return "All"
        case .checkedIn: return "Checked In"
        case .allergyAlert: return "Allergy Alert"
        }
    }

    func matches(status: AttendanceStatus, child: Child) -> Bool {
        switch self {
        case .all: return true
        case .checkedIn: return status == .checkedIn
        case .allergyAlert: return !child.allergies.isEmpty
        }
    }
}
