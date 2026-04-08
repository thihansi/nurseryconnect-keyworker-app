//
//  ChildDiaryHeaderView.swift
//  NurseryConnect
//
//  Purpose: Displays the child header panel including allergy and consent signals.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - ChildDiaryHeaderView

/// Header content for `ChildDiaryView` showing key child identifiers and compliance badges.
struct ChildDiaryHeaderView: View {
    let child: Child

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !child.allergies.isEmpty {
                AllergyWarningBanner(allergies: child.allergies)
            }
            if !child.hasPhotographyConsent {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                        .accessibilityHidden(true)
                    Text("No Photography Consent")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(Color.textPrimary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.warningAmber.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius, style: .continuous))
            }
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(child.fullName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("DOB \(child.dateOfBirth.ncFormattedMediumDate())")
                        .font(.subheadline)
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(child.roomName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryTeal)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, LayoutConstants.horizontalPadding)
        .padding(.top, LayoutConstants.verticalPadding)
    }
}

#Preview {
    ChildDiaryHeaderView(
        child: Child(
            id: UUID(),
            fullName: "Thihansi Gunawardena",
            preferredName: "Thihansi",
            dateOfBirth: Date(),
            roomName: "Teddy Bear Room",
            profileColorHex: "#FF8AC6",
            allergies: [],
            dietaryNotes: "Vegetarian diet preferred",
            hasPhotographyConsent: true
        )
    )
    .padding()
}

