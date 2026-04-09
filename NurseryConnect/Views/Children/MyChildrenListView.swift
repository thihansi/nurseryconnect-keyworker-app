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
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("My Children")
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            Color.clear
                .frame(height: 104)
                .allowsHitTesting(false)
        }
        .navigationDestination(for: ChildRoute.self) { route in
            if let child = childListViewModel.children.first(where: { $0.id == route.childId }) {
                ChildDiaryView(child: child)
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
        .animation(.easeInOut(duration: 0.22), value: filteredChildren.count)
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
                Text("Today, \(Date().formatted(.dateTime.weekday(.wide)))")
                    .font(.body)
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
                HStack(spacing: 8) {
                    ForEach(AttendanceStatusFilter.allCases, id: \.self) { filter in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                                selectedFilter = filter
                            }
                        } label: {
                            Text("\(filter.title) \(badgeCount(for: filter))")
                        }
                        .buttonStyle(.plain)
                        .chipStyle(isSelected: selectedFilter == filter)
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
                    .tint(Color.primaryTeal)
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
        let activities = summary?.activities ?? ActivityType.stripOrder.map {
            DailyActivity(type: $0, count: 0, isCompleted: false, lastLoggedAt: nil)
        }
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                ChildAvatarView(name: child.preferredName.isEmpty ? child.fullName : child.preferredName, colorHex: child.profileColorHex, size: 50)
                VStack(alignment: .leading, spacing: 6) {
                    Text(child.fullName).font(.headline)
                    if child.preferredName != child.fullName {
                        Text(child.preferredName).font(.caption).foregroundStyle(Color.textSecondary)
                    }
                    Text("\(summary?.entryCount ?? 0) of 8 logs done")
                        .font(.caption)
                    ProgressView(value: min(Double(summary?.entryCount ?? 0) / 8.0, 1.0))
                        .tint(Color.primaryTeal)
                    HStack(spacing: 6) {
                        ForEach(ActivityType.stripOrder, id: \.self) { type in
                            let item = activities.first(where: { $0.type == type }) ?? DailyActivity(type: type, count: 0, isCompleted: false, lastLoggedAt: nil)
                            tinyActivityIcon(activity: item)
                        }
                    }
                    if !child.allergies.isEmpty {
                        Text("⚠️ \(child.allergies.prefix(2).joined(separator: ", "))\(child.allergies.count > 2 ? " +\(child.allergies.count - 2) more" : "")")
                            .font(.caption)
                            .foregroundStyle(Color.alertRed)
                            .accessibilityLabel("Allergy alert: \(child.allergies.joined(separator: ", "))")
                            .accessibilityAddTraits(.isStaticText)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    Label(status.displayLabel, systemImage: status.icon)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(status.color.opacity(0.2), in: Capsule())
                        .accessibilityValue(status.displayLabel)
                    if let record = attendanceViewModel.todayRecord(for: child) {
                        if let checkOut = record.checkOutTime {
                            Text("Out: \(checkOut.ncFormattedShortTime())").font(.caption).foregroundStyle(Color.textSecondary)
                        } else if let checkIn = record.checkInTime {
                            Text("In: \(checkIn.ncFormattedShortTime())").font(.caption).foregroundStyle(Color.textSecondary)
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
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.primaryTeal, in: Capsule())
                .frame(minWidth: 44, minHeight: 44)
        case .present:
            Button("Check Out") { selectedCheckOutChild = child }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.alertRed)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(Capsule().stroke(Color.alertRed, lineWidth: 1.25))
                .frame(minWidth: 44, minHeight: 44)
        case .checkedOut:
            Button("View Diary") { navigationPath.append(ChildRoute(childId: child.id)) }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(Capsule().stroke(Color.textSecondary.opacity(0.45), lineWidth: 1))
                .frame(minWidth: 44, minHeight: 44)
        case .absent:
            Button("View") { navigationPath.append(ChildRoute(childId: child.id)) }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(Capsule().stroke(Color.textSecondary.opacity(0.45), lineWidth: 1))
                .frame(minWidth: 44, minHeight: 44)
        }
    }

    private func tinyActivityIcon(activity: DailyActivity) -> some View {
        let visual = activity.type.cardVisual
        return ZStack(alignment: .topTrailing) {
            Circle()
                .fill(activity.isCompleted ? visual.color.opacity(0.2) : Color.cardBackground)
                .frame(width: 26, height: 26)
            Image(systemName: visual.icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(activity.isCompleted ? visual.color : Color.textSecondary.opacity(0.55))
            if activity.count > 1 {
                Text("\(activity.count)")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(2.5)
                    .background(Color.primaryTeal, in: Circle())
                    .offset(x: 5, y: -5)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityLabel("\(visual.label), \(activity.count) logged")
    }

    private var complianceSection: some View {
        Section {
            Text(Strings.ChildList.complianceFooter)
                .font(.caption)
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

private extension View {
    func chipStyle(isSelected: Bool) -> some View {
        self
            .font(.caption.weight(.semibold))
            .foregroundStyle(isSelected ? Color.white : Color.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.primaryTeal : Color.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.primaryTeal : Color.textSecondary.opacity(0.2), lineWidth: 1)
            )
            .frame(minHeight: LayoutConstants.minimumTapTarget)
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
