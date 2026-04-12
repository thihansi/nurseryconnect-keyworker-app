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

func notifyParentsOfUnauthorisedPickup(childId: UUID, collectorName: String) {
    // Placeholder for future push/SMS/email integration.
    _ = (childId, collectorName)
}

// MARK: - AttendanceViewModel

@MainActor
final class AttendanceViewModel: ObservableObject {
    @Published private(set) var todaysRecord: AttendanceRecord?
    @Published private(set) var authorisedCollectors: [AuthorisedCollector] = []
    @Published var showCheckInSuccess = false
    @Published var showMockParentNotificationAlert = false
    @Published var lastMockParentNotificationMessage = ""

    private let childId: UUID
    private var modelContext: ModelContext?
    private var hasPostedAttendanceAlertForToday = false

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
        postAttendanceAlertIfNeeded(referenceDay: day, calendar: calendar)
    }

    @discardableResult
    func confirmCheckIn(_ draft: AttendanceCheckInDraft, at timestamp: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let modelContext else { return false }
        guard draft.isValid else { return false }

        let day = calendar.startOfDay(for: timestamp)
        if let existing = fetchRecord(for: timestamp, calendar: calendar) {
            existing.checkInTime = timestamp
            existing.droppedOffBy = draft.droppedOffBy
            existing.droppedOffByRelationship = draft.finalRelationship
            existing.handoverNotes = draft.handoverNotesOrNil
        } else {
            let record = AttendanceRecord(
                id: UUID(),
                childId: childId,
                date: day,
                checkInTime: timestamp,
                droppedOffBy: draft.droppedOffBy,
                droppedOffByRelationship: draft.finalRelationship,
                handoverNotes: draft.handoverNotesOrNil
            )
            modelContext.insert(record)
        }

        do {
            try modelContext.save()
            refresh(for: timestamp, calendar: calendar)
            hasPostedAttendanceAlertForToday = false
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
        let isUnauthorisedPickup = draft.isUnauthorisedPickup
        if isUnauthorisedPickup && draft.unauthorisedPickupReasonOrNil == nil {
            return false
        }

        record.checkOutTime = timestamp
        record.pickedUpBy = draft.pickedUpBy
        record.pickedUpByRelationship = draft.finalRelationship
        record.wasUnauthorisedPickup = isUnauthorisedPickup
        record.unauthorisedPickupReason = draft.unauthorisedPickupReasonOrNil
        record.parentNotificationSimulatedAt = isUnauthorisedPickup ? timestamp : nil
        let existing = record.handoverNotes?.trimmingCharacters(in: .whitespacesAndNewlines)
        let latest = draft.handoverNotesOrNil
        record.handoverNotes = [existing, latest].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n\n")
        if record.handoverNotes?.isEmpty == true {
            record.handoverNotes = nil
        }

        do {
            try modelContext.save()
            refresh(for: timestamp, calendar: calendar)
            let pickedUpByName = draft.pickedUpByTrimmed
            if isUnauthorisedPickup && !pickedUpByName.isEmpty {
                notifyParentsOfUnauthorisedPickup(childId: childId, collectorName: pickedUpByName)
                lastMockParentNotificationMessage = "Unauthorised pickup recorded for \(pickedUpByName). Parent notification has been sent in-app."
                showMockParentNotificationAlert = true
            } else {
                showMockParentNotificationAlert = false
                lastMockParentNotificationMessage = ""
            }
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

    private func postAttendanceAlertIfNeeded(referenceDay: Date, calendar: Calendar) {
        guard let record = todaysRecord, record.checkInTime != nil else {
            let expectedArrivalHour = 10
            let startOfDay = calendar.startOfDay(for: referenceDay)
            guard let expectedArrival = calendar.date(byAdding: .hour, value: expectedArrivalHour, to: startOfDay) else {
                return
            }
            guard Date() >= expectedArrival else {
                return
            }
            let dayKey = dailyAlertKey(for: referenceDay, calendar: calendar)
            let alreadyPosted = UserDefaults.standard.bool(forKey: dayKey)
            guard alreadyPosted == false, hasPostedAttendanceAlertForToday == false else {
                return
            }
            let childName = resolveChildName() ?? "A child"
            AppNotificationEvents.post(
                type: .attendanceAlert,
                title: "Attendance alert",
                body: "\(childName) has not been checked in by the expected arrival time.",
                relatedEntityId: childId.uuidString,
                relatedEntityType: .attendance
            )
            hasPostedAttendanceAlertForToday = true
            UserDefaults.standard.set(true, forKey: dayKey)
            return
        }
        if record.checkInTime != nil {
            hasPostedAttendanceAlertForToday = false
        }
    }

    private func dailyAlertKey(for day: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: day)
        let y = components.year ?? 0
        let m = components.month ?? 0
        let d = components.day ?? 0
        return "attendance.alert.\(childId.uuidString).\(y)-\(m)-\(d)"
    }

    private func resolveChildName() -> String? {
        guard let modelContext else { return nil }
        let target = childId
        var descriptor = FetchDescriptor<Child>(predicate: #Predicate { child in
            child.id == target
        })
        descriptor.fetchLimit = 1
        guard let child = try? modelContext.fetch(descriptor).first else { return nil }
        let preferred = child.preferredName.trimmingCharacters(in: .whitespacesAndNewlines)
        return preferred.isEmpty ? child.fullName : preferred
    }
}

// MARK: - Check-in Draft

struct AttendanceCheckInDraft {
    var selectedCollectorId: UUID?
    var selectedCollectorRelationship: String?
    var isUsingSomeoneElse = false
    var droppedOffBy = ""
    var handoverNotes = ""

    var droppedOffByTrimmed: String {
        droppedOffBy.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var finalRelationship: String {
        selectedCollectorRelationship ?? AttendanceRelationship.other.rawValue
    }

    var handoverNotesOrNil: String? {
        let notes = handoverNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return notes.isEmpty ? nil : notes
    }

    var isValid: Bool {
        if !isUsingSomeoneElse {
            return selectedCollectorId != nil
        }
        return !droppedOffByTrimmed.isEmpty
    }
}

// MARK: - Check-out Draft

struct AttendanceCheckOutDraft {
    var selectedCollectorId: UUID?
    var selectedCollectorRelationship: String?
    var isUsingSomeoneElse = false
    var pickedUpBy = ""
    var handoverNotes = ""
    var unauthorisedPickupReason = ""

    var pickedUpByTrimmed: String {
        pickedUpBy.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var finalRelationship: String {
        selectedCollectorRelationship ?? AttendanceRelationship.other.rawValue
    }

    var handoverNotesOrNil: String? {
        let notes = handoverNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        return notes.isEmpty ? nil : notes
    }

    var unauthorisedPickupReasonOrNil: String? {
        let reason = unauthorisedPickupReason.trimmingCharacters(in: .whitespacesAndNewlines)
        return reason.isEmpty ? nil : reason
    }

    var isUnauthorisedPickup: Bool {
        isUsingSomeoneElse
    }

    var isValid: Bool {
        if !isUsingSomeoneElse {
            return selectedCollectorId != nil
        }
        guard !pickedUpByTrimmed.isEmpty else { return false }
        if isUnauthorisedPickup {
            return unauthorisedPickupReasonOrNil != nil
        }
        return true
    }
}
