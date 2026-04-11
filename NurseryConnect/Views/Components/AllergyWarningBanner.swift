//
//  AllergyWarningBanner.swift
//  NurseryConnect
//
//  Purpose: High-visibility allergy alert strip for child-facing screens.
//  Created by Thihansi Gunawardena on 2026-03-25.
//

import SwiftUI

// MARK: - AllergyWarningBanner

/// Red banner listing allergens for safeguarding visibility.
struct AllergyWarningBanner: View {
    /// Allergen phrases to display; hidden when empty.
    let allergies: [String]

    var body: some View {
        if allergies.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: "#FFDCDC"))
                    .frame(width: 28, height: 28)
                    .overlay {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color(hex: "#FF3B30"))
                            .accessibilityHidden(true)
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Allergy alert")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(hex: "#FF3B30"))
                        .textCase(.uppercase)
                        .tracking(1.2)
                    Text(allergies.joined(separator: ", "))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(hex: "#D70015"))
                        .lineLimit(2)
                        .truncationMode(.tail)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(hex: "#FFF1F1"))
            .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous)
                    .stroke(Color(hex: "#FF8A85").opacity(0.9), lineWidth: 1.2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("Allergies: \(allergies.joined(separator: ", "))"))
        }

    }
}

#Preview {
    AllergyWarningBanner(allergies: ["Peanuts", "Tree Nuts"])
        .padding()
}
