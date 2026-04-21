//
//  NappyChangeType.swift
//  NurseryConnect
//
//  Purpose: Nappy check outcomes for care logs.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - NappyChangeType

/// Result of a nappy check or change.
enum NappyChangeType: String, CaseIterable, Codable, Sendable {
    case wet
    case dirty
    case both
    case none
}
