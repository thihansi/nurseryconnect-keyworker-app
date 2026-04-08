//
//  BodySide.swift
//  NurseryConnect
//
//  Purpose: Front or back orientation for body map markers.
//  Created by Thihansi Gunawardena on 2026-03-21.
//

import Foundation

// MARK: - BodySide

/// Which body silhouette is active on the incident body map.
enum BodySide: String, CaseIterable, Codable, Sendable {
    case front
    case back
}
