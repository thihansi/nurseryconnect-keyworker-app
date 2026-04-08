//
//  LoadingStateView.swift
//  NurseryConnect
//
//  Purpose: Glass-style loading placeholder for list screens.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-19
//

import SwiftUI

// MARK: - LoadingStateView

/// Centered progress indicator inside a Liquid Glass card.
struct LoadingStateView: View {
    let message: String

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.primaryTeal.opacity(0.15))
                    .frame(width: 72, height: 72)
                    .scaleEffect(pulse ? 1.18 : 1.0)
                    .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
                ProgressView()
                    .tint(Color.primaryTeal)
                    .scaleEffect(1.3)
            }
            Text(message)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .ncGlassCard(radius: 22)
        .onAppear { pulse = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

// MARK: - Preview

#Preview {
    LoadingStateView(message: Strings.ChildList.loadingChildren)
        .padding()
        .background(Color.softBackground)
}
