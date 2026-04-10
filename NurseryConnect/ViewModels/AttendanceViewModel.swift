//
//  AttendanceViewModel.swift
//  NurseryConnect
//
//  Purpose: Handles daily attendance fetch, check-in/check-out, and collector lookup.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import Foundation
import Combine
import SwiftData

// MARK: - AttendanceViewModel

@MainActor
final class AttendanceViewModel: ObservableObject {
    @Published private(set) var todaysRecord: AttendanceRecord?
    @Published private(set) var authorisedCollectors: [AuthorisedCollector] = []
    @Published var showCheckInSuccess = false

    private let childId: UUID
    private var modelContext: ModelContext?

    init(childId: UUID, modelContext: ModelContext? = nil) {
        self.childId = childId
        self.modelContext = modelContext
    }

    func bind(modelContext context: ModelContext) {
        modelContext = context
    }

    func refresh(for day: Date = Date(), calendar: Calendar = .current) {
        todaysRecord = fetchRecord(for: day, calendar: calendar)
        authorisedCollectors = fetchCollectors()
    }

    @discardableResult
    func confirmCheckIn(_ draft: AttendanceCheckInDraft, at timestamp: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let modelContext else { return false }
        guard draft.isValid else { return false }

        let day = calendar.startOfDay(for: timestamp)
        if let existing = fetchRecord(for: timestamp, calendar: calendar) {
            existing.checkInTime = timestamp
            existing.droppedOffBy = draft.droppedOffBy
            existing.droppedOffByRelationship = draft.relationship.rawValue
            existing.handoverNotes = draft.handoverNotesOrNil
        } else {
            let record = AttendanceRecord(
                id: UUID(),
                childId: childId,
                date: day,
                checkInTime: timestamp,
                droppedOffBy: draft.droppedOffBy,
                droppedOffByRelationship: draft.relationship.rawValue,
                handoverNotes: draft.handoverNotesOrNil
            )
            modelContext.insert(record)
        }

        do {
            try modelContext.save()
            refresh(for: timestamp, calendar: calendar)
            showCheckInSuccess = true
            Task {
                try? await Task.sleep(for: .milliseconds(1300))
                showCheckInSuccess = false
            }
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func confirmCheckOut(_ draft: AttendanceCheckOutDraft, at timestamp: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let modelContext else { return false }
        guard draft.isValid else { return false }
        guard let record = fetchRecord(for: timestamp, calendar: calendar) else { return false }

        record.checkOutTime = timestamp
        record.pickedUpBy = draft.pickedUpBy
        record.pickedUpByRelationship = draft.finalRelationship
        let existing = record.handoverNotes?.trimmingCharacters(in: .whitespacesAndNewlines)
        let latest = draft.handoverNotesOrNil
        record.handoverNotes = [existing, latest].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n\n")
        if record.handoverNotes?.isEmpty == true {
            record.handoverNotes = nil
        }

        do {
            try modelContext.save()
            refresh(for: timestamp, calendar: calendar)
            return true
        } catch {
            return false
        }
    }

    private func fetchRecord(for day: Date, calendar: Calendar) -> AttendanceRecord? {
        guard let modelContext else { return nil }
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return nil }
        let childUUID = childId
        let descriptor = FetchDescriptor<AttendanceRecord>(
            predicate: #Predicate { record in
                record.childId == childUUID && record.date >= start && record.date < end
            },
            sortBy: [SortDescriptor(\AttendanceRecord.date, order: .reverse)]
        )
        return try? modelContext.fetch(descriptor).first
    }

    private func fetchCollectors() -> [AuthorisedCollector] {
        guard let modelContext else { return [] }
        let childUUID = childId
        let descriptor = FetchDescriptor<AuthorisedCollector>(
            predicate: #Predicate { collector in
                collector.childId == childUUID
            },
            sortBy: [SortDescriptor(\AuthorisedCollector.name, order: .forward)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}

// MARK: - Check-in Draft

struct AttendanceCheckInDraft {
    var droppedOffBy = ""
    var relationship: AttendanceRelationship = .mother
    var handoverNotes = ""

    var droppedOffByTrimmed: String {
        droppedOffBy.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var handoverNotesOrNil: String? {
        let notes = handoverNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return notes.isEmpty ? nil : notes
    }

    var isValid: Bool {
        !droppedOffByTrimmed.isEmpty
    }
}

// MARK: - Check-out Draft

struct AttendanceCheckOutDraft {
    var selectedCollectorId: UUID?
    var pickedUpBy = ""
    var relationship: AttendanceRelationship = .mother
    var customRelationship = ""
    var handoverNotes = ""

    var pickedUpByTrimmed: String {
        pickedUpBy.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var customRelationshipTrimmed: String {
        customRelationship.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var finalRelationship: String {
        if relationship == .other {
            return customRelationshipTrimmed
        }
        return relationship.rawValue
    }

    var handoverNotesOrNil: String? {
        let notes = handoverNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return notes.isEmpty ? nil : notes
    }

    var isValid: Bool {
        guard !pickedUpByTrimmed.isEmpty else { return false }
        if relationship == .other {
            return !customRelationshipTrimmed.isEmpty
        }
        return true
    }
}
