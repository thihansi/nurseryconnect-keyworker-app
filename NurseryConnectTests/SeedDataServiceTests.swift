//
//  SeedDataServiceTests.swift
//  NurseryConnectTests
//
//  Purpose: Ensures bundled seed data is applied exactly once.
//  Author: Thihansi Gunawardena
//  Date: 2026-03-26
//

import SwiftData
@testable import NurseryConnect
import XCTest

// MARK: - SeedDataServiceTests

/// Validates idempotent behaviour of `SeedDataService`.
@MainActor
final class SeedDataServiceTests: XCTestCase {
    /// Resets the global seeding flag before each run.
    override func setUp() async throws {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKeys.hasSeededNurseryConnectData)
    }

    /// Confirms a second seed pass does not duplicate rows.
    func testSeedIfNeededDoesNotDuplicate() async throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            BodyMapMarker.self,
            configurations: configuration
        )
        let context = ModelContext(container)

        await SeedDataService.seedIfNeeded(modelContext: context)
        let firstFetch = try context.fetch(FetchDescriptor<Child>())
        let firstCount = firstFetch.count

        await SeedDataService.seedIfNeeded(modelContext: context)
        let secondFetch = try context.fetch(FetchDescriptor<Child>())
        let secondCount = secondFetch.count

        XCTAssertEqual(firstCount, secondCount)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: UserDefaultsKeys.hasSeededNurseryConnectData))
    }

    /// Verifies the assignment seed contract (names and entity counts).
    func testSeedIfNeededCreatesExpectedSampleRows() async throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            BodyMapMarker.self,
            configurations: configuration
        )
        let context = ModelContext(container)

        await SeedDataService.seedIfNeeded(modelContext: context)

        let children = try context.fetch(FetchDescriptor<Child>())
        XCTAssertEqual(children.count, SeedDataService.seededChildCount)

        let childNames = Set(children.map(\.fullName))
        XCTAssertTrue(childNames.contains("Thihansi Gunawardena"))
        XCTAssertTrue(childNames.contains("Suhansi Sansiluni"))
        XCTAssertTrue(childNames.contains("Tharushi Fernando"))

        let entries = try context.fetch(FetchDescriptor<DiaryEntry>())
        XCTAssertEqual(entries.count, 2)
        XCTAssertTrue(entries.allSatisfy { $0.childId == SeedDataService.diarySampleChildId })

        let incidents = try context.fetch(FetchDescriptor<IncidentReport>())
        XCTAssertEqual(incidents.count, 1)
        XCTAssertEqual(incidents.first?.childName, "Suhansi Sansiluni")
        XCTAssertEqual(incidents.first?.incidentStatus, .submittedForReview)
    }
}
