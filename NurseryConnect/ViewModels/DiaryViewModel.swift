//
//  DiaryViewModel.swift
//  NurseryConnect
//
//  Purpose: Reads and writes diary entries for a single child with validation.
//  Created by Thihansi Gunawardena on 2026-03-30.
//

import Combine
import Foundation
import SwiftData

// MARK: - DiaryViewModel

/// Coordinates diary timeline data and persistence for one child.
@MainActor
final class DiaryViewModel: ObservableObject {
    /// Entries currently loaded for the selected day.
    @Published private(set) var entries: [DiaryEntry] = []
    /// Entry manually promoted to the top of the schedule deck.
    @Published private(set) var prioritizedEntryId: UUID?
    /// Child identifier for queries.
    private let childId: UUID
    /// SwiftData access.
    private var modelContext: ModelContext?

    /// Creates a diary view model for a specific child.
    /// - Parameters:
    ///   - childId: Target child.
    ///   - modelContext: Optional context; bind later if nil.
    init(childId: UUID, modelContext: ModelContext? = nil) {
        self.childId = childId
        self.modelContext = modelContext
    }

    /// Binds or replaces the model context.
    /// - Parameter context: Active context.
    func bind(modelContext context: ModelContext) {
        modelContext = context
    }

    /// Fetches diary entries for the child on a calendar day, oldest first.
    /// - Parameters:
    ///   - day: Reference day.
    ///   - calendar: Calendar boundary rules.
    func refreshEntries(on day: Date = Date(), calendar: Calendar = .current) {
        if let modelContext {
            DailyScheduleService.seedDailyScheduleIfNeeded(for: childId, on: day, context: modelContext)
        }
        entries = fetchEntriesForChild(on: day, calendar: calendar)
        if let prioritizedEntryId, !entries.contains(where: { $0.id == prioritizedEntryId && !$0.isCompleted }) {
            self.prioritizedEntryId = nil
        }
    }

    /// Fetches diary entries for the child on a calendar day, oldest first.
    /// - Parameters:
    ///   - day: Reference day.
    ///   - calendar: Calendar boundary rules.
    /// - Returns: Ordered entries.
    func fetchEntriesForChild(on day: Date = Date(), calendar: Calendar = .current) -> [DiaryEntry] {
        guard let modelContext else {
            return []
        }
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else {
            return []
        }
        let childUUID = childId
        let predicate = #Predicate<DiaryEntry> { entry in
            entry.childId == childUUID && entry.timestamp >= start && entry.timestamp < end
        }
        var descriptor = FetchDescriptor<DiaryEntry>(
            predicate: predicate,
            sortBy: [SortDescriptor(\DiaryEntry.timestamp, order: .forward)]
        )
        descriptor.fetchLimit = 500
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }

    // MARK: - Derived collections

    /// All pending entries sorted by schedule time.
    var pendingEntries: [DiaryEntry] {
        let pending = entries
            .filter { !$0.isCompleted }
            .sorted { $0.timestamp < $1.timestamp }
        guard
            let prioritizedEntryId,
            let index = pending.firstIndex(where: { $0.id == prioritizedEntryId })
        else {
            return pending
        }
        var reordered = pending
        let promoted = reordered.remove(at: index)
        reordered.insert(promoted, at: 0)
        return reordered
    }

    /// Completed entries sorted by latest completion first.
    var completedEntries: [DiaryEntry] {
        entries
            .filter { $0.isCompleted }
            .sorted { lhs, rhs in
                (lhs.completedAt ?? lhs.timestamp) > (rhs.completedAt ?? rhs.timestamp)
            }
    }

    /// Schedule deck order: pending first, then completed.
    var orderedEntries: [DiaryEntry] {
        pendingEntries + completedEntries
    }

    /// Fraction of completed entries for the day.
    var progressFraction: Double {
        guard !entries.isEmpty else { return 0 }
        return Double(completedEntries.count) / Double(entries.count)
    }

    /// Most recent mood emoji per daily slot.
    var currentMood: (arrival: String?, midday: String?, departure: String?) {
        let moodEntries = entries
            .filter { $0.entryType == .moodCheckIn }
            .sorted { $0.timestamp > $1.timestamp }
        var arrival: String?
        var midday: String?
        var departure: String?
        for entry in moodEntries {
            let payload = parseMoodPayload(entry.scheduleNotes)
            switch payload.slot {
            case "arrival":
                if arrival == nil { arrival = payload.emoji }
            case "midday":
                if midday == nil { midday = payload.emoji }
            case "departure":
                if departure == nil { departure = payload.emoji }
            default:
                break
            }
        }
        return (arrival, midday, departure)
    }

    // MARK: - Task actions

    /// Marks an entry complete and timestamps the completion.
    func markComplete(entryId: UUID) {
        guard let modelContext, let entry = entries.first(where: { $0.id == entryId }) else { return }
        entry.isCompleted = true
        entry.completedAt = Date()
        if prioritizedEntryId == entryId {
            prioritizedEntryId = nil
        }
        try? modelContext.save()
        refreshEntries(on: entry.timestamp)
    }

    /// Returns an entry to pending state.
    func markPending(entryId: UUID) {
        guard let modelContext, let entry = entries.first(where: { $0.id == entryId }) else { return }
        entry.isCompleted = false
        entry.completedAt = nil
        try? modelContext.save()
        refreshEntries(on: entry.timestamp)
    }

    /// Promotes a pending entry to the top of the schedule deck.
    func promoteEntryToTop(_ entryId: UUID) {
        guard entries.contains(where: { $0.id == entryId && !$0.isCompleted }) else { return }
        prioritizedEntryId = entryId
    }

    /// Persists note edits from the active task card.
    func updateNotes(entryId: UUID, notes: String) {
        guard let modelContext, let entry = entries.first(where: { $0.id == entryId }) else { return }
        entry.notes = notes
        entry.details = notes
        try? modelContext.save()
    }

    /// Appends a quick note to an existing entry.
    func appendAutoNote(entryId: UUID) {
        guard let modelContext, let entry = entries.first(where: { $0.id == entryId }) else { return }
        let stamp = Date().ncFormattedShortTime()
        let addition = "Note added at \(stamp)."
        if entry.notes.isEmpty {
            entry.notes = addition
        } else {
            entry.notes += "\n\(addition)"
        }
        entry.details = entry.notes
        try? modelContext.save()
        refreshEntries(on: entry.timestamp)
    }

    /// Deletes an entry permanently from SwiftData.
    func deleteEntry(entryId: UUID) {
        guard let modelContext, let entry = entries.first(where: { $0.id == entryId }) else { return }
        modelContext.delete(entry)
        try? modelContext.save()
        refreshEntries(on: Date())
    }

    /// Records mood for the current day-part slot.
    func recordMoodCheckIn(emoji: String) {
        guard let modelContext else { return }
        let now = Date()
        let slot = moodSlot(for: now)
        if let existing = entries
            .filter({ $0.entryType == .moodCheckIn })
            .first(where: { parseMoodPayload($0.scheduleNotes).slot == slot }) {
            existing.notes = encodeMoodPayload(slot: slot, emoji: emoji)
            existing.details = existing.notes
            existing.timestamp = now
        } else {
            let entry = DiaryEntry(
                id: UUID(),
                childId: childId,
                timestamp: now,
                entryTypeRaw: DiaryEntryType.moodCheckIn.rawValue,
                details: encodeMoodPayload(slot: slot, emoji: emoji),
                title: "\(slot.capitalized) mood check-in",
                notes: encodeMoodPayload(slot: slot, emoji: emoji),
                isCompleted: true,
                completedAt: now
            )
            modelContext.insert(entry)
        }
        try? modelContext.save()
        refreshEntries(on: now)
    }

    // MARK: - Mood helpers

    private func moodSlot(for date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 11 { return "arrival" }
        if hour < 15 { return "midday" }
        return "departure"
    }

    private func encodeMoodPayload(slot: String, emoji: String) -> String {
        "slot=\(slot);emoji=\(emoji)"
    }

    private func parseMoodPayload(_ text: String) -> (slot: String, emoji: String?) {
        let pieces = text.split(separator: ";").map(String.init)
        var slot = ""
        var emoji: String?
        for piece in pieces {
            if piece.hasPrefix("slot=") {
                slot = String(piece.dropFirst("slot=".count))
            } else if piece.hasPrefix("emoji=") {
                emoji = String(piece.dropFirst("emoji=".count))
            }
        }
        return (slot, emoji)
    }

    /// Validates a draft without mutating persistence.
    /// - Parameter draft: Proposed entry.
    /// - Returns: Field errors keyed by logical field name.
    func validateEntry(_ draft: DiaryEntryDraft) -> [String: String] {
        DiaryEntryValidation.validationMessages(for: draft)
    }

    /// Persists a validated diary entry with an automatic timestamp.
    /// - Parameter draft: Source draft.
    /// - Returns: Whether save succeeded.
    @discardableResult
    func addEntry(_ draft: DiaryEntryDraft) -> Bool {
        let issues = validateEntry(draft)
        if !issues.isEmpty {
            return false
        }
        guard let modelContext else {
            return false
        }
        let capturedAt = Date()
        let combinedNappyDetails: String
        if draft.entryType == .nappy || draft.entryType == .nappyChange {
            let notes = draft.nappyNotes.trimmingCharacters(in: .whitespacesAndNewlines)
            combinedNappyDetails = notes
        } else {
            combinedNappyDetails = draft.details.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let detailsText: String
        switch draft.entryType {
        case .nappy, .nappyChange:
            detailsText = combinedNappyDetails
        case .sleep:
            if let start = draft.sleepStart, let end = draft.sleepEnd, end > start {
                let minutes = Int(end.timeIntervalSince(start) / 60)
                let hours = minutes / 60
                let remainder = minutes % 60
                detailsText = "Slept \(hours)h \(remainder)m"
            } else {
                detailsText = combinedNappyDetails
            }
        default:
            detailsText = draft.details.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let entry = DiaryEntry(
            id: UUID(),
            childId: draft.childId,
            timestamp: capturedAt,
            entryTypeRaw: draft.entryType.rawValue,
            details: detailsText,
            title: draft.entryType.displayTitle,
            notes: detailsText,
            eyfsAreaRaw: draft.eyfsArea?.rawValue,
            moodRatingRaw: draft.moodRating?.rawValue,
            mealSlotRaw: draft.mealSlot?.rawValue,
            mealConsumptionRaw: draft.mealConsumption?.rawValue,
            fluidIntakeMl: draft.entryType == .meal ? draft.fluidIntakeMl : nil,
            drinkTypeRaw: draft.drinkType?.rawValue,
            sleepStart: draft.entryType == .sleep ? draft.sleepStart : nil,
            sleepEnd: draft.entryType == .sleep ? draft.sleepEnd : nil,
            nappyTypeRaw: draft.nappyType?.rawValue,
            milestoneNextSteps: draft.entryType == .milestone ? draft.milestoneNextSteps : nil
        )
        modelContext.insert(entry)
        do {
            try modelContext.save()
            refreshEntries(on: capturedAt)
            return true
        } catch {
            modelContext.delete(entry)
            return false
        }
    }
}
