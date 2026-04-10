//
//  View+CardStyle.swift
//  NurseryConnect
//
//  Purpose: Reusable card chrome matching the design system.
//  Created by Thihansi Gunawardena on 2026-03-20.
//

import SwiftUI

// MARK: - CardChrome

extension View {
    /// Applies standard card background, corner radius, and subtle shadow.
    /// - Returns: Modified view.
    func ncCardStyle() -> some View {
        background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
            .shadow(
                color: Color.black.opacity(ShadowConstants.cardOpacity),
                radius: ShadowConstants.cardRadius,
                x: 0,
                y: ShadowConstants.cardYOffset
            )
    }
}

// MARK: - Liquid Glass

extension View {
    /// Liquid Glass panel: ultra-thin material, soft highlight, and bright rim (matches child list cards).
    /// - Parameter radius: Corner radius for the rounded rectangle.
    /// - Returns: Modified view.
    func ncGlassCard(radius: CGFloat = 24) -> some View {
        self
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.26), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .allowsHitTesting(false)
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(0.75), lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}
