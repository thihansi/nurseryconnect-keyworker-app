//
//  StatusBadgeView.swift
//  NurseryConnect
//
//  Purpose: Compact pill showing incident workflow status.
//  Created by Thihansi Gunawardena on 2026-03-24.
//

import SwiftUI

// MARK: - StatusBadgeView

/// Colour-coded incident status chip.
struct StatusBadgeView: View {
    /// Status to render.
    let status: IncidentStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: statusIcon)
                .font(.system(size: 9, weight: .bold))
            Text(status.displayTitle)
                .font(.ncLabel)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(backgroundColor)
        .foregroundStyle(Color.white)
        .clipShape(Capsule())
        .accessibilityLabel(Text("Status \(status.displayTitle)"))
    }

    private var backgroundColor: Color {
        switch status {
        case .draft:
            return .gray
        case .submittedForReview:
            return .blue
        case .countersigned:
            return .primaryTeal
        case .parentNotified:
            return .primaryTeal
        case .acknowledged:
            return .successGreen
        }
    }

    private var statusIcon: String {
        switch status {
        case .draft: return "doc.text"
        case .submittedForReview: return "paperplane.fill"
        case .countersigned: return "person.badge.checkmark"
        case .parentNotified: return "bell.fill"
        case .acknowledged: return "checkmark.seal.fill"
        }
    }
}

#Preview {
    VStack {
        StatusBadgeView(status: .draft)
        StatusBadgeView(status: .submittedForReview)
    }
}
