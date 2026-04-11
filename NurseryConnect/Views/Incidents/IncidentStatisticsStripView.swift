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
    let draft: Int
    let resolved: Int

    var body: some View {
        HStack(spacing: Spacing.sm) {
            chip("Total", icon: "list.bullet.clipboard", count: total, color: .primaryTeal)
            chip("Overdue", icon: "exclamationmark.triangle.fill", count: overdue, color: .alertRed)
            chip("Draft", icon: "hourglass", count: draft, color: .warningAmber)
            chip("Resolved", icon: "checkmark.circle.fill", count: resolved, color: .successGreen)
        }
    }

    private func chip(_ title: String, icon: String, count: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
            Text("\(count)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.ncLabel)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 76)
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(
            Circle()
                .fill(color.opacity(0.12))
        )
        .overlay {
            Circle().stroke(color.opacity(0.3), lineWidth: 1)
        }
        .foregroundStyle(color)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) \(count)")
    }
}
