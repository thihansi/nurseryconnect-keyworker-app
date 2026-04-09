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
            let matchesFilter = selectedFilter.matches(status: status)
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
            AttendanceCheckInSheet(child: child) {
                childListViewModel.recomputeAggregatesFromStore()
            }
            .environment(attendanceViewModel)
        }
        .sheet(item: $selectedCheckOutChild) { child in
            AttendanceCheckOutSheet(child: child)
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

    // MARK: - Background
    //
    // semantic.background.canvas.light = #EEF0FF (page-level canvas behind cards)
    // Animated orbs use the four brand gradient stops:
    //   orb-1  blossom  #FF8AC6   (brand.gradient.start)
    //   orb-2  lavender #A898FF   (brand.gradient.mid / brand.primary.default)
    //   orb-3  sky      #6DD0FF   (brand.gradient.end)
    //   orb-4  mint     #5EFFC0   (modules.activities.accent.light)

    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Today, \(DateFormatter.ncDayOfWeek.string(from: Date()))")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                HStack {
                    statChip(title: "Present", value: attendanceCount(for: .present), tint: .successGreen)
                    statChip(title: "Awaiting", value: attendanceCount(for: .awaitingArrival), tint: .warningAmber)
                    statChip(title: "Absent", value: attendanceCount(for: .absent), tint: .alertRed)
                }
            }
            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
        }
    }

    // MARK: - Hero Header Card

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

    // MARK: Brand icon
    //
    // Avatar circle uses full brand gradient: blossom → lavender
    // semantic.shadow.floating_action.light applied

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

    // MARK: - Search Bar

    // MARK: - Search Bar
    //
    // glass.tint.light.card — rgba(255,255,255,0.62) fill
    // glass.border.light.standard — rgba(255,255,255,0.85)
    // text: neutral.700 input; neutral.400 placeholder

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
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            if attendanceViewModel.attendanceStatus(for: child) == .present {
                                Button {
                                    selectedQuickLogChild = child
                                } label: {
                                    Label("Quick Log", systemImage: "plus.circle.fill")
                                }
                                .tint(.purple)
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if attendanceViewModel.attendanceStatus(for: child) == .awaitingArrival {
                                Button {
                                    attendanceViewModel.markAbsent(child: child, reason: "Notified absent")
                                } label: {
                                    Label("Mark Absent", systemImage: "xmark.circle")
                                }
                                .tint(.red)
                            }
                        }
                }
            }
        }
    }

    private func childRow(_ child: Child) -> some View {
        let status = attendanceViewModel.attendanceStatus(for: child)
        let summary = childListViewModel.dailySummaries[child.id]
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 50)
                VStack(alignment: .leading, spacing: 4) {
                    Text(child.fullName).font(.headline)
                    if child.preferredName != child.fullName {
                        Text(child.preferredName).font(.caption).foregroundStyle(Color.textSecondary)
                    }
                    Text("\(summary?.entryCount ?? 0) of 8 logs done")
                        .font(.caption)
                    ProgressView(value: min(Double(summary?.entryCount ?? 0) / 8.0, 1.0))
                        .tint(.primaryTeal)
                    if !child.allergies.isEmpty {
                        Text("⚠️ \(child.allergies.prefix(2).joined(separator: ", "))\(child.allergies.count > 2 ? " +\(child.allergies.count - 2) more" : "")")
                            .font(.caption2)
                            .foregroundStyle(Color.alertRed)
                            .accessibilityLabel("Allergy alert: \(child.allergies.joined(separator: ", "))")
                            .accessibilityAddTraits(.isStaticText)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    Label(status.displayLabel, systemImage: status.icon)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(status.color.opacity(0.2), in: Capsule())
                        .accessibilityValue(status.displayLabel)
                    if let record = attendanceViewModel.todayRecord(for: child) {
                        if let checkOut = record.checkOutTime {
                            Text("Out: \(DateFormatter.ncTime.string(from: checkOut))").font(.caption2)
                        } else if let checkIn = record.checkInTime {
                            Text("In: \(DateFormatter.ncTime.string(from: checkIn))").font(.caption2)
                        }
                    }
                    actionButton(for: child, status: status)
                }
            }
        }
        .padding(12)
        .ncCardStyle()
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
        .onTapGesture {
            switch status {
            case .awaitingArrival:
                selectedCheckInChild = child
            case .present:
                navigationPath.append(ChildRoute(childId: child.id))
            case .checkedOut:
                navigationPath.append(ChildRoute(childId: child.id))
            case .absent:
                break
            }
        }
    }

    @ViewBuilder
    private func actionButton(for child: Child, status: AttendanceStatus) -> some View {
        switch status {
        case .awaitingArrival:
            Button("Check In") { selectedCheckInChild = child }
                .buttonStyle(NCPrimaryButtonStyle())
                .frame(width: 100)
        case .present:
            Button("Check Out") { selectedCheckOutChild = child }
                .buttonStyle(NCDestructiveButtonStyle())
                .frame(width: 100)
        case .checkedOut:
            Button("View Diary") { navigationPath.append(ChildRoute(childId: child.id)) }
                .buttonStyle(NCSecondaryButtonStyle())
                .frame(width: 100)
        case .absent:
            Button("View") { navigationPath.append(ChildRoute(childId: child.id)) }
                .buttonStyle(NCSecondaryButtonStyle())
                .frame(width: 100)
        }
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
        case .present: return attendanceCount(for: .present)
        case .awaiting: return attendanceCount(for: .awaitingArrival)
        case .checkedOut: return attendanceCount(for: .checkedOut)
        case .absent: return attendanceCount(for: .absent)
        }
    }
}
private enum AttendanceStatusFilter: CaseIterable {
    case all, present, awaiting, checkedOut, absent

    var title: String {
        switch self {
        case .all: return "All"
        case .present: return "Present"
        case .awaiting: return "Awaiting"
        case .checkedOut: return "Checked Out"
        case .absent: return "Absent"
        }
    }

    func matches(status: AttendanceStatus) -> Bool {
        switch self {
        case .all: return true
        case .present: return status == .present
        case .awaiting: return status == .awaitingArrival
        case .checkedOut: return status == .checkedOut
        case .absent: return status == .absent
        }
    }
}
