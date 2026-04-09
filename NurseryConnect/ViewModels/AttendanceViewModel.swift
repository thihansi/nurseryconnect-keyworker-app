//
//  AttendanceViewModel.swift
//  NurseryConnect
//
//  Purpose: Manages check-in/check-out and daily attendance states.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class AttendanceViewModel {
    // MARK: State
    var records: [AttendanceRecord] = []
    var isLoading = false
    var errorMessage: String?

    // MARK: Check-In Sheet State
    var showingCheckInSheet = false
    var showingCheckOutSheet = false
    var selectedChildForCheckIn: Child?
    var checkInCollectorName = ""
    var checkInCollectorIsAuthorized = true
    var checkInHandoverNotes = ""
    var checkInMood: MoodRating = .happy
    var checkInCollectorNotInList = false

    // MARK: Check-Out Sheet State
    var checkOutCollectorName = ""
    var checkOutMood: MoodRating = .happy

    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // Returns today's AttendanceRecord for a child, creating one if absent
    func todayRecord(for child: Child) -> AttendanceRecord? {
        let today = Calendar.current.startOfDay(for: Date())
        return records.first { $0.childId == child.id && $0.date == today }
    }

    func attendanceStatus(for child: Child) -> AttendanceStatus {
        guard let record = todayRecord(for: child) else { return .awaitingArrival }
        if record.isAbsent { return .absent }
        if record.checkInTime != nil && record.checkOutTime != nil { return .checkedOut }
        if record.checkInTime != nil { return .present }
        return .awaitingArrival
    }

    func fetchTodayRecords() {
        let today = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<AttendanceRecord>(
            predicate: #Predicate { $0.date == today }
        )
        records = (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: Check-In
    func validateCheckIn() -> [String] {
        var errors: [String] = []
        if checkInCollectorName.trimmingCharacters(in: .whitespaces).isEmpty {
            errors.append("Please enter the name of the person dropping off.")
        }
        return errors
    }

    func confirmCheckIn(for child: Child) {
        do {
            let today = Calendar.current.startOfDay(for: Date())
            if let existing = todayRecord(for: child) {
                existing.checkInTime = existing.checkInTime ?? Date()
                existing.isAbsent = false
                existing.absenceReason = ""
                existing.droppedOffBy = checkInCollectorName
                existing.arrivalMoodRaw = checkInMood.rawValue
                existing.handoverNotes = checkInHandoverNotes
            } else {
                let record = AttendanceRecord(childId: child.id, date: today)
                record.checkInTime = Date()
                record.droppedOffBy = checkInCollectorName
                record.arrivalMoodRaw = checkInMood.rawValue
                record.handoverNotes = checkInHandoverNotes
                modelContext.insert(record)
            }
            try modelContext.save()
            fetchTodayRecords()
            resetCheckInState()
        } catch {
            errorMessage = "Unable to confirm check-in. Please try again."
        }
    }

    // MARK: Check-Out
    func confirmCheckOut(for child: Child) {
        do {
            guard let record = todayRecord(for: child) else { return }
            record.checkOutTime = Date()
            record.collectedBy = checkOutCollectorName
            record.departureMoodRaw = checkOutMood.rawValue
            try modelContext.save()
            fetchTodayRecords()
            resetCheckOutState()
        } catch {
            errorMessage = "Unable to confirm check-out. Please try again."
        }
    }

    // MARK: Mark Absent
    func markAbsent(child: Child, reason: String) {
        do {
            let today = Calendar.current.startOfDay(for: Date())
            if let existing = todayRecord(for: child) {
                existing.isAbsent = true
                existing.absenceReason = reason
                existing.checkInTime = nil
                existing.checkOutTime = nil
            } else {
                let record = AttendanceRecord(childId: child.id, date: today)
                record.isAbsent = true
                record.absenceReason = reason
                modelContext.insert(record)
            }
            try modelContext.save()
            fetchTodayRecords()
        } catch {
            errorMessage = "Unable to mark absence right now."
        }
    }

    private func resetCheckInState() {
        checkInCollectorName = ""
        checkInHandoverNotes = ""
        checkInMood = .happy
        checkInCollectorIsAuthorized = true
        checkInCollectorNotInList = false
        selectedChildForCheckIn = nil
    }

    private func resetCheckOutState() {
        checkOutCollectorName = ""
        checkOutMood = .happy
    }
}
