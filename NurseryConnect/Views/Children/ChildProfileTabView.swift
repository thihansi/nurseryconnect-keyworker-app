//
//  ChildProfileTabView.swift
//  NurseryConnect
//
//  Purpose: Profile tab content for child diary with info cards and consent notes.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftUI

// MARK: - ChildProfileTabView

/// Profile tab content shown inside `ChildDiaryView`.
struct ChildProfileTabView: View {
    /// Child profile model.
    let child: Child

    /// Body content.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            InfoCardView(title: "Full Name", content: child.fullName, icon: "person.text.rectangle")
            InfoCardView(title: "Preferred Name", content: child.preferredName, icon: "person.fill")
            InfoCardView(title: "Date of Birth", content: child.dateOfBirth.formatted(.dateTime.day().month().year()), icon: "calendar")
            InfoCardView(title: "Room", content: child.roomName, icon: "house.fill")
            AllergyWarningBanner(allergies: child.allergies)
            if !child.dietaryNotes.isEmpty {
                InfoCardView(title: "Dietary Notes", content: child.dietaryNotes, icon: "leaf.fill")
            }
            photographyConsentCard
        }
    }

    /// Consent status card.
    private var photographyConsentCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Photography Consent")
                .font(.headline.weight(.semibold))
            Text(child.hasPhotographyConsent ? "✓ Consent Given" : "✗ No Photography Consent")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(child.hasPhotographyConsent ? Color.green : Color.red)
            if !child.hasPhotographyConsent {
                Text("Parents have not provided photography consent for this child.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1) }
    }
}
