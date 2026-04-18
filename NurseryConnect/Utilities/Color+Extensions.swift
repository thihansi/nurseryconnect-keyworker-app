//
//  Color+Extensions.swift
//  NurseryConnect
//
//  Purpose: Incident category styling; brand colours come from the asset catalog
//  (Swift-generated `Color` symbols — do not redeclare them here).
//  Created by Thihansi Gunawardena on 2026-03-20.
//

import SwiftUI

// MARK: - Incident redesign tokens

extension Color {
    static let ncBackground = Color(hex: "#F5F6FA")
    static let ncPrimaryLight = Color(hex: "#EDE9FF")
    static let ncDanger = Color(hex: "#E8445A")
    static let ncWarning = Color(hex: "#F5A623")
    static let ncSuccess = Color(hex: "#27AE60")
    static let ncBorder = Color(hex: "#E5E7EB")
    static let ncBorderFocus = Color(hex: "#6B5CE7")
}

enum IncidentUI {
    static let cardCornerRadius: CGFloat = 14
    static let inputCornerRadius: CGFloat = 10
    static let sectionSpacing: CGFloat = 12
    static let cardHorizontalPadding: CGFloat = 16
    static let cardVerticalPadding: CGFloat = 14

    static let sharedShadowColor = Color.black.opacity(0.05)
    static let sharedShadowRadius: CGFloat = 6
    static let sharedShadowX: CGFloat = 0
    static let sharedShadowY: CGFloat = 2
}

// MARK: - IncidentCategorySeverity

extension IncidentCategory {
    /// Colour used on incident list badges to hint at severity.
    var badgeColor: Color {
        switch self {
        case .accidentMinor:
            return .warningAmber
        case .accidentFirstAid:
            return .alertRed
        case .safeguardingConcern:
            return .alertRed
        case .nearMiss:
            return .warningAmber
        case .allergicReaction:
            return .alertRed
        case .medicalIncident:
            return .alertRed
        }
    }
}
