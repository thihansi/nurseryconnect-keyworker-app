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
    enum AttendanceActionResult: Equatable {
        case success(message: String)
        case failure(message: String)
    }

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
    var checkOutCollectorRelationship = "Guardian"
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
        guard let record = todayRecord(for: child) else { return .notCheckedIn }
        if record.checkInTime != nil && record.checkOutTime != nil { return .checkedOut }
        if record.checkInTime != nil { return .checkedIn }
        return .notCheckedIn
    }

    /// A child is implicitly absent for the day when no check-in exists.
    func isImplicitlyAbsent(for child: Child) -> Bool {
        guard let record = todayRecord(for: child) else { return true }
        return record.checkInTime == nil
    }

    func fetchTodayRecords() {
        let today = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<AttendanceRecord>(
            predicate: #Predicate { $0.date == today }
        )
        records = (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: Check-In
    func validateCheckIn(for child: Child) -> [String] {
        var errors: [String] = []
        if checkInCollectorName.trimmingCharacters(in: .whitespaces).isEmpty {
            errors.append("Please enter the name of the person dropping off.")
        }
        if let existing = todayRecord(for: child), existing.checkInTime != nil {
            errors.append("This child has already been checked in today.")
        }
        return errors
    }

    func confirmCheckIn(for child: Child) -> AttendanceActionResult {
        do {
            let today = Calendar.current.startOfDay(for: Date())
            if let existing = todayRecord(for: child), existing.checkInTime != nil {
                return .failure(message: "Child is already checked in.")
            }
            let record = todayRecord(for: child) ?? AttendanceRecord(childId: child.id, date: today)
            let checkInMoment = Date()
            record.checkInTime = checkInMoment
            record.droppedOffBy = checkInCollectorName.trimmingCharacters(in: .whitespacesAndNewlines)
            record.arrivalMoodRaw = checkInMood.rawValue
            record.handoverNotes = checkInHandoverNotes
            if todayRecord(for: child) == nil {
                modelContext.insert(record)
            }
            try modelContext.save()
            fetchTodayRecords()
            resetCheckInState()
            return .success(message: "Checked in at \(DateFormatter.ncTime.string(from: checkInMoment)).")
        } catch {
            errorMessage = "Unable to confirm check-in. Please try again."
            return .failure(message: errorMessage ?? "Unable to confirm check-in.")
        }
    }

    // MARK: Check-Out
    func validateCheckOut(for child: Child) -> [String] {
        var errors: [String] = []
        guard let record = todayRecord(for: child), record.checkInTime != nil else {
            errors.append("Check-out is only available after check-in.")
            return errors
        }
        if record.checkOutTime != nil {
            errors.append("This child has already been checked out today.")
        }
        let trimmedName = checkOutCollectorName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedName.isEmpty {
            errors.append("Please select who collected the child.")
        } else if !child.authorizedCollectors.contains(trimmedName) {
            errors.append("Collector must be selected from the authorised list.")
        }
        if checkOutCollectorRelationship.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Please select collector relationship.")
        }
        return errors
    }

    func confirmCheckOut(for child: Child) -> AttendanceActionResult {
        do {
            guard let record = todayRecord(for: child), record.checkInTime != nil else {
                return .failure(message: "Child must be checked in before check-out.")
            }
            guard record.checkOutTime == nil else {
                return .failure(message: "Child is already checked out.")
            }
            let trimmedCollector = checkOutCollectorName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard child.authorizedCollectors.contains(trimmedCollector) else {
                return .failure(message: "Collector is not authorised for this child.")
            }

            let checkOutMoment = Date()
            record.checkOutTime = checkOutMoment
            record.collectedBy = trimmedCollector
            record.collectorRelationship = checkOutCollectorRelationship.trimmingCharacters(in: .whitespacesAndNewlines)
            record.departureMoodRaw = checkOutMood.rawValue
            try modelContext.save()
            fetchTodayRecords()
            resetCheckOutState()
            return .success(message: "Checked out at \(DateFormatter.ncTime.string(from: checkOutMoment)).")
        } catch {
            errorMessage = "Unable to confirm check-out. Please try again."
            return .failure(message: errorMessage ?? "Unable to confirm check-out.")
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
        checkOutCollectorRelationship = "Guardian"
        checkOutMood = .happy
    }
}
