//
//  IncidentStatusTimelineView.swift
//  NurseryConnect
//
//  Purpose: Renders the incident status progression timeline.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - IncidentStatusTimelineView

/// Displays a fixed progression of incident workflow statuses.
struct IncidentStatusTimelineView: View {
    /// Current incident status.
    let status: IncidentStatus?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Status timeline")
                .font(.headline.weight(.semibold))
            IncidentStatusStepRow(title: "Draft", isComplete: statusRank(status) >= statusRank(.draft))
            IncidentStatusStepRow(title: "Submitted", isComplete: statusRank(status) >= statusRank(.submittedForReview))
            IncidentStatusStepRow(title: "Parent notified", isComplete: statusRank(status) >= statusRank(.parentNotified))
            IncidentStatusStepRow(title: "Acknowledged", isComplete: statusRank(status) >= statusRank(.acknowledged))
        }
        .padding()
        .ncCardStyle()
    }

    /// Maps statuses to a stable ordering for display completeness.
    private func statusRank(_ status: IncidentStatus?) -> Int {
        guard let status else {
            return 0
        }
        switch status {
        case .draft:
            return 1
        case .submittedForReview:
            return 2
        case .parentNotified:
            return 3
        case .acknowledged:
            return 4
        }
    }
}

// MARK: - IncidentStatusStepRow

private struct IncidentStatusStepRow: View {
    let title: String
    let isComplete: Bool

    var body: some View {
        HStack {
            Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isComplete ? Color.successGreen : Color.textSecondary)
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    IncidentStatusTimelineView(status: .submittedForReview)
        .padding()
}

