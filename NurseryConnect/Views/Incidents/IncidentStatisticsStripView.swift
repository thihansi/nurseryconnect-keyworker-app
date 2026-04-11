//
//  IncidentStatisticsStripView.swift
//  NurseryConnect
//
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

struct IncidentStatisticsStripView: View {
    let total: Int
    let overdue: Int
    let awaitingReview: Int
    let resolved: Int
    var onTapTotal: () -> Void = {}
    var onTapOverdue: () -> Void = {}
    var onTapAwaitingReview: () -> Void = {}
    var onTapResolved: () -> Void = {}

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                StatChip(title: "Total", icon: "list.bullet", count: total, tone: .neutral, action: onTapTotal)
                StatChip(title: "Overdue", icon: "exclamationmark.triangle.fill", count: overdue, tone: .danger, action: onTapOverdue)
                StatChip(title: "Awaiting", icon: "clock.fill", count: awaitingReview, tone: .neutral, action: onTapAwaitingReview)
                StatChip(title: "Resolved", icon: "checkmark.circle.fill", count: resolved, tone: .neutral, action: onTapResolved)
            }
        }
    }
}

private struct StatChip: View {
    enum Tone { case neutral, danger }

    let title: String
    let icon: String
    let count: Int
    let tone: Tone
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text("\(count)")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .contentTransition(.numericText())
                Text(title)
                    .font(.system(.caption, design: .default, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(backgroundColor, in: Capsule())
            .overlay {
                Capsule().stroke(borderColor, lineWidth: 1)
            }
            .foregroundStyle(foregroundColor)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(title) \(count)")
        }
        .buttonStyle(.plain)
    }

    private var foregroundColor: Color {
        tone == .danger ? .alertRed : .textPrimary
    }

    private var backgroundColor: Color {
        tone == .danger ? Color.alertRed.opacity(0.08) : Color.gray.opacity(0.08)
    }

    private var borderColor: Color {
        tone == .danger ? Color.alertRed.opacity(0.28) : Color.gray.opacity(0.25)
    }
}
