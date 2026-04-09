import SwiftData
@testable import NurseryConnect
import XCTest

@MainActor
final class AttendanceViewModelTests: XCTestCase {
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

    private func makeChild() -> Child {
        Child(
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
    }

    func testAttendanceStatusAwaitingWithNoRecord() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)

        XCTAssertEqual(vm.attendanceStatus(for: child), .awaitingArrival)
    }

    func testAttendanceStatusPresentAfterCheckIn() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        vm.confirmCheckIn(for: child)

        XCTAssertEqual(vm.attendanceStatus(for: child), .present)
    }

    func testAttendanceStatusAbsentWhenMarkedAbsent() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.markAbsent(child: child, reason: "Unwell")
        XCTAssertEqual(vm.attendanceStatus(for: child), .absent)
    }

    func testValidateCheckInReturnsErrorWhenCollectorEmpty() throws {
        let context = try makeContext()
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = " "
        XCTAssertFalse(vm.validateCheckIn().isEmpty)
    }

    func testValidateCheckInReturnsNoErrorWhenCollectorFilled() throws {
        let context = try makeContext()
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "David Johnson"
        XCTAssertTrue(vm.validateCheckIn().isEmpty)
    }

    func testConfirmCheckInCreatesRecordWithCurrentTime() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        let before = Date()
        vm.confirmCheckIn(for: child)
        let after = Date()

        guard let recorded = vm.todayRecord(for: child)?.checkInTime else {
            return XCTFail("Expected check in time")
        }
        XCTAssertGreaterThanOrEqual(recorded, before.addingTimeInterval(-5))
        XCTAssertLessThanOrEqual(recorded, after.addingTimeInterval(5))
    }

    func testConfirmCheckOutSetsCheckOutTime() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        vm.confirmCheckIn(for: child)
        vm.checkOutCollectorName = "David Johnson"
        vm.confirmCheckOut(for: child)

        XCTAssertNotNil(vm.todayRecord(for: child)?.checkOutTime)
    }
}
