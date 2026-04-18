//
//  SeedDataService.swift
//  NurseryConnect
//
//  Purpose: Inserts assignment sample data once per install unless skipped.
//  Created by Thihansi Gunawardena on 2026-03-22.
//

import Foundation
import SwiftData

// MARK: - SeedDataService

/// Populates realistic children, diary rows, and one incident for demos.
enum SeedDataService {
    private typealias SeedCollectorSpec = (name: String, relationship: AttendanceRelationship)
    // MARK: Seed identifiers

    /// Stable id for the first seeded child (sample diary rows attach here).
    static let diarySampleChildId = UUID(uuidString: "E0010000-0000-4000-8000-000000000001")
    /// Stable id for the child used in the sample incident report.
    static let incidentSampleChildId = UUID(uuidString: "E0010000-0000-4000-8000-000000000002")

    /// Number of bundled child profiles.
    static let seededChildCount = 20

    private static func seedChildUUID(ordinal: Int) -> UUID? {
        guard (1...seededChildCount).contains(ordinal) else { return nil }
        return UUID(uuidString: String(format: "E0010000-0000-4000-8000-%012d", ordinal))
    }

    /// Inserts bundled sample rows when the flag is clear and seeding is allowed.
    /// - Parameter modelContext: Active SwiftData context.
    /// - Returns: Nothing; errors are swallowed after rollback attempt.
    @MainActor
    static func seedIfNeeded(modelContext: ModelContext) async {
        let args = ProcessInfo.processInfo.arguments
        if args.contains(LaunchArguments.skipSampleSeed) {
            return
        }
        let existingChildrenDescriptor = FetchDescriptor<Child>()
        let existingChildrenCount = (try? modelContext.fetchCount(existingChildrenDescriptor)) ?? 0
        let hasExistingChildren = existingChildrenCount > 0
        let defaults = UserDefaults.standard
        let specs: [(fullName: String, preferredName: String, dob: DateComponents, roomName: String, hex: String, allergies: [String], dietaryNotes: String, consent: Bool, collectors: [SeedCollectorSpec])] = [
            ("Thihansi Gunawardena", "Thihansi", DateComponents(year: 2022, month: 6, day: 12), "Teddy Bear Room", "#FF8AC6", [], "Vegetarian diet preferred", true, [("Nadeesha Gunawardena", .mother), ("Prasanna Gunawardena", .father), ("Somawathi Gunawardena", .grandparent)]),
            ("Suhansi Sansiluni", "Suhansi", DateComponents(year: 2021, month: 9, day: 3), "Bunny Room", "#5EFFC0", ["Dairy"], "Dairy-free meals required", true, [("Nimali Sansiluni", .mother), ("Chathura Sansiluni", .father), ("Malkanthi Sansiluni", .grandparent)]),
            ("Dinara Dulakshi", "Dinara", DateComponents(year: 2022, month: 1, day: 25), "Panda Room", "#5EFFC0", ["Peanuts"], "Nut-free diet", false, [("Kumari Dulakshi", .mother), ("Dinesh Dulakshi", .father), ("Ranjani Dulakshi", .grandparent)]),
            ("Saneli Neleesa", "Saneli", DateComponents(year: 2021, month: 4, day: 8), "Butterfly Room", "#A898FF", [], "Eats well, no restrictions", true, [("Sandamali Neleesa", .mother), ("Nuwan Neleesa", .father), ("Karunawathi Neleesa", .grandparent)]),
            ("Thedeesha Perera", "Thedeesha", DateComponents(year: 2022, month: 7, day: 19), "Duckling Room", "#FFD740", ["Eggs"], "Egg-free diet", true, [("Harshani Perera", .mother), ("Ruwan Perera", .father), ("Lalitha Perera", .grandparent)]),
            ("Udeesha Fernando", "Udeesha", DateComponents(year: 2021, month: 11, day: 30), "Teddy Bear Room", "#FFA06E", [], "Halal diet", true, [("Dilani Fernando", .mother), ("Ashan Fernando", .father), ("Sunethra Fernando", .grandparent)]),
            ("Sudeesha Wickramasinghe", "Sudeesha", DateComponents(year: 2022, month: 2, day: 14), "Bunny Room", "#5EFFC0", ["Fish"], "Avoid fish products", false, [("Ishani Wickramasinghe", .mother), ("Kusal Wickramasinghe", .father), ("Kusum Wickramasinghe", .grandparent)]),
            ("Nethmi Jayasinghe", "Nethmi", DateComponents(year: 2021, month: 10, day: 5), "Panda Room", "#EEF0FF", [], "Balanced diet", true, [("Tharanga Jayasinghe", .mother), ("Niroshan Jayasinghe", .father), ("Jayanthi Jayasinghe", .grandparent)]),
            ("Kavindi Senanayake", "Kavindi", DateComponents(year: 2022, month: 5, day: 22), "Butterfly Room", "#8B6EFF", ["Gluten"], "Gluten-free meals", true, [("Madhavi Senanayake", .mother), ("Hasitha Senanayake", .father), ("Nanda Senanayake", .grandparent)]),
            ("Methuli Bandara", "Methuli", DateComponents(year: 2021, month: 8, day: 11), "Duckling Room", "#FFE880", [], "No restrictions", true, [("Nirosha Bandara", .mother), ("Dilhara Bandara", .father), ("Mallika Bandara", .grandparent)]),
            ("Chenuli Halgamuge", "Chenuli", DateComponents(year: 2022, month: 3, day: 17), "Teddy Bear Room", "#FFD740", ["Peanuts", "Dairy"], "Nut & dairy-free diet", true, [("Ruvini Halgamuge", .mother), ("Shehan Halgamuge", .father), ("Padmini Halgamuge", .grandparent)]),
            ("Ranahansi Perera", "Ranahansi", DateComponents(year: 2021, month: 12, day: 9), "Bunny Room", "#93FFCF", ["Eggs", "Fish"], "Avoid egg & fish products", true, [("Dilrukshi Perera", .mother), ("Ravindra Perera", .father), ("Kusala Perera", .grandparent)]),
            ("Nelini Akeesa", "Nelini", DateComponents(year: 2022, month: 6, day: 28), "Panda Room", "#C8CFFF", [], "Vegetarian", true, [("Sewwandi Akeesa", .mother), ("Thushara Akeesa", .father), ("Chandra Akeesa", .grandparent)]),
            ("Hesandi Wijesinghe", "Hesandi", DateComponents(year: 2021, month: 2, day: 2), "Butterfly Room", "#C9BFFF", ["Gluten", "Dairy"], "Gluten & dairy-free meals", true, [("Imesha Wijesinghe", .mother), ("Kasun Wijesinghe", .father), ("Kanchana Wijesinghe", .grandparent)]),
            ("Yasandi Kulathunga", "Yasandi", DateComponents(year: 2022, month: 9, day: 21), "Duckling Room", "#FFF3C2", [], "Eats well", true, [("Vindya Kulathunga", .mother), ("Ramesh Kulathunga", .father), ("Somalatha Kulathunga", .grandparent)]),
            ("Dinuki Rathnayake", "Dinuki", DateComponents(year: 2022, month: 4, day: 15), "Teddy Bear Room", "#FF8AC6", ["Soy", "Nuts"], "Soy & nut-free diet", false, [("Dulani Rathnayake", .mother), ("Sampath Rathnayake", .father), ("Rathnawali Rathnayake", .grandparent)]),
            ("Pabasara Ekanayake", "Pabasara", DateComponents(year: 2021, month: 7, day: 6), "Bunny Room", "#5EFFC0", [], "Balanced diet", true, [("Upeksha Ekanayake", .mother), ("Harsha Ekanayake", .father), ("Deepa Ekanayake", .grandparent)]),
            ("Sanduni Madushika", "Sanduni", DateComponents(year: 2022, month: 1, day: 19), "Panda Room", "#E0E4FF", ["Shellfish", "Fish"], "Seafood-free diet", true, [("Nilusha Madushika", .mother), ("Kavinda Madushika", .father), ("Sirimathi Madushika", .grandparent)]),
            ("Imandi Silva", "Imandi", DateComponents(year: 2022, month: 8, day: 27), "Butterfly Room", "#A898FF", ["Eggs"], "Egg-free diet", true, [("Nethmi Silva", .mother), ("Malith Silva", .father), ("Anoma Silva", .grandparent)]),
            ("Tharushi Fernando", "Tharushi", DateComponents(year: 2021, month: 11, day: 10), "Duckling Room", "#FFD740", ["Peanuts", "Gluten"], "Nut & gluten-free meals", true, [("Nadeeka Fernando", .mother), ("Charith Fernando", .father), ("Dhanawathi Fernando", .grandparent)]),
        ]

        guard specs.count == seededChildCount else { return }
        if defaults.bool(forKey: UserDefaultsKeys.hasSeededNurseryConnectData) && hasExistingChildren {
            backfillCollectorsIfNeeded(modelContext: modelContext, specs: specs)
            return
        }
        guard let diaryChildId = diarySampleChildId, let incidentChildId = incidentSampleChildId else {
            return
        }
        let calendar = Calendar.current

        var incidentChildFullName = ""
        for (index, spec) in specs.enumerated() {
            let ordinal = index + 1
            guard let childId = seedChildUUID(ordinal: ordinal) else { continue }
            let dob = calendar.date(from: spec.dob) ?? Date()
            let child = Child(
                id: childId,
                fullName: spec.fullName,
                preferredName: spec.preferredName,
                dateOfBirth: dob,
                roomName: spec.roomName,
                profileColorHex: spec.hex,
                allergies: spec.allergies,
                dietaryNotes: spec.dietaryNotes,
                hasPhotographyConsent: spec.consent
            )
            modelContext.insert(child)
            for collector in spec.collectors {
                modelContext.insert(
                    AuthorisedCollector(
                        id: UUID(),
                        childId: childId,
                        name: collector.name,
                        relationship: collector.relationship.rawValue
                    )
                )
            }
            if childId == incidentChildId {
                incidentChildFullName = spec.fullName
            }
        }

        let now = Date()
        let activityEntry = DiaryEntry(
            id: UUID(),
            childId: diaryChildId,
            timestamp: now,
            entryTypeRaw: DiaryEntryType.activity.rawValue,
            details: "Explored water play and practiced pouring with peers.",
            eyfsAreaRaw: EYFSArea.expressiveArtsDesign.rawValue,
            moodRatingRaw: nil,
            mealSlotRaw: nil,
            mealConsumptionRaw: nil,
            fluidIntakeMl: nil,
            drinkTypeRaw: nil,
            sleepStart: nil,
            sleepEnd: nil,
            nappyTypeRaw: nil,
            milestoneNextSteps: nil
        )
        let mealEntry = DiaryEntry(
            id: UUID(),
            childId: diaryChildId,
            timestamp: now,
            entryTypeRaw: DiaryEntryType.meal.rawValue,
            details: "Lunch: pasta and vegetables. Monitored for allergens.",
            eyfsAreaRaw: nil,
            moodRatingRaw: nil,
            mealSlotRaw: MealSlot.lunch.rawValue,
            mealConsumptionRaw: MealConsumption.most.rawValue,
            fluidIntakeMl: 120,
            drinkTypeRaw: DrinkType.water.rawValue,
            sleepStart: nil,
            sleepEnd: nil,
            nappyTypeRaw: nil,
            milestoneNextSteps: nil
        )
        let incident = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: incidentChildFullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now,
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Garden area",
            incidentDescription: "Minor trip on uneven paving; grazed knee cleaned and plaster applied.",
            immediateActionTaken: "First aid administered, comfort given, play supervised closely afterwards.",
            witnesses: ["Alex Reed"],
            statusRaw: IncidentStatus.submittedForReview.rawValue,
            parentNotifiedAt: nil,
            markers: []
        )
        let submitted = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: "Thihansi Gunawardena",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-45 * 60),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Play area",
            incidentDescription: "Slipped while running.",
            immediateActionTaken: "Ice pack and observation.",
            witnesses: ["Ava Kim"],
            statusRaw: IncidentStatus.submittedForReview.rawValue,
            markers: []
        )
        let countersigned = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: "Suhansi Sansiluni",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-90 * 60),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue,
            incidentLocation: "Entrance",
            incidentDescription: "Door almost closed on fingers.",
            immediateActionTaken: "Door guard checked.",
            witnesses: [],
            statusRaw: IncidentStatus.parentNotified.rawValue,
            parentNotifiedAt: now.addingTimeInterval(-50 * 60),
            countersignedAt: now.addingTimeInterval(-60 * 60),
            countersignerName: "Room Leader (Simulated)"
        )
        let acknowledged = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: "Dinara Dulakshi",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-3 * 60 * 60),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Snack room",
            incidentDescription: "Minor bump to forehead.",
            immediateActionTaken: "Cold compress applied.",
            witnesses: ["Leah White"],
            statusRaw: IncidentStatus.acknowledged.rawValue,
            parentNotifiedAt: now.addingTimeInterval(-2 * 60 * 60),
            countersignedAt: now.addingTimeInterval(-150 * 60),
            countersignerName: "Room Leader (Simulated)",
            acknowledgedAt: now.addingTimeInterval(-80 * 60)
        )
        let overdue = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: "Saneli Neleesa",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-3 * 60 * 60),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Outdoor steps",
            incidentDescription: "Trip on step edge.",
            immediateActionTaken: "Checked and monitored.",
            witnesses: [],
            statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        let serious = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: "Thedeesha Perera",
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-40 * 60),
            incidentCategoryRaw: IncidentCategory.safeguardingConcern.rawValue,
            incidentLocation: "Quiet room",
            incidentDescription: "Disclosure made to staff.",
            immediateActionTaken: "DSL informed immediately.",
            witnesses: ["Emma Rose"],
            statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        modelContext.insert(activityEntry)
        modelContext.insert(mealEntry)
        modelContext.insert(incident)
        modelContext.insert(submitted)
        modelContext.insert(countersigned)
        modelContext.insert(acknowledged)
        modelContext.insert(overdue)
        modelContext.insert(serious)
        do {
            try modelContext.save()
            defaults.set(true, forKey: UserDefaultsKeys.hasSeededNurseryConnectData)
        } catch {
            modelContext.rollback()
        }
    }

    @MainActor
    private static func backfillCollectorsIfNeeded(
        modelContext: ModelContext,
        specs: [(fullName: String, preferredName: String, dob: DateComponents, roomName: String, hex: String, allergies: [String], dietaryNotes: String, consent: Bool, collectors: [SeedCollectorSpec])]
    ) {
        let childDescriptor = FetchDescriptor<Child>()
        let existingChildren = (try? modelContext.fetch(childDescriptor)) ?? []
        guard !existingChildren.isEmpty else { return }

        let collectorDescriptor = FetchDescriptor<AuthorisedCollector>()
        let existingCollectors = (try? modelContext.fetch(collectorDescriptor)) ?? []
        var childIdsWithCollectors = Set(existingCollectors.map(\.childId))
        var didInsert = false

        for (index, spec) in specs.enumerated() {
            guard let seedId = seedChildUUID(ordinal: index + 1) else { continue }
            guard let child = existingChildren.first(where: { $0.id == seedId }) else { continue }
            guard !childIdsWithCollectors.contains(child.id) else { continue }

            for collector in spec.collectors {
                modelContext.insert(
                    AuthorisedCollector(
                        id: UUID(),
                        childId: child.id,
                        name: collector.name,
                        relationship: collector.relationship.rawValue
                    )
                )
            }
            childIdsWithCollectors.insert(child.id)
            didInsert = true
        }

        if didInsert {
            do {
                try modelContext.save()
            } catch {
                modelContext.rollback()
            }
        }
    }

}
