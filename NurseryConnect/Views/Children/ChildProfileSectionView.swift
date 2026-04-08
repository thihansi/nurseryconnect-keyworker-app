//
//  ChildProfileSectionView.swift
//  NurseryConnect
//
//  Purpose: Read-only profile section for a child.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - ChildProfileSectionView

/// Read-only profile content for `ChildDiaryView`.
struct ChildProfileSectionView: View {
    let child: Child

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !child.allergies.isEmpty {
                    AllergyWarningBanner(allergies: child.allergies)
                }
                VStack(spacing: 12) {
                    InfoCardView(
                        title: "Preferred name",
                        content: child.preferredName,
                        icon: "person.fill"
                    )
                    InfoCardView(
                        title: "Full name",
                        content: child.fullName,
                        icon: "person.text.rectangle"
                    )
                    InfoCardView(
                        title: "Date of birth",
                        content: child.dateOfBirth.ncFormattedMediumDate(),
                        icon: "calendar"
                    )
                    InfoCardView(
                        title: "Room",
                        content: child.roomName,
                        icon: "house.fill"
                    )
                    InfoCardView(
                        title: "Allergies",
                        content: child.allergies.isEmpty ? "None recorded" : child.allergies.joined(separator: ", "),
                        icon: "exclamationmark.shield.fill"
                    )
                    InfoCardView(
                        title: "Dietary notes",
                        content: child.dietaryNotes,
                        icon: "leaf.fill"
                    )
                }
                .padding(.horizontal, LayoutConstants.horizontalPadding)
                .padding(.bottom, 24)
            }
        }
    }
}

#Preview {
    ChildProfileSectionView(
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

