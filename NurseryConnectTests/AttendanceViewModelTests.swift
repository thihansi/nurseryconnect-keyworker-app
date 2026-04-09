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
            hasPhotographyConsent: true,
            authorizedCollectors: ["Sarah Johnson", "David Johnson"]
        )
    }

    func testAttendanceStatusAwaitingWithNoRecord() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)

        XCTAssertEqual(vm.attendanceStatus(for: child), .notCheckedIn)
        XCTAssertTrue(vm.isImplicitlyAbsent(for: child))
    }

    func testAttendanceStatusPresentAfterCheckIn() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        _ = vm.confirmCheckIn(for: child)

        XCTAssertEqual(vm.attendanceStatus(for: child), .checkedIn)
    }

    func testImplicitAbsenceBecomesFalseAfterCheckIn() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        _ = vm.confirmCheckIn(for: child)
        XCTAssertFalse(vm.isImplicitlyAbsent(for: child))
    }

    func testValidateCheckInReturnsErrorWhenCollectorEmpty() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = " "
        XCTAssertFalse(vm.validateCheckIn(for: child).isEmpty)
    }

    func testValidateCheckInReturnsNoErrorWhenCollectorFilled() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "David Johnson"
        XCTAssertTrue(vm.validateCheckIn(for: child).isEmpty)
    }

    func testConfirmCheckInCreatesRecordWithCurrentTime() throws {
        let context = try makeContext()
        let child = makeChild()
        context.insert(child)
        let vm = AttendanceViewModel(modelContext: context)
        vm.checkInCollectorName = "Sarah Johnson"
        let before = Date()
        _ = vm.confirmCheckIn(for: child)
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
        _ = vm.confirmCheckIn(for: child)
        vm.checkOutCollectorName = "David Johnson"
        vm.checkOutCollectorRelationship = "Father"
        _ = vm.confirmCheckOut(for: child)

        XCTAssertNotNil(vm.todayRecord(for: child)?.checkOutTime)
    }
}
