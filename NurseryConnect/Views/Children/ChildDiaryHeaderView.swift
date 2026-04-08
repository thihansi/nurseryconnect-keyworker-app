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
                Label("No Photo Consent", systemImage: SFSymbolCompat.noPhotoConsent)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.warningAmber)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.warningAmber.opacity(0.14), in: Capsule())
                    .overlay(Capsule().stroke(Color.warningAmber.opacity(0.45), lineWidth: 1))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(Strings.A11y.photographyConsentNotGiven)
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

