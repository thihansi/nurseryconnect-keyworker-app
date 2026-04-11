//
//  IncidentStatisticsStripView.swift
//  NurseryConnect
//
//  Purpose: Premium glassy stat cards using the app's pastel design-token palette.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

// MARK: - IncidentStatisticsStripView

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
            HStack(spacing: 12) {
                // Total — soft slate/lavender
                GlassStatCard(
                    icon: "list.bullet.clipboard",
                    count: total,
                    label: "Total",
                    gradientColors: [Color.ncTextTertiary, Color.ncDiaryAccent],
                    action: onTapTotal
                )
                // Overdue — soft coral (ncIncidentsAccent)
                GlassStatCard(
                    icon: "exclamationmark.octagon.fill",
                    count: overdue,
                    label: "Overdue",
                    gradientColors: [Color.ncIncidentsAccent, Color.ncIncidentsAccent.opacity(0.6)],
                    action: onTapOverdue
                )
                // Awaiting — soft lavender (ncPrimary)
                GlassStatCard(
                    icon: "clock.badge.exclamationmark.fill",
                    count: awaitingReview,
                    label: "Awaiting",
                    gradientColors: [Color.ncPrimary, Color.ncDiaryAccent],
                    action: onTapAwaitingReview
                )
                // Resolved — soft mint/green
                GlassStatCard(
                    icon: "checkmark.seal.fill",
                    count: resolved,
                    label: "Resolved",
                    gradientColors: [Color.ncStatusSuccess, Color.ncActivitiesAccent.opacity(0.8)],
                    action: onTapResolved
                )
            }
            .padding(.vertical, 2)
        }
    }
}

// MARK: - GlassStatCard

private struct GlassStatCard: View {
    let icon: String
    let count: Int
    let label: String
    let gradientColors: [Color]
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                // Icon badge
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                        .shadow(
                            color: gradientColors.first?.opacity(0.30) ?? .clear,
                            radius: 6, x: 0, y: 3
                        )

                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                }

                // Count
                Text("\(count)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ncTextPrimary)
                    .contentTransition(.numericText())

                // Label
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .kerning(0.8)
                    .foregroundStyle(Color.ncTextSecondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(width: 100, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.ncSurfacePrimary.opacity(0.88))
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.ultraThinMaterial)
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.90), gradientColors.first?.opacity(0.18) ?? .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: gradientColors.first?.opacity(0.10) ?? .clear, radius: 10, x: 0, y: 4)
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) \(count)")
        ._onButtonGesture(
            pressing: { isPressing in
                withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                    pressed = isPressing
                }
            },
            perform: {}
        )
    }
}
