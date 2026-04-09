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
    /// - Parameter forceWhenStoreEmpty: Seeds when no child rows exist even if
    ///   the user-defaults flag says data was seeded in a previous install/run.
    /// - Returns: Nothing; errors are swallowed after rollback attempt.
    @MainActor
    static func seedIfNeeded(
        modelContext: ModelContext,
        forceWhenStoreEmpty: Bool = false
    ) async {
        let args = ProcessInfo.processInfo.arguments
        if args.contains(LaunchArguments.skipSampleSeed) {
            return
        }
        let defaults = UserDefaults.standard
        let existingChildrenCount: Int = (try? modelContext.fetchCount(FetchDescriptor<Child>())) ?? 0
        let hasExistingData = existingChildrenCount > 0

        // Seed when:
        // 1) normal first launch (flag is false), or
        // 2) data store is empty and caller asked us to repopulate automatically.
        let shouldSkipBecauseAlreadySeeded = defaults.bool(forKey: UserDefaultsKeys.hasSeededNurseryConnectData)
            && !(forceWhenStoreEmpty && !hasExistingData)

        if shouldSkipBecauseAlreadySeeded {
            return
        }
        guard let diaryChildId = diarySampleChildId, let incidentChildId = incidentSampleChildId else {
            return
        }
        let calendar = Calendar.current

        let specs: [(fullName: String, preferredName: String, dob: DateComponents, roomName: String, hex: String, allergies: [String], dietaryNotes: String, consent: Bool, collectors: [String])] = [
            ("Thihansi Gunawardena", "Thihansi", DateComponents(year: 2022, month: 6, day: 12), "Teddy Bear Room", "#FF8AC6", [], "Vegetarian diet preferred", true, ["Sarah Johnson", "David Johnson", "Grandma Patel"]),
            ("Suhansi Sansiluni", "Suhansi", DateComponents(year: 2021, month: 9, day: 3), "Bunny Room", "#5EFFC0", ["Dairy"], "Dairy-free meals required", true, ["Amelia Brown", "Michael Brown", "Auntie Kaur"]),
            ("Dinara Dulakshi", "Dinara", DateComponents(year: 2022, month: 1, day: 25), "Panda Room", "#B0BAFF", ["Peanuts"], "Nut-free diet", false, ["Oliver Smith", "Hannah Smith", "Grandad Ali"]),
            ("Saneli Neleesa", "Saneli", DateComponents(year: 2021, month: 4, day: 8), "Butterfly Room", "#A898FF", [], "Eats well, no restrictions", true, ["Chloe Wilson", "Ben Wilson"]),
            ("Thedeesha Perera", "Thedeesha", DateComponents(year: 2022, month: 7, day: 19), "Duckling Room", "#FFD740", ["Eggs"], "Egg-free diet", true, ["Sophie Taylor", "Liam Taylor", "Grandma Perera"]),
            ("Udeesha Fernando", "Udeesha", DateComponents(year: 2021, month: 11, day: 30), "Teddy Bear Room", "#FFA06E", [], "Halal diet", true, ["Emily Thomas", "Nathan Thomas"]),
            ("Sudeesha Wickramasinghe", "Sudeesha", DateComponents(year: 2022, month: 2, day: 14), "Bunny Room", "#5EFFC0", ["Fish"], "Avoid fish products", false, ["Grace Evans", "Jack Evans", "Uncle Raj"]),
            ("Nethmi Jayasinghe", "Nethmi", DateComponents(year: 2021, month: 10, day: 5), "Panda Room", "#EEF0FF", [], "Balanced diet", true, ["Lucy Harris", "Tom Harris"]),
            ("Kavindi Senanayake", "Kavindi", DateComponents(year: 2022, month: 5, day: 22), "Butterfly Room", "#8B6EFF", ["Gluten"], "Gluten-free meals", true, ["Mia Clark", "Daniel Clark", "Grandma Rose"]),
            ("Methuli Bandara", "Methuli", DateComponents(year: 2021, month: 8, day: 11), "Duckling Room", "#FFE880", [], "No restrictions", true, ["Ella Lewis", "Ryan Lewis"]),
            ("Chenuli Halgamuge", "Chenuli", DateComponents(year: 2022, month: 3, day: 17), "Teddy Bear Room", "#FFB3DC", ["Peanuts", "Dairy"], "Nut & dairy-free diet", true, ["Ava Walker", "Noah Walker", "Grandad Khan"]),
            ("Ranahansi Perera", "Ranahansi", DateComponents(year: 2021, month: 12, day: 9), "Bunny Room", "#93FFCF", ["Eggs", "Fish"], "Avoid egg & fish products", true, ["Isla Hall", "Adam Hall"]),
            ("Nelini Akeesa", "Nelini", DateComponents(year: 2022, month: 6, day: 28), "Panda Room", "#C8CFFF", [], "Vegetarian", true, ["Ruby Allen", "Chris Allen", "Auntie Nisha"]),
            ("Hesandi Wijesinghe", "Hesandi", DateComponents(year: 2021, month: 2, day: 2), "Butterfly Room", "#C9BFFF", ["Gluten", "Dairy"], "Gluten & dairy-free meals", true, ["Evie Young", "Sam Young"]),
            ("Yasandi Kulathunga", "Yasandi", DateComponents(year: 2022, month: 9, day: 21), "Duckling Room", "#FFF3C2", [], "Eats well", true, ["Freya King", "Luke King", "Grandma Silva"]),
            ("Dinuki Rathnayake", "Dinuki", DateComponents(year: 2022, month: 4, day: 15), "Teddy Bear Room", "#FF8AC6", ["Soy", "Nuts"], "Soy & nut-free diet", false, ["Lily Wright", "Harry Wright"]),
            ("Pabasara Ekanayake", "Pabasara", DateComponents(year: 2021, month: 7, day: 6), "Bunny Room", "#5EFFC0", [], "Balanced diet", true, ["Sienna Green", "Joe Green", "Uncle Kamal"]),
            ("Sanduni Madushika", "Sanduni", DateComponents(year: 2022, month: 1, day: 19), "Panda Room", "#E0E4FF", ["Shellfish", "Fish"], "Seafood-free diet", true, ["Molly Baker", "Ethan Baker"]),
            ("Imandi Silva", "Imandi", DateComponents(year: 2022, month: 8, day: 27), "Butterfly Room", "#A898FF", ["Eggs"], "Egg-free diet", true, ["Rosie Collins", "Jacob Collins", "Grandad Patel"]),
            ("Tharushi Fernando", "Tharushi", DateComponents(year: 2021, month: 11, day: 10), "Duckling Room", "#FFD740", ["Peanuts", "Gluten"], "Nut & gluten-free meals", true, ["Poppy Scott", "Alfie Scott"]),
        ]

        guard specs.count == seededChildCount else { return }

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
                hasPhotographyConsent: spec.consent,
                authorizedCollectors: spec.collectors
            )
            modelContext.insert(child)
            if childId == incidentChildId {
                incidentChildFullName = spec.fullName
            }
        }

        let now = Date()
        let today = calendar.startOfDay(for: now)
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
        let extraEntries: [DiaryEntry] = [
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 8), entryTypeRaw: DiaryEntryType.meal.rawValue, details: "Breakfast porridge", mealSlotRaw: MealSlot.breakfast.rawValue, mealConsumptionRaw: MealConsumption.all.rawValue, fluidIntakeMl: 90, drinkTypeRaw: DrinkType.water.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 6), entryTypeRaw: DiaryEntryType.nappy.rawValue, details: "Wet nappy", nappyTypeRaw: NappyChangeType.wet.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 5.5), entryTypeRaw: DiaryEntryType.activity.rawValue, details: "Group storytelling", eyfsAreaRaw: EYFSArea.communicationLanguage.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 4.5), entryTypeRaw: DiaryEntryType.sleep.rawValue, details: "Afternoon nap", sleepStart: now.addingTimeInterval(-60 * 60 * 5), sleepEnd: now.addingTimeInterval(-60 * 60 * 4)),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 3.5), entryTypeRaw: DiaryEntryType.meal.rawValue, details: "Afternoon snack", mealSlotRaw: MealSlot.afternoonSnack.rawValue, mealConsumptionRaw: MealConsumption.most.rawValue, fluidIntakeMl: 70, drinkTypeRaw: DrinkType.milk.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 2.5), entryTypeRaw: DiaryEntryType.wellbeing.rawValue, details: "Child settled well on arrival and engaged with peers.", moodRatingRaw: MoodRating.happy.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 2), entryTypeRaw: DiaryEntryType.nappy.rawValue, details: "Dry check", nappyTypeRaw: NappyChangeType.none.rawValue),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60 * 1.5), entryTypeRaw: DiaryEntryType.milestone.rawValue, details: "Counted to ten with support.", eyfsAreaRaw: EYFSArea.mathematics.rawValue, milestoneNextSteps: "Practice number songs daily."),
            DiaryEntry(id: UUID(), childId: diaryChildId, timestamp: now.addingTimeInterval(-60 * 60), entryTypeRaw: DiaryEntryType.meal.rawValue, details: "Lunch sandwich and fruit.", mealSlotRaw: MealSlot.lunch.rawValue, mealConsumptionRaw: MealConsumption.little.rawValue, fluidIntakeMl: 110, drinkTypeRaw: DrinkType.water.rawValue)
        ]
        let parentNotifiedIncident = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: incidentChildFullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-(3 * 60 * 60)),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue,
            incidentLocation: "Main hall",
            incidentDescription: "Child slipped near water tray.",
            immediateActionTaken: "Area dried and cones placed.",
            witnesses: ["Jamie Cole"],
            statusRaw: IncidentStatus.parentNotified.rawValue,
            parentNotifiedAt: nil,
            markers: []
        )
        let acknowledgedIncident = IncidentReport(
            id: UUID(),
            childId: incidentChildId,
            childName: incidentChildFullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: now.addingTimeInterval(-(6 * 60 * 60)),
            incidentCategoryRaw: IncidentCategory.accidentFirstAid.rawValue,
            incidentLocation: "Garden",
            incidentDescription: "Minor bump while running.",
            immediateActionTaken: "Cold compress and monitoring.",
            witnesses: ["Alex Reed"],
            statusRaw: IncidentStatus.acknowledged.rawValue,
            parentNotifiedAt: now.addingTimeInterval(-(5 * 60 * 60)),
            markers: []
        )
        modelContext.insert(activityEntry)
        modelContext.insert(mealEntry)
        modelContext.insert(incident)
        extraEntries.forEach { modelContext.insert($0) }
        modelContext.insert(parentNotifiedIncident)
        modelContext.insert(acknowledgedIncident)
        for ordinal in 1...seededChildCount {
            guard let childId = seedChildUUID(ordinal: ordinal) else { continue }
            if ordinal <= 10 {
                let record = AttendanceRecord(childId: childId, date: today)
                record.checkInTime = calendar.date(bySettingHour: 8 + (ordinal % 2), minute: (ordinal * 7) % 60, second: 0, of: today)
                record.droppedOffBy = specs[ordinal - 1].collectors.first ?? "Parent"
                modelContext.insert(record)
            } else if ordinal <= 13 {
                let record = AttendanceRecord(childId: childId, date: today)
                record.isAbsent = true
                record.absenceReason = "Parent called nursery"
                modelContext.insert(record)
            }
        }
        do {
            try modelContext.save()
            defaults.set(true, forKey: UserDefaultsKeys.hasSeededNurseryConnectData)
        } catch {
            modelContext.rollback()
        }
    }
}
