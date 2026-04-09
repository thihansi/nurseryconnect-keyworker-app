//
//  DiaryEntryType+ViewExtensions.swift
//  NurseryConnect
//
//  Purpose: View-layer presentation helpers for diary entry types.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - DiaryEntryType View Extensions

/// View-specific style metadata for `DiaryEntryType`.
extension DiaryEntryType {
    /// Accent color used in cards and badges.
    var accentColor: Color {
        cardColor
    }

    /// SF Symbol icon name for the entry type.
    var icon: String {
        iconName
    }

    /// Display label used in entry cards.
    var label: String {
        displayTitle
    }
}
