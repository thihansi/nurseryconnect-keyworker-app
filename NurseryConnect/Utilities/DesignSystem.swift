//
//  DesignSystem.swift
//  NurseryConnect
//
//  Purpose: Centralized design tokens and shared UI styling primitives.
//  Created by Thihansi Gunawardena on 2026-04-11.
//

import SwiftUI

enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Radius {
    static let card: CGFloat = 18
    static let button: CGFloat = 14
    static let chip: CGFloat = 100
    static let field: CGFloat = 12
    static let inner: CGFloat = 8
}

enum NCShadow {
    static let cardColor = Color.black.opacity(0.07)
    static let softColor = Color.black.opacity(0.04)
    static let cardRadius: CGFloat = 12
    static let softRadius: CGFloat = 6
}

extension Font {
    static let ncHeadline: Font = .system(.headline, design: .rounded, weight: .bold)
    static let ncSubheadline: Font = .system(.subheadline, design: .rounded, weight: .semibold)
    static let ncBody: Font = .system(.body, design: .default, weight: .regular)
    static let ncCaption: Font = .system(.caption, design: .rounded, weight: .medium)
    static let ncLabel: Font = .system(.caption2, design: .rounded, weight: .semibold)

    private static func system(_ style: Font.TextStyle, design: Font.Design, weight: Font.Weight) -> Font {
        .system(style, design: design, weight: weight)
    }
}

extension View {
    func ncLabelStyle(color: Color = .textTertiary) -> some View {
        font(.ncLabel)
            .foregroundStyle(color)
            .kerning(0.6)
            .textCase(.uppercase)
    }

    func ncCardShadow() -> some View {
        shadow(color: NCShadow.cardColor, radius: NCShadow.cardRadius, x: 0, y: 4)
    }

    func ncSoftShadow() -> some View {
        shadow(color: NCShadow.softColor, radius: NCShadow.softRadius, x: 0, y: 2)
    }
}
