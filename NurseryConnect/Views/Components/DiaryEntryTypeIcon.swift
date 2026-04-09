//
//  DiaryEntryTypeIcon.swift
//  NurseryConnect
//
//  Purpose: SF Symbol mapping for diary entry categories.
//  Created by Thihansi Gunawardena on 2026-03-22.
//

import SwiftUI

// MARK: - DiaryEntryTypeIcon

/// Renders the symbol for a diary type inside a tinted circle.
struct DiaryEntryTypeIcon: View {
    /// Diary category whose symbol should display.
    let type: DiaryEntryType

    var body: some View {
        Image(systemName: symbolName)
            .font(.headline)
            .foregroundStyle(Color.primaryTeal)
            .padding(10)
            .background(Color.primaryTeal.opacity(0.12))
            .clipShape(Circle())
            .accessibilityHidden(true)
    }

    private var symbolName: String {
        type.iconName
    }
}

#Preview {
    DiaryEntryTypeIcon(type: .meal)
}
