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
    @State private var selectedChip = "Total"

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                chip("Total", icon: "list.bullet.clipboard", count: total, color: .primaryTeal)
                chip("Overdue", icon: "exclamationmark.triangle.fill", count: overdue, color: .alertRed)
                chip("Draft", icon: "hourglass", count: draft, color: .warningAmber)
                chip("Resolved", icon: "checkmark.circle.fill", count: resolved, color: .successGreen)
            }
        }
    }

    private func chip(_ title: String, icon: String, count: Int, color: Color) -> some View {
        let isActive = selectedChip == title
        return Button {
            selectedChip = title
        } label: {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(count)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                    Text(title)
                        .font(.ncLabel)
                }
            }
            .frame(height: 52)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(color.opacity(isActive ? 0.25 : 0.12))
            .overlay {
                if isActive {
                    Capsule().stroke(color, lineWidth: 1.5)
                }
            }
            .foregroundStyle(color)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
