//
//  ChildAvatarView.swift
//  NurseryConnect
//
//  Purpose: Circular initials avatar tinted by the child profile colour.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-22
//

import SwiftUI

// MARK: - ChildAvatarView

/// Shows two-letter initials on a coloured disk.
struct ChildAvatarView: View {
    /// Full or preferred name used for initials.
    let name: String
    /// Hex colour string from persistence.
    let colorHex: String

    /// Base diameter at default content size; scales with Dynamic Type.
    @ScaledMetric(wrappedValue: 56, relativeTo: .body) private var diameter: CGFloat

    init(name: String, colorHex: String, size: CGFloat = 56) {
        self.name = name
        self.colorHex = colorHex
        _diameter = ScaledMetric(wrappedValue: size, relativeTo: .body)
    }

    var body: some View {
        Text(name.ncInitials())
            .font(.system(size: diameter * 0.38, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.white)
            .minimumScaleFactor(0.85)
            .frame(width: diameter, height: diameter)
            .background(Color.ncFromProfileHex(colorHex))
            .clipShape(Circle())
            .accessibilityLabel(Text("Avatar for \(name)"))
    }
}

#Preview {
    ChildAvatarView(name: "Thihansi Gunawardena", colorHex: "#FF8AC6", size: 56)
        .padding()
}
