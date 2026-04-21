//
//  ChildListViewModel.swift
//  NurseryConnect
//
//  Purpose: Loads assigned children and counts today’s diary rows per child.
//  Created by Thihansi Gunawardena on 2026-03-22.
//

import Combine
import Foundation
import SwiftData

// MARK: - ChildListViewModel

/// Aggregated per-child diary state for the selected day.
struct ChildDailySummary {
    /// Number of diary rows captured for the day.
    let entryCount: Int
    /// Most recent row captured for the day.
    let latestEntry: DiaryEntry?
    /// Current attendance state based on latest arrival/departure event.
    let isCheckedIn: Bool
    /// Care-activity strip counts derived from diary rows for that day.
    let activities: [DailyActivity]
}

/// Supplies the My Children list with sorted rows and badge counts.
@MainActor
final class ChildListViewModel: ObservableObject {
    /// Latest children fetched from SwiftData.
    @Published private(set) var children: [Child] = []
    /// Whether a refresh call is currently in-flight.
    @Published private(set) var isLoading = false
    /// True while `refresh()` is executing (after the loading guard passes).
    @Published private(set) var isRefreshing = false
    /// Brief confirmation after a successful pull-to-refresh (fades after ~2s).
    @Published private(set) var showUpdatedJustNow = false
    /// Indicates the last refresh failed.
    @Published private(set) var didFailToLoad = false
    /// Last successful refresh timestamp.
    @Published private(set) var lastRefreshedAt: Date?
    /// Aggregated per-child diary state for quick card rendering.
    @Published private(set) var dailySummaries: [UUID: ChildDailySummary] = [:]
    /// Bound persistence context.
    private var modelContext: ModelContext?

    /// Creates an empty view model awaiting context binding.
    init() {}

    /// Injects the active `ModelContext` once the SwiftUI environment is ready.
    /// - Parameter context: Shared model context.
    func bind(modelContext context: ModelContext) {
        if modelContext == nil {
            modelContext = context
            refresh()
        }
    }

    /// Reloads children and sorts by preferred name.
    /// - Parameter fromPullToRefresh: When true, shows a short “updated” confirmation on success.
    func refresh(fromPullToRefresh: Bool = false) {
        guard let modelContext else {
            return
        }
        guard !isLoading else {
            return
        }
        isLoading = true
        isRefreshing = true
        didFailToLoad = false
        let descriptor = FetchDescriptor<Child>(
            sortBy: [SortDescriptor(\Child.preferredName, order: .forward)]
        )
        do {
            children = try modelContext.fetch(descriptor)
            dailySummaries = makeDailySummaries(modelContext: modelContext, for: Date(), calendar: .current)
            lastRefreshedAt = Date()
        } catch {
            children = []
            dailySummaries = [:]
            didFailToLoad = true
        }
        isLoading = false
        isRefreshing = false
        if fromPullToRefresh, !didFailToLoad {
            presentUpdatedJustNowConfirmation()
        }
    }

    /// Reloads roster rows and recomputes today’s per-child aggregates without clearing the UI to the loading state.
    /// Call after local SwiftData writes (diary save, attendance) so list cards stay accurate without pull-to-refresh.
    func recomputeAggregatesFromStore() {
        guard let modelContext else {
            return
        }
        guard !isLoading else {
            return
        }
        let descriptor = FetchDescriptor<Child>(
            sortBy: [SortDescriptor(\Child.preferredName, order: .forward)]
        )
        do {
            children = try modelContext.fetch(descriptor)
            dailySummaries = makeDailySummaries(modelContext: modelContext, for: Date(), calendar: .current)
            didFailToLoad = false
        } catch {
            didFailToLoad = true
        }
    }

    /// Shows the hero “updated” hint for two seconds.
    private func presentUpdatedJustNowConfirmation() {
        showUpdatedJustNow = true
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            showUpdatedJustNow = false
        }
    }

    /// Counts diary entries for a child on the given calendar day.
    /// - Parameters:
    ///   - childId: Child identifier.
    ///   - day: Day to evaluate.
    ///   - calendar: Calendar boundaries.
    /// - Returns: Number of matching entries.
    func todayEntryCount(for childId: UUID, on day: Date = Date(), calendar: Calendar = .current) -> Int {
        if calendar.isDateInToday(day) {
            return dailySummaries[childId]?.entryCount ?? 0
        }
        return summary(for: childId, on: day, calendar: calendar)?.entryCount ?? 0
    }

    /// Returns attendance status for a child on the current day.
    /// - Parameter childId: Child identifier.
    /// - Returns: True when the child is currently checked in.
    func isCheckedIn(for childId: UUID) -> Bool {
        dailySummaries[childId]?.isCheckedIn ?? false
    }

    /// Returns the latest entry for a child on the current day.
    /// - Parameter childId: Child identifier.
    /// - Returns: Latest diary row if one exists.
    func latestEntry(for childId: UUID) -> DiaryEntry? {
        dailySummaries[childId]?.latestEntry
    }

    /// Returns aggregated summary for a child on any day.
    /// - Parameters:
    ///   - childId: Child identifier.
    ///   - day: Reference day.
    ///   - calendar: Calendar boundary rules.
    /// - Returns: Aggregated summary if rows exist.
    func summary(for childId: UUID, on day: Date = Date(), calendar: Calendar = .current) -> ChildDailySummary? {
        guard let modelContext else {
            return nil
        }
        let summaries = makeDailySummaries(modelContext: modelContext, for: day, calendar: calendar)
        return summaries[childId]
    }

    /// Produces per-child summary values in one fetch.
    /// - Parameters:
    ///   - modelContext: Active SwiftData context.
    ///   - day: Day to aggregate.
    ///   - calendar: Calendar boundary rules.
    /// - Returns: Dictionary keyed by child identifier.
    private func makeDailySummaries(
        modelContext: ModelContext,
        for day: Date,
        calendar: Calendar
    ) -> [UUID: ChildDailySummary] {
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else {
            return [:]
        }
        let predicate = #Predicate<DiaryEntry> { entry in
            entry.timestamp >= start && entry.timestamp < end
        }
        let descriptor = FetchDescriptor<DiaryEntry>(
            predicate: predicate,
            sortBy: [SortDescriptor(\DiaryEntry.timestamp, order: .reverse)]
        )
        let attendancePredicate = #Predicate<AttendanceRecord> { record in
            record.date >= start && record.date < end
        }
        let attendanceDescriptor = FetchDescriptor<AttendanceRecord>(
            predicate: attendancePredicate,
            sortBy: [SortDescriptor(\AttendanceRecord.date, order: .reverse)]
        )
            do {
                let entries = try modelContext.fetch(descriptor)
                let attendanceRecords = try modelContext.fetch(attendanceDescriptor)
                var latestPerChild: [UUID: DiaryEntry] = [:]
                var countPerChild: [UUID: Int] = [:]
                var attendanceState: [UUID: Bool] = [:]
                var activityBuckets: [UUID: [ActivityType: ActivityAggregate]] = [:]

                for record in attendanceRecords {
                    // Present only when checked in and not yet checked out.
                    let isCheckedIn = (record.checkInTime != nil) && (record.checkOutTime == nil)
                    attendanceState[record.childId] = isCheckedIn
                }

                for entry in entries {
                    countPerChild[entry.childId, default: 0] += 1
                    if latestPerChild[entry.childId] == nil {
                        latestPerChild[entry.childId] = entry
                    }
                    if let mapped = Self.mapDiaryEntryToActivityType(entry) {
                        var dict = activityBuckets[entry.childId] ?? [:]
                        var agg = dict[mapped] ?? ActivityAggregate()
                        agg.count += 1
                        if agg.lastLoggedAt.map({ entry.timestamp > $0 }) ?? true {
                            agg.lastLoggedAt = entry.timestamp
                        }
                        dict[mapped] = agg
                        activityBuckets[entry.childId] = dict
                    }
                }

                var output: [UUID: ChildDailySummary] = [:]
                let childIds = Set(countPerChild.keys).union(attendanceState.keys)
                for childId in childIds {
                    let count = countPerChild[childId] ?? 0
                    output[childId] = ChildDailySummary(
                        entryCount: count,
                        latestEntry: latestPerChild[childId],
                        isCheckedIn: attendanceState[childId] ?? false,
                        activities: Self.buildDailyActivities(from: activityBuckets[childId])
                    )
                }
                return output
        } catch {
            return [:]
        }
    }

    /// Rolling buckets while scanning diary rows for one day.
    private struct ActivityAggregate {
        var count: Int = 0
        var lastLoggedAt: Date?
    }

    /// Maps persisted diary categories to roster strip slots.
    /// All `activity` entries (including physical/outdoor-tagged) roll up to the Activity tile.
    private static func mapDiaryEntryToActivityType(_ entry: DiaryEntry) -> ActivityType? {
        guard let type = entry.entryType else {
            return nil
        }
        switch type {
        case .meal:
            return .meal
        case .sleep:
            return .sleep
        case .nappy:
            return .nappy
        case .wellbeing:
            return .wellbeing
        case .milestone:
            return .notes
        case .activity:
            return .learningActivity
        case .arrival, .departure:
            return nil
        }
    }

    private static func buildDailyActivities(from buckets: [ActivityType: ActivityAggregate]?) -> [DailyActivity] {
        ActivityType.stripOrder.map { slot in
            let agg = buckets?[slot]
            let count = agg?.count ?? 0
            return DailyActivity(
                type: slot,
                count: count,
                isCompleted: count > 0,
                lastLoggedAt: agg?.lastLoggedAt
            )
        }
    }
}
