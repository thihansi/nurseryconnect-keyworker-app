//
//  ChildProfileTabView.swift
//  NurseryConnect
//
//  Purpose: Profile tab content for child diary with info cards and consent notes.
//  Created by Thihansi Gunawardena on 2026-04-09.
//

import SwiftData
import SwiftUI

// MARK: - ChildProfileTabView

/// Profile tab content shown inside `ChildDiaryView`.
struct ChildProfileTabView: View {
    /// Child profile model.
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @Query private var collectors: [AuthorisedCollector]
    @State private var collectorName = ""
    @State private var collectorRelationship: AttendanceRelationship = .mother
    @State private var collectorCustomRelationship = ""
    @State private var collectorPhoneNumber = ""

    init(child: Child) {
        self.child = child
        let childId = child.id
        _collectors = Query(
            filter: #Predicate { collector in
                collector.childId == childId
            },
            sort: [SortDescriptor(\AuthorisedCollector.name, order: .forward)]
        )
    }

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
            authorisedCollectorsCard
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

    private var authorisedCollectorsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Authorised Collectors", systemImage: "person.2.fill")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)

            if collectors.isEmpty {
                Text("No authorised collectors added yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(collectors) { collector in
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(collector.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.textPrimary)
                            Text(displayRelationship(collector.relationship))
                                .font(.footnote)
                                .foregroundStyle(Color.textSecondary)
                            if let phone = collector.phoneNumber, !phone.isEmpty {
                                Text(phone)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Button(role: .destructive) {
                            removeCollector(collector)
                        } label: {
                            Image(systemName: "trash")
                                .font(.subheadline.weight(.semibold))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(12)
                    .background(Color.primaryTeal.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }

            Divider()

            Text("Add Collector")
                .font(.subheadline.weight(.semibold))

            TextField("Name", text: $collectorName)
                .textInputAutocapitalization(.words)
                .padding(10)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Picker("Relationship", selection: $collectorRelationship) {
                ForEach(AttendanceRelationship.allCases) { relationship in
                    Text(relationship.displayTitle).tag(relationship)
                }
            }
            .pickerStyle(.segmented)

            if collectorRelationship == .other {
                TextField("Custom relationship", text: $collectorCustomRelationship)
                    .textInputAutocapitalization(.words)
                    .padding(10)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            TextField("Phone Number (optional)", text: $collectorPhoneNumber)
                .keyboardType(.phonePad)
                .padding(10)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Button(action: addCollector) {
                Text("Add Authorised Collector")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .foregroundStyle(.white)
                    .background(Color.primaryTeal, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!canAddCollector)
            .opacity(canAddCollector ? 1 : 0.45)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1) }
    }

    private var canAddCollector: Bool {
        !collectorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !collectorRelationshipValue.isEmpty
    }

    private var collectorRelationshipValue: String {
        if collectorRelationship == .other {
            return collectorCustomRelationship.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return collectorRelationship.rawValue
    }

    private func addCollector() {
        guard canAddCollector else { return }
        let phone = collectorPhoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let collector = AuthorisedCollector(
            id: UUID(),
            childId: child.id,
            name: collectorName.trimmingCharacters(in: .whitespacesAndNewlines),
            relationship: collectorRelationshipValue,
            phoneNumber: phone.isEmpty ? nil : phone
        )
        modelContext.insert(collector)
        try? modelContext.save()
        collectorName = ""
        collectorRelationship = .mother
        collectorCustomRelationship = ""
        collectorPhoneNumber = ""
    }

    private func removeCollector(_ collector: AuthorisedCollector) {
        modelContext.delete(collector)
        try? modelContext.save()
    }

    private func displayRelationship(_ raw: String) -> String {
        AttendanceRelationship(rawValue: raw)?.displayTitle ?? raw
    }
}
