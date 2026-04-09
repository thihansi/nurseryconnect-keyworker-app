//
//  AttendanceRecord.swift
//  NurseryConnect
//
//  Purpose: Stores daily child attendance check-in/check-out data.
//

import Foundation
import SwiftData

@Model
final class AttendanceRecord {
    var id: UUID
    var childId: UUID
    /// Day-only date normalized to midnight.
    var date: Date
    var checkInTime: Date?
    var checkOutTime: Date?
    var droppedOffBy: String
    var collectedBy: String
    var arrivalMoodRaw: String
    var departureMoodRaw: String
    var handoverNotes: String
    var isAbsent: Bool
    var absenceReason: String

    init(childId: UUID, date: Date) {
        self.id = UUID()
        self.childId = childId
        self.date = Calendar.current.startOfDay(for: date)
        self.droppedOffBy = ""
        self.collectedBy = ""
        self.arrivalMoodRaw = MoodRating.happy.rawValue
        self.departureMoodRaw = MoodRating.happy.rawValue
        self.handoverNotes = ""
        self.isAbsent = false
        self.absenceReason = ""
    }
}
