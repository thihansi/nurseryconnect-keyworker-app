//
//  ChildListViewModelTests.swift
//  NurseryConnectTests
//
//  Purpose: Covers child list loading and today-entry counts.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftData
@testable import NurseryConnect
import XCTest

// MARK: - ChildListViewModelTests

/// Unit coverage for `ChildListViewModel`.
@MainActor
final class ChildListViewModelTests: XCTestCase {
    /// Builds an in-memory SwiftData context for isolation.
    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            BodyMapMarker.self,
            AttendanceRecord.self,
            configurations: configuration
        )
        return ModelContext(container)
    }

    /// Ensures refresh returns children sorted by preferred name.
    func testRefreshSortsChildrenByPreferredName() throws {
        let context = try makeContext()
        context.insert(
            Child(
                id: UUID(),
                fullName: "Zed Example",
                preferredName: "Zed",
                dateOfBirth: Date(),
                roomName: "Room",
                profileColorHex: "#2A7F7F",
                allergies: [],
                dietaryNotes: "",
                hasPhotographyConsent: true
            )
        )
        context.insert(
            Child(
                id: UUID(),
                fullName: "Amy Example",
                preferredName: "Amy",
                dateOfBirth: Date(),
                roomName: "Room",
                profileColorHex: "#2A7F7F",
                allergies: [],
                dietaryNotes: "",
                hasPhotographyConsent: true
            )
        )
        try context.save()

        let viewModel = ChildListViewModel()
        viewModel.bind(modelContext: context)

        XCTAssertEqual(viewModel.children.map(\.preferredName), ["Amy", "Zed"])
    }

    /// Confirms today’s entry count only includes rows within the given day boundary.
    func testTodayEntryCountRespectsDayBoundary() throws {
        let context = try makeContext()
        let child = Child(
            id: UUID(),
            fullName: "Test Child",
            preferredName: "Test",
            dateOfBirth: Date(),
            roomName: "Room",
            profileColorHex: "#2A7F7F",
            allergies: [],
            dietaryNotes: "",
            hasPhotographyConsent: true
        )
        context.insert(child)

        let calendar = Calendar(identifier: .gregorian)
        let todayStart = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: todayStart) ?? todayStart

        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: todayStart.addingTimeInterval(60),
                entryTypeRaw: DiaryEntryType.activity.rawValue,
                details: "Today",
                eyfsAreaRaw: nil
            )
        )
        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: yesterday.addingTimeInterval(60),
                entryTypeRaw: DiaryEntryType.activity.rawValue,
                details: "Yesterday",
                eyfsAreaRaw: nil
            )
        )
        try context.save()

        let viewModel = ChildListViewModel()
        viewModel.bind(modelContext: context)

        XCTAssertEqual(viewModel.todayEntryCount(for: child.id, on: todayStart, calendar: calendar), 1)
    }

    /// Ensures checked-in state follows latest arrival/departure event.
    func testIsCheckedInUsesLatestAttendanceEvent() throws {
        let context = try makeContext()
        let child = Child(
            id: UUID(),
            fullName: "Attendance Child",
            preferredName: "Attendance",
            dateOfBirth: Date(),
            roomName: "Room",
            profileColorHex: "#2A7F7F",
            allergies: [],
            dietaryNotes: "",
            hasPhotographyConsent: true
        )
        context.insert(child)
        let now = Date()
        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: now.addingTimeInterval(-900),
                entryTypeRaw: DiaryEntryType.arrival.rawValue,
                details: "Arrived at setting",
                eyfsAreaRaw: nil
            )
        )
        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: now.addingTimeInterval(-300),
                entryTypeRaw: DiaryEntryType.departure.rawValue,
                details: "Collected by parent",
                eyfsAreaRaw: nil
            )
        )
        try context.save()

        let viewModel = ChildListViewModel()
        viewModel.bind(modelContext: context)

        XCTAssertFalse(viewModel.isCheckedIn(for: child.id))
    }

    /// Confirms latest entry in summary is exposed for card content.
    func testLatestEntryReturnsMostRecentDiaryRow() throws {
        let context = try makeContext()
        let child = Child(
            id: UUID(),
            fullName: "Latest Child",
            preferredName: "Latest",
            dateOfBirth: Date(),
            roomName: "Room",
            profileColorHex: "#2A7F7F",
            allergies: [],
            dietaryNotes: "",
            hasPhotographyConsent: true
        )
        context.insert(child)
        let now = Date()
        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: now.addingTimeInterval(-1200),
                entryTypeRaw: DiaryEntryType.activity.rawValue,
                details: "Morning play",
                eyfsAreaRaw: nil
            )
        )
        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: now.addingTimeInterval(-60),
                entryTypeRaw: DiaryEntryType.meal.rawValue,
                details: "Ate lunch",
                eyfsAreaRaw: nil
            )
        )
        try context.save()

        let viewModel = ChildListViewModel()
        viewModel.bind(modelContext: context)

        XCTAssertEqual(viewModel.latestEntry(for: child.id)?.details, "Ate lunch")
    }

    /// Ensures diary rows written after the initial load are reflected after a silent store recompute.
    func testRecomputeAggregatesUpdatesCountsAfterDiaryInsert() throws {
        let context = try makeContext()
        let child = Child(
            id: UUID(),
            fullName: "Sync Child",
            preferredName: "Sync",
            dateOfBirth: Date(),
            roomName: "Room",
            profileColorHex: "#2A7F7F",
            allergies: [],
            dietaryNotes: "",
            hasPhotographyConsent: true
        )
        context.insert(child)
        try context.save()

        let viewModel = ChildListViewModel()
        viewModel.bind(modelContext: context)

        XCTAssertEqual(viewModel.todayEntryCount(for: child.id), 0)

        context.insert(
            DiaryEntry(
                id: UUID(),
                childId: child.id,
                timestamp: Date(),
                entryTypeRaw: DiaryEntryType.activity.rawValue,
                details: "Afternoon play",
                eyfsAreaRaw: nil
            )
        )
        try context.save()

        XCTAssertEqual(viewModel.todayEntryCount(for: child.id), 0)

        viewModel.recomputeAggregatesFromStore()

        XCTAssertEqual(viewModel.todayEntryCount(for: child.id), 1)
        XCTAssertEqual(viewModel.latestEntry(for: child.id)?.details, "Afternoon play")
    }
}

