//
//  Child.swift
//  NurseryConnect
//
//  Purpose: SwiftData model for a child assigned to the keyworker.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation
import SwiftData

// MARK: - Child

/// A child profile visible to the signed-in keyworker (implicit assignment).
@Model
final class Child {
    /// Stable identifier for the child record.
    var id: UUID
    /// Legal full name.
    var fullName: String
    /// Name used day-to-day in the room.
    var preferredName: String
    /// Date of birth for age-appropriate care planning.
    var dateOfBirth: Date
    /// Nursery room label.
    var roomName: String
    /// Hex colour for avatar backgrounds (e.g. "#FF8AC6").
    var profileColorHex: String
    /// Known allergens; empty when none recorded.
    var allergies: [String]
    /// Dietary notes including parental instructions.
    var dietaryNotes: String
    /// Whether photo/video consent is on file.
    var hasPhotographyConsent: Bool
    /// People approved to collect this child.
    var authorizedCollectors: [String]
    /// Assigned keyworker display name.
    var keyworkerName: String
    /// Session start time in 24-hour format.
    var sessionStartTime: String
    /// Session end time in 24-hour format.
    var sessionEndTime: String

    /// Creates a persisted child profile.
    /// - Parameters:
    ///   - id: Primary key.
    ///   - fullName: Legal name.
    ///   - preferredName: Display name.
    ///   - dateOfBirth: DOB.
    ///   - roomName: Room assignment.
    ///   - profileColorHex: Avatar tint hex.
    ///   - allergies: Allergen list.
    ///   - dietaryNotes: Diet notes.
    ///   - hasPhotographyConsent: Consent flag.
    ///   - authorizedCollectors: Approved collectors.
    ///   - keyworkerName: Assigned keyworker.
    ///   - sessionStartTime: Child session start.
    ///   - sessionEndTime: Child session end.
    init(
        id: UUID,
        fullName: String,
        preferredName: String,
        dateOfBirth: Date,
        roomName: String,
        profileColorHex: String,
        allergies: [String],
        dietaryNotes: String,
        hasPhotographyConsent: Bool,
        authorizedCollectors: [String] = [],
        keyworkerName: String = "Your Name",
        sessionStartTime: String = "08:00",
        sessionEndTime: String = "17:30"
    ) {
        self.id = id
        self.fullName = fullName
        self.preferredName = preferredName
        self.dateOfBirth = dateOfBirth
        self.roomName = roomName
        self.profileColorHex = profileColorHex
        self.allergies = allergies
        self.dietaryNotes = dietaryNotes
        self.hasPhotographyConsent = hasPhotographyConsent
        self.authorizedCollectors = authorizedCollectors
        self.keyworkerName = keyworkerName
        self.sessionStartTime = sessionStartTime
        self.sessionEndTime = sessionEndTime
    }
}
