//
//  AllergyChip.swift
//  NurseryConnect
//
//  Purpose: Compact allergy pill used in child profile contexts.
//

import SwiftUI

struct AllergyChip: View {
    let name: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color(red: 190 / 255, green: 26 / 255, blue: 26 / 255))
            Text(name)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color(red: 190 / 255, green: 26 / 255, blue: 26 / 255))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(Color(red: 235 / 255, green: 59 / 255, blue: 59 / 255).opacity(0.14), in: Capsule())
        .overlay {
            Capsule()
                .stroke(Color(red: 224 / 255, green: 45 / 255, blue: 45 / 255).opacity(0.95), lineWidth: 1)
        }
    }
}
