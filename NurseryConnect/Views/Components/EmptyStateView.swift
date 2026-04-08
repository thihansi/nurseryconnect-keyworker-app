//
//  EmptyStateView.swift
//  NurseryConnect
//
//  Purpose: Liquid Glass empty list placeholder with SF Symbol artwork.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-22
//

import SwiftUI

// MARK: - EmptyStateView

/// Centered empty state with icon disc, title, and supporting message (Liquid Glass).
struct EmptyStateView: View {
    /// Large SF Symbol name.
    let icon: String
    /// Circle tint behind the icon.
    let iconColor: Color
    /// Primary heading.
    let title: String
    /// Supporting copy.
    let message: String
    /// Optional retry control (e.g. after a load failure).
    let retryTitle: String?
    /// Invoked when the retry button is tapped.
    let onRetry: (() -> Void)?

    init(
        icon: String,
        iconColor: Color,
        title: String,
        message: String,
        retryTitle: String? = nil,
        onRetry: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    /// Convenience initializer defaulting the icon tint to primary teal (legacy call sites).
    init(
        icon: String,
        title: String,
        message: String,
        retryTitle: String? = nil,
        onRetry: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.iconColor = Color.primaryTeal
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.14))
                    .frame(width: 72, height: 72)
                Image(systemName: icon)
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(iconColor)
            }
            .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let onRetry {
                Button {
                    onRetry()
                } label: {
                    Text(retryTitle ?? "Try again")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.primaryTeal, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .ncGlassCard(radius: 22)
    }
}

// MARK: - Preview

#Preview {
    EmptyStateView(icon: "tray", title: "No entries yet", message: "Add the first diary note for today.")
        .padding()
        .background(Color.softBackground)
}
