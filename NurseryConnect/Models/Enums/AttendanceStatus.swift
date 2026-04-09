//
//  AttendanceStatus.swift
//  NurseryConnect
//
//  Purpose: UI-friendly attendance states used in child list cards.
//

import SwiftUI

enum AttendanceStatus: String, CaseIterable {
    case notCheckedIn = "notCheckedIn"
    case checkedIn = "checkedIn"
    case checkedOut = "checkedOut"

    var displayLabel: String {
        switch self {
        case .notCheckedIn: return "Not Checked In"
        case .checkedIn: return "Checked In"
        case .checkedOut: return "Checked Out"
        }
    }

    var color: Color {
        switch self {
        case .notCheckedIn: return Color(hex: "#FFD740")
        case .checkedIn: return Color(hex: "#4CAF50")
        case .checkedOut: return Color(hex: "#9BA3C8")
        }
    }

    var icon: String {
        switch self {
        case .notCheckedIn: return "clock.fill"
        case .checkedIn: return "checkmark.circle.fill"
        case .checkedOut: return "arrow.right.circle.fill"
        }
    }
}
