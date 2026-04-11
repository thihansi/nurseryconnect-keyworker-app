//
//  InfoCardView.swift
//  NurseryConnect
//
//  Purpose: Icon-led summary card for read-only fact blocks.
//  Created by Thihansi Gunawardena on 2026-03-22.
//

import SwiftUI

// MARK: - InfoCardView

/// Horizontal icon + title + body card.
struct InfoCardView: View {
    /// Leading SF Symbol name.
    let title: String
    /// Main copy.
    let content: String
    /// Symbol image name.
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [accentColor.opacity(0.28), accentColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                Circle()
                    .stroke(accentColor.opacity(0.45), lineWidth: 1)
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(accentColor)
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.textPrimary)
                Text(content)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.36), Color.white.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .fill(accentColor.opacity(0.42))
                .frame(width: 4)
                .padding(.vertical, 12)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                .stroke(Color.white.opacity(0.72), lineWidth: 1)
        }
        .ncSoftShadow()
    }

    private var accentColor: Color {
        switch icon {
        case "person.crop.circle":
            return Color(hex: "#8F98FF")
        case "text.alignleft":
            return Color(hex: "#B690FF")
        case "cross.case.fill":
            return Color(hex: "#6DD0FF")
        case "person.3.fill":
            return Color(hex: "#FF8AC6")
        default:
            return .primaryTeal
        }
    }
}

#Preview {
    InfoCardView(title: "Diet", content: "Vegetarian meals only.", icon: "leaf.fill")
        .padding()
        .background(Color.softBackground)
}
