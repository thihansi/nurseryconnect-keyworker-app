//
//  AttendanceStatus.swift
//  NurseryConnect
//
//  Purpose: UI-friendly attendance states used in child list cards.
//

import SwiftUI

enum AttendanceStatus: String, CaseIterable {
    case awaitingArrival = "awaiting"
    case present = "present"
    case checkedOut = "checkedOut"
    case absent = "absent"

    var displayLabel: String {
        switch self {
        case .awaitingArrival: return "Awaiting"
        case .present: return "Present"
        case .checkedOut: return "Checked Out"
        case .absent: return "Absent"
        }
    }

    var color: Color {
        switch self {
        case .awaitingArrival: return Color(hex: "#FFD740")
        case .present: return Color(hex: "#4CAF50")
        case .checkedOut: return Color(hex: "#9BA3C8")
        case .absent: return Color(hex: "#FF8880")
        }
    }

    var icon: String {
        switch self {
        case .awaitingArrival: return "clock.fill"
        case .present: return "checkmark.circle.fill"
        case .checkedOut: return "arrow.right.circle.fill"
        case .absent: return "xmark.circle.fill"
        }
    }
}
