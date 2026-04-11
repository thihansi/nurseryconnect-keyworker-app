//
//  AttendanceRecord.swift
//  NurseryConnect
//
//  Purpose: SwiftData model for per-child daily attendance check-in and check-out.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import Foundation
import SwiftData

// MARK: - AttendanceRecord

@Model
final class AttendanceRecord {
    /// Primary key.
    var id: UUID
    /// Child this attendance record belongs to.
    var childId: UUID
    /// Normalized calendar day (`startOfDay`) for matching today's record.
    var date: Date
    /// Recorded check-in time.
    var checkInTime: Date?
    /// Recorded check-out time.
    var checkOutTime: Date?
    /// Name of adult who dropped off the child.
    var droppedOffBy: String
    /// Relationship of drop-off person to the child.
    var droppedOffByRelationship: String
    /// Name of person who collected the child.
    var pickedUpBy: String?
    /// Relationship of collecting person to the child.
    var pickedUpByRelationship: String?
    /// Indicates collection was completed by someone not on the authorised list.
    var wasUnauthorisedPickup: Bool = false
    /// Required safeguarding reason when pickup was unauthorised.
    var unauthorisedPickupReason: String?
    /// Timestamp when the app simulated notifying the parent.
    var parentNotificationSimulatedAt: Date?
    /// Optional handover notes for either side of the handover.
    var handoverNotes: String?

    init(
        id: UUID,
        childId: UUID,
        date: Date,
        checkInTime: Date? = nil,
        checkOutTime: Date? = nil,
        droppedOffBy: String,
        droppedOffByRelationship: String,
        pickedUpBy: String? = nil,
        pickedUpByRelationship: String? = nil,
        wasUnauthorisedPickup: Bool = false,
        unauthorisedPickupReason: String? = nil,
        parentNotificationSimulatedAt: Date? = nil,
        handoverNotes: String? = nil
    ) {
        self.id = id
        self.childId = childId
        self.date = date
        self.checkInTime = checkInTime
        self.checkOutTime = checkOutTime
        self.droppedOffBy = droppedOffBy
        self.droppedOffByRelationship = droppedOffByRelationship
        self.pickedUpBy = pickedUpBy
        self.pickedUpByRelationship = pickedUpByRelationship
        self.wasUnauthorisedPickup = wasUnauthorisedPickup
        self.unauthorisedPickupReason = unauthorisedPickupReason
        self.parentNotificationSimulatedAt = parentNotificationSimulatedAt
        self.handoverNotes = handoverNotes
    }
}

// MARK: - AttendanceRelationship

enum AttendanceRelationship: String, CaseIterable, Identifiable {
    case mother
    case father
    case grandparent
    case childminder
    case other

    var id: String { rawValue }
}
