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
    @State private var animateCurrent = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                Text("Status timeline")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.textPrimary)
                Spacer()
                Label("Live workflow", systemImage: "sparkles")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, 6)
                    .background(Color.primaryTeal.opacity(0.12), in: Capsule())
                    .foregroundStyle(Color.primaryTeal)
            }

            VStack(alignment: .leading, spacing: Spacing.md) {
                ForEach(Array(statusSteps.enumerated()), id: \.offset) { index, step in
                    IncidentStatusStepRow(
                        title: step.title,
                        symbol: step.symbol,
                        state: state(for: step.status),
                        timestamp: step.timestamp,
                        showConnector: index < statusSteps.count - 1,
                        isAnimatedCurrent: state(for: step.status) == .current && animateCurrent
                    )
                }
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                    .fill(Color.white.opacity(0.28))
            )
        }
        .padding(Spacing.lg)
        .ncGlassCard()
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                animateCurrent = true
            }
        }
    }

    /// Maps statuses to a stable ordering for display completeness.
    private func statusRank(_ status: IncidentStatus?) -> Int {
        guard let status else {
            return 0
        }
        switch status {
        case .draft:
            return 0
        case .submittedForReview:
            return 1
        case .countersigned:
            return 2
        case .parentNotified:
            return 3
        case .acknowledged:
            return 4
        }
    }

    private func state(for target: IncidentStatus) -> IncidentStatusNodeState {
        let current = statusRank(status)
        let targetRank = statusRank(target)
        if current > targetRank { return .completed }
        if current == targetRank { return .current }
        return .pending
    }

    private var statusSteps: [(title: String, symbol: String, status: IncidentStatus, timestamp: Date?)] {
        [
            ("Submitted", "paperplane.fill", .submittedForReview, submittedAt),
            ("Countersigned", "person.badge.checkmark", .countersigned, countersignedAt),
            ("Parent notified", "bell.fill", .parentNotified, parentNotifiedAt),
            ("Acknowledged", "checkmark.seal.fill", .acknowledged, acknowledgedAt)
        ]
    }
}

// MARK: - IncidentStatusStepRow

private struct IncidentStatusStepRow: View {
    let title: String
    let symbol: String
    let state: IncidentStatusNodeState
    let timestamp: Date?
    let showConnector: Bool
    let isAnimatedCurrent: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(fillColor)
                        .frame(width: 34, height: 34)
                        .overlay {
                            Circle()
                                .strokeBorder(borderColor, lineWidth: state == .current ? 2 : 0)
                        }
                        .shadow(color: glowColor, radius: state == .current ? 10 : 0, x: 0, y: 0)
                        .scaleEffect(state == .current && isAnimatedCurrent ? 1.06 : 1.0)
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(iconColor)
                }
                if showConnector {
                    connector
                        .frame(width: 3, height: 36)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Spacing.sm) {
                    Text(title)
                        .font(state == .current ? .ncSubheadline : .ncBody)
                        .foregroundStyle(Color.textPrimary)

                    if state == .current {
                        Text("Current")
                            .font(.system(.caption2, design: .rounded, weight: .semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.primaryTeal.opacity(0.14), in: Capsule())
                            .foregroundStyle(Color.primaryTeal)
                    }
                }
                if let timestamp {
                    Text(timestamp.ncFormattedDateTime())
                        .font(.ncCaption)
                        .foregroundStyle(state == .current ? Color.textSecondary : Color.textTertiary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private var connector: some View {
        if state == .pending {
            Rectangle()
                .fill(Color.textTertiary.opacity(0.35))
                .mask {
                    Rectangle()
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [4, 5]))
                }
        } else {
            LinearGradient(
                colors: [Color.primaryTeal.opacity(0.75), Color.primaryTeal.opacity(0.25)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var fillColor: Color {
        switch state {
        case .completed:
            return .primaryTeal
        case .current:
            return Color(hex: "#8E86FF")
        case .pending:
            return Color(.systemGray5)
        }
    }

    private var iconColor: Color {
        state == .pending ? .textTertiary : .white
    }

    private var borderColor: Color {
        state == .current ? Color.white.opacity(0.9) : .clear
    }

    private var glowColor: Color {
        state == .current ? Color.primaryTeal.opacity(0.45) : .clear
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
        .background(Color.ncBackgroundCanvas)
}

