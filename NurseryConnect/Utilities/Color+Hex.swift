//
//  Color+Hex.swift
//  NurseryConnect
//
//  Purpose: Builds SwiftUI colours from stored hex strings for avatars,
//           and exposes a convenience Color(hex:) init for inline literals.
//  Created by Thihansi Gunawardena on 2026-03-20.
//

import SwiftUI
import UIKit

// MARK: - Hex parsing

extension Color {
    /// Parses `#RRGGBB` or `RRGGBB` into a `Color`, falling back to brand teal.
    /// - Parameter hex: Optional hex string from persistence.
    /// - Returns: A displayable colour.
    static func ncFromProfileHex(_ hex: String?) -> Color {
        guard var text = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return .primaryTeal
        }
        if text.hasPrefix("#") {
            text.removeFirst()
        }
        guard text.count == 6, let value = UInt32(text, radix: 16) else {
            return .primaryTeal
        }
        let red   = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8)  & 0xFF) / 255
        let blue  = Double(value         & 0xFF) / 255
        return Color(red: red, green: green, blue: blue)
    }

    /// Convenience initialiser — parses `#RRGGBB` or `RRGGBB` literals.
    /// Useful for inline design-token values not stored in Assets.xcassets.
    /// Falls back to `.clear` on malformed input.
    init(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = UInt32(text, radix: 16) else {
            self = .clear; return
        }
        self.init(
            red:   Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8)  & 0xFF) / 255,
            blue:  Double(value         & 0xFF) / 255
        )
    }

    // MARK: - NurseryConnect design tokens

    static let ncBackgroundBase = Color(hex: "#F3F4FF")
    static let ncBackgroundCanvas = Color(hex: "#EEF0FF")
    static let ncSurface = Color(hex: "#FFFFFF")
    static let ncPrimary = Color(hex: "#A898FF")
    static let ncPrimaryPressed = Color(hex: "#8B6EFF")
    static let ncTextPrimary = Color(hex: "#252A5A")
    static let ncTextSecondary = Color(hex: "#6B74A8")
    static let ncTextTertiary = Color(hex: "#9BA3C8")

    static let ncMealsAccent = Color(hex: "#FFA06E")
    static let ncSleepAccent = Color(hex: "#6DD0FF")
    static let ncActivitiesAccent = Color(hex: "#5EFFC0")
    static let ncMoodAccent = Color(hex: "#FFD740")
    static let ncIncidentsAccent = Color(hex: "#FF8880")
    static let ncDiaryAccent = Color(hex: "#B0BAFF")
    static let ncProfileAccent = Color(hex: "#FF8AC6")

    // MARK: - Semantic surfaces and borders (adaptive)

    static let ncSurfacePrimary = Color(uiColor: .systemBackground)
    static let ncSurfaceSecondary = Color(uiColor: .secondarySystemBackground)
    static let ncSurfaceTertiary = Color(uiColor: .tertiarySystemBackground)

    static let ncBorderSubtle = Color(uiColor: .separator).opacity(0.35)
    static let ncBorderDefault = Color(uiColor: .separator).opacity(0.55)
    static let ncBorderStrong = Color(uiColor: .separator).opacity(0.8)

    // MARK: - Semantic state palette

    static let ncStatusSuccess = Color(hex: "#00A874")
    static let ncStatusSuccessBackground = Color(hex: "#E7FAF2")
    static let ncStatusSuccessBorder = Color(hex: "#B8EDD8")

    static let ncStatusWarning = Color(hex: "#B88400")
    static let ncStatusWarningBackground = Color(hex: "#FFF7E2")
    static let ncStatusWarningBorder = Color(hex: "#F5DC9B")

    static let ncStatusError = Color(hex: "#CB2F2F")
    static let ncStatusErrorBackground = Color(hex: "#FFF1F1")
    static let ncStatusErrorBorder = Color(hex: "#FFB7B3")

    // MARK: - Module icon tints

    static let ncMoodTint = Color(hex: "#C79200")
    static let ncSleepTint = Color(hex: "#259CD9")
    static let ncMealsTint = Color(hex: "#E56B2E")
    static let ncActivitiesTint = Color(hex: "#0A9B70")
}

extension LinearGradient {
    static let ncBrandGradient = LinearGradient(
        colors: [Color(hex: "#FF8AC6"), Color(hex: "#A898FF"), Color(hex: "#6DD0FF")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
