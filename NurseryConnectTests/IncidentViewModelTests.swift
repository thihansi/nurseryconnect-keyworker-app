//
//  IncidentViewModelTests.swift
//  NurseryConnectTests
//
//  Purpose: Covers incident wizard validation and persistence rules.
//  Created by Thihansi Gunawardena on 2026-03-26.
//

import SwiftData
@testable import NurseryConnect
import XCTest

// MARK: - IncidentViewModelTests

/// Unit coverage for `IncidentViewModel`.
@MainActor
final class IncidentViewModelTests: XCTestCase {
    /// Creates an in-memory model stack with one child for lookups.
    /// - Returns: Context and inserted child.
    private func makeContextWithChild() throws -> (ModelContext, Child) {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Child.self,
            DiaryEntry.self,
            IncidentReport.self,
            BodyMapMarker.self,
            configurations: configuration
        )
        let context = ModelContext(container)
        let child = Child(
            id: UUID(),
            fullName: "Casey Example",
            preferredName: "Casey",
            dateOfBirth: Date(),
            roomName: "Room",
            profileColorHex: "#2A7F7F",
            allergies: [],
            dietaryNotes: "",
            hasPhotographyConsent: true
        )
        context.insert(child)
        try context.save()
        return (context, child)
    }

    /// Verifies required-field validation catches missing copy.
    func testValidateRequiredFields() throws {
        let (context, _) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        viewModel.resetWizard()

        let issues = viewModel.validateRequiredFields()
        XCTAssertFalse(issues.isEmpty)
    }

    /// Confirms submission succeeds when all required wizard fields are filled.
    func testSubmitReportPersistsSubmittedStatus() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        viewModel.resetWizard()
        viewModel.selectedChildId = child.id
        viewModel.selectedCategory = .nearMiss
        viewModel.incidentLocation = "Playground"
        viewModel.incidentDescription = "Loose bolt spotted on gate."
        viewModel.immediateActionTaken = "Area cordoned and manager informed."

        XCTAssertTrue(viewModel.validateRequiredFields().isEmpty)
        XCTAssertTrue(viewModel.submitReport())
        XCTAssertEqual(viewModel.incidents.count, 1)
        XCTAssertEqual(viewModel.incidents.first?.incidentStatus, .submittedForReview)
    }

    func testPendingBadgeCount_onlyCountsUnresolvedStatuses() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let submitted = IncidentReport(
            id: UUID(), childId: child.id, childName: child.fullName, keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue, incidentLocation: "Room",
            incidentDescription: "A", immediateActionTaken: "B", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        let acknowledged = IncidentReport(
            id: UUID(), childId: child.id, childName: child.fullName, keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue, incidentLocation: "Room",
            incidentDescription: "A", immediateActionTaken: "B", witnesses: [], statusRaw: IncidentStatus.acknowledged.rawValue
        )
        context.insert(submitted)
        context.insert(acknowledged)
        try context.save()
        viewModel.refresh()

        XCTAssertEqual(viewModel.pendingBadgeCount(), 1)
    }

    /// Simulates the detail action which marks parent notification and updates status.
    func testMarkParentNotifiedTransitionsStatus() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(),
            childId: child.id,
            childName: child.fullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue,
            incidentLocation: "Room",
            incidentDescription: "Test",
            immediateActionTaken: "Test",
            witnesses: [],
            statusRaw: IncidentStatus.countersigned.rawValue
        )
        context.insert(report)
        try context.save()
        viewModel.refresh()

        XCTAssertTrue(viewModel.markParentNotified(report: report))
        XCTAssertEqual(report.incidentStatus, .parentNotified)
        XCTAssertNotNil(report.parentNotifiedAt)
    }

    /// Ensures export output includes essential incident fields.
    func testExportSummaryIncludesKeyFields() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(),
            childId: child.id,
            childName: child.fullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue,
            incidentLocation: "Playground",
            incidentDescription: "Loose item spotted",
            immediateActionTaken: "Removed hazard",
            witnesses: ["Witness A"],
            statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        context.insert(report)
        try context.save()

        let summary = viewModel.exportSummary(for: report)
        XCTAssertTrue(summary.contains("Incident report"))
        XCTAssertTrue(summary.contains(child.fullName))
        XCTAssertTrue(summary.contains("Playground"))
        XCTAssertTrue(summary.contains("Loose item spotted"))
        XCTAssertTrue(summary.contains("Removed hazard"))
        XCTAssertTrue(summary.contains("Witness A"))
    }

    func test_acknowledgeReport_setsStatusAndTimestamp() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(),
            childId: child.id,
            childName: child.fullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue,
            incidentLocation: "Hall",
            incidentDescription: "Test",
            immediateActionTaken: "Test",
            witnesses: [],
            statusRaw: IncidentStatus.parentNotified.rawValue,
            parentNotifiedAt: Date()
        )
        context.insert(report)
        try context.save()

        XCTAssertTrue(viewModel.acknowledgeReport(report: report))
        XCTAssertEqual(report.incidentStatus, .acknowledged)
        XCTAssertNotNil(report.acknowledgedAt)
    }

    func test_countersignReport_setsCountersignedFields() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(),
            childId: child.id,
            childName: child.fullName,
            keyworkerName: AppConstants.currentKeyworkerName,
            reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue,
            incidentLocation: "Hall",
            incidentDescription: "Test",
            immediateActionTaken: "Test",
            witnesses: [],
            statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        context.insert(report)
        try context.save()

        XCTAssertTrue(viewModel.countersignReport(report: report))
        XCTAssertEqual(report.incidentStatus, .countersigned)
        XCTAssertEqual(report.countersignerName, "Room Leader (Simulated)")
        XCTAssertNotNil(report.countersignedAt)
    }

    func test_complianceOverdue_whenReportedAtIsOld() throws {
        let oldDate = Date().addingTimeInterval(-3 * 60 * 60)
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: oldDate,
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        XCTAssertTrue(report.isParentNotificationOverdue)
    }

    func test_complianceNotOverdue_whenJustReported() throws {
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.accidentMinor.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        XCTAssertFalse(report.isParentNotificationOverdue)
    }

    func test_ofstedEscalationRequired_forSafeguardingCategory() throws {
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.safeguardingConcern.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        XCTAssertTrue(report.requiresOfstedEscalation)
    }

    func test_ofstedEscalationNotRequired_forNearMiss() throws {
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        XCTAssertFalse(report.requiresOfstedEscalation)
    }

    func test_pdfGeneration_producesNonEmptyData() throws {
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        let data = IncidentPDFGenerator.generate(report: report)
        XCTAssertFalse(data.isEmpty)
    }

    func test_markParentNotified_failsFromSubmittedStatus() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(), childId: child.id, childName: child.fullName, keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        context.insert(report)
        try context.save()

        XCTAssertFalse(viewModel.markParentNotified(report: report))
        XCTAssertEqual(report.incidentStatus, .submittedForReview)
    }

    func test_acknowledge_failsWhenNotParentNotified() throws {
        let (context, child) = try makeContextWithChild()
        let viewModel = IncidentViewModel()
        viewModel.bind(modelContext: context)
        let report = IncidentReport(
            id: UUID(), childId: child.id, childName: child.fullName, keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.countersigned.rawValue
        )
        context.insert(report)
        try context.save()

        XCTAssertFalse(viewModel.acknowledgeReport(report: report))
        XCTAssertEqual(report.incidentStatus, .countersigned)
    }

    func test_pdfGeneration_containsCoreHeadings() throws {
        let report = IncidentReport(
            id: UUID(), childId: UUID(), childName: "A", keyworkerName: "K", reportedAt: Date(),
            incidentCategoryRaw: IncidentCategory.nearMiss.rawValue, incidentLocation: "Room",
            incidentDescription: "D", immediateActionTaken: "I", witnesses: [], statusRaw: IncidentStatus.submittedForReview.rawValue
        )
        let data = IncidentPDFGenerator.generate(report: report)
        let text = String(data: data, encoding: .isoLatin1) ?? ""
        XCTAssertTrue(text.contains("INCIDENT / ACCIDENT REPORT"))
        XCTAssertTrue(text.contains("LEGAL COMPLIANCE NOTICE"))
    }
}
