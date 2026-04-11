//
//  AuthorisedCollector.swift
//  NurseryConnect
//
//  Purpose: SwiftData model for parent-approved collection contacts per child.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import Foundation
import SwiftData

// MARK: - AuthorisedCollector

@Model
final class AuthorisedCollector {
    /// Primary key.
    var id: UUID
    /// Child this collector is authorised for.
    var childId: UUID
    /// Collector name.
    var name: String
    /// Relationship to child.
    var relationship: String

    init(
        id: UUID,
        childId: UUID,
        name: String,
        relationship: String
    ) {
        self.id = id
        self.childId = childId
        self.name = name
        self.relationship = relationship
    }
}
