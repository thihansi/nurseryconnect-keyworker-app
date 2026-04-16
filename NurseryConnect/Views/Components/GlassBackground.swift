//
//  GlassBackground.swift
//  NurseryConnect
//
//  Purpose: Reusable liquid-glass background surface and modifier.
//  Created by Codex on 2026-04-12.
//

import SwiftUI

/// Shared frosted glass tokens for floating surfaces and chrome controls.
struct GlassBackground: View {
    var cornerRadius: CGFloat = 22
    var borderOpacity: CGFloat = 0.16
    var outerShadowOpacity: CGFloat = 0.16
    var reflectionOpacity: CGFloat = 0.34

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(reflectionOpacity),
                                Color.white.opacity(0.02)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .blendMode(.screen)
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.42), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: max(10, cornerRadius * 0.7))
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(borderOpacity), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(outerShadowOpacity), radius: 20, x: 0, y: 10)
            .shadow(color: Color.white.opacity(0.12), radius: 8, x: 0, y: -3)
    }
}

/// Adds a premium glass treatment and optional interaction shimmer.
struct GlassBackgroundModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var borderOpacity: CGFloat = 0.16
    var enableShimmer: Bool = false
    var shimmerTrigger: Int = 0

    @Environment(\.colorScheme) private var colorScheme
    @State private var shimmerOffset: CGFloat = -1.2

    func body(content: Content) -> some View {
        content
            .background {
                GlassBackground(
                    cornerRadius: cornerRadius,
                    borderOpacity: colorScheme == .dark ? max(0.10, borderOpacity - 0.03) : borderOpacity,
                    outerShadowOpacity: colorScheme == .dark ? 0.28 : 0.16,
                    reflectionOpacity: colorScheme == .dark ? 0.24 : 0.34
                )
            }
            .overlay {
                if enableShimmer {
                    GeometryReader { proxy in
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .clear,
                                        Color.white.opacity(colorScheme == .dark ? 0.06 : 0.18),
                                        .clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: proxy.size.width * 0.45)
                            .rotationEffect(.degrees(18))
                            .offset(x: shimmerOffset * proxy.size.width)
                            .blendMode(.screen)
                            .clipped()
                            .allowsHitTesting(false)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                }
            }
            .onAppear {
                shimmerOffset = -1.2
            }
            .onChange(of: shimmerTrigger) { _, _ in
                guard enableShimmer else { return }
                shimmerOffset = -1.2
                withAnimation(.easeOut(duration: 0.55)) {
                    shimmerOffset = 1.4
                }
            }
    }
}

extension View {
    func glassBackground(
        cornerRadius: CGFloat = 22,
        borderOpacity: CGFloat = 0.16,
        enableShimmer: Bool = false,
        shimmerTrigger: Int = 0
    ) -> some View {
        modifier(
            GlassBackgroundModifier(
                cornerRadius: cornerRadius,
                borderOpacity: borderOpacity,
                enableShimmer: enableShimmer,
                shimmerTrigger: shimmerTrigger
            )
        )
    }
}
