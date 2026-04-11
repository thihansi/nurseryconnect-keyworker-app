//
//  IncidentStatusTimelineView.swift
//  NurseryConnect
//
//  Purpose: Renders the incident status progression timeline.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - IncidentStatusTimelineView

/// Displays a fixed progression of incident workflow statuses.
struct IncidentStatusTimelineView: View {
    /// Current incident status.
    let status: IncidentStatus?
    let submittedAt: Date?
    let countersignedAt: Date?
    let parentNotifiedAt: Date?
    let acknowledgedAt: Date?
    @State private var pulse = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Status timeline")
                .font(.ncSubheadline)
            IncidentStatusStepRow(title: "Draft", symbol: "pencil", state: state(for: .draft), timestamp: submittedAt, showConnector: true)
            IncidentStatusStepRow(title: "Submitted", symbol: "paperplane.fill", state: state(for: .submittedForReview), timestamp: submittedAt, showConnector: true)
            IncidentStatusStepRow(title: "Countersigned", symbol: "person.badge.checkmark", state: state(for: .countersigned), timestamp: countersignedAt, showConnector: true)
            IncidentStatusStepRow(title: "Parent notified", symbol: "bell.fill", state: state(for: .parentNotified), timestamp: parentNotifiedAt, showConnector: true)
            IncidentStatusStepRow(title: "Acknowledged", symbol: "checkmark.seal.fill", state: state(for: .acknowledged), timestamp: acknowledgedAt, showConnector: false)
        }
        .padding()
        .ncGlassCard()
        .onAppear { pulse = true }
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
        case .countersigned:
            return 3
        case .parentNotified:
            return 4
        case .acknowledged:
            return 5
        }
    }

    private func state(for target: IncidentStatus) -> IncidentStatusNodeState {
        let current = statusRank(status)
        let targetRank = statusRank(target)
        if current > targetRank { return .completed }
        if current == targetRank { return .current }
        return .pending
    }
}

// MARK: - IncidentStatusStepRow

private struct IncidentStatusStepRow: View {
    let title: String
    let symbol: String
    let state: IncidentStatusNodeState
    let timestamp: Date?
    let showConnector: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(fillColor)
                        .frame(width: 32, height: 32)
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(iconColor)
                }
                if showConnector {
                    connector
                        .frame(width: 2, height: 26)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(state == .current ? .ncSubheadline : .ncBody)
                        .foregroundStyle(Color.textPrimary)
                }
                if let timestamp {
                    Text(timestamp.ncFormattedDateTime())
                        .font(.ncCaption)
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
    }

    @ViewBuilder
    private var connector: some View {
        if state == .pending {
            Rectangle()
                .fill(Color(.systemGray4))
                .mask {
                    Rectangle().stroke(style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                }
        } else {
            Rectangle().fill(Color.primaryTeal.opacity(0.6))
        }
    }

    private var fillColor: Color {
        switch state {
        case .completed, .current: return .primaryTeal
        case .pending: return Color(.systemGray4)
        }
    }

    private var iconColor: Color {
        state == .pending ? .textTertiary : .white
    }
}

private enum IncidentStatusNodeState {
    case completed
    case current
    case pending
}

#Preview {
    IncidentStatusTimelineView(status: .submittedForReview, submittedAt: Date(), countersignedAt: nil, parentNotifiedAt: nil, acknowledgedAt: nil)
        .padding()
}

