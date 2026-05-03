import XCTest
@testable import StudIATask

@MainActor
final class BasicSchedulerTests: XCTestCase {

    private let scheduler = BasicScheduler()


    private func makeDate(daysFromNow days: Double) -> Date {
        Date(timeIntervalSinceNow: days * 86400)
    }

    private func makeTask(
        deadline: Date,
        priority: Int = 2,
        remaining: Int = 60
    ) -> SchedulerTask {
        SchedulerTask(
            id: UUID(),
            title: "Test Task",
            subjectName: "Subject",
            deadline: deadline,
            priority: priority,
            remainingMinutes: remaining
        )
    }

    private func makeSlot(
        startDate: Date = Date(),
        available: Int
    ) -> BasicTimeSlot {
        BasicTimeSlot(id: UUID(), startDate: startDate, availableMinutes: available)
    }


    func testEDFSortByDeadline() {
        let near   = makeTask(deadline: makeDate(daysFromNow: 1))
        let middle = makeTask(deadline: makeDate(daysFromNow: 3))
        let far    = makeTask(deadline: makeDate(daysFromNow: 7))

        let slot = makeSlot(available: 600)
        let sessions = scheduler.generatePlan(tasks: [far, near, middle], slots: [slot])

        XCTAssertEqual(sessions[0].task.deadline, near.deadline,
                       "Task with nearest deadline should be scheduled first")
    }


    func testPriorityTiebreakerSameDeadline() {
        let sharedDeadline = makeDate(daysFromNow: 2)
        let low  = makeTask(deadline: sharedDeadline, priority: 1)
        let high = makeTask(deadline: sharedDeadline, priority: 3)

        let slot = makeSlot(available: 300)
        let sessions = scheduler.generatePlan(tasks: [low, high], slots: [slot])

        XCTAssertFalse(sessions.isEmpty)
        XCTAssertEqual(sessions[0].task.priority, 3,
                       "Higher-priority task should be scheduled first when deadlines tie")
    }


    func testRemainingMinutesTiebreakerSamePriority() {
        let sharedDeadline = makeDate(daysFromNow: 2)
        let shorter = makeTask(deadline: sharedDeadline, priority: 2, remaining: 60)
        let longer  = makeTask(deadline: sharedDeadline, priority: 2, remaining: 120)

        let slot = makeSlot(available: 300)
        let sessions = scheduler.generatePlan(tasks: [shorter, longer], slots: [slot])

        XCTAssertFalse(sessions.isEmpty)
        XCTAssertEqual(sessions[0].task.remainingMinutes, 120,
                       "Task with more remaining minutes should go first when deadline and priority tie")
    }


    func testBasicAssignment() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 90)
        let slot = makeSlot(available: 120)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].durationMinutes, 90)
    }


    func testMaxSessionCap() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 180)
        let slot = makeSlot(available: 240)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertFalse(sessions.isEmpty)
        XCTAssertEqual(sessions[0].durationMinutes, 120,
                       "Session duration must be capped at MAX_SESSION (120 min)")
    }


    func testMinSessionFloor() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 60)
        let slot = makeSlot(available: 20)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertTrue(sessions.isEmpty,
                      "No session should be created when slot is below MIN_SESSION (30 min)")
    }


    func testTaskSpansMultipleSlots() {
        let task  = makeTask(deadline: makeDate(daysFromNow: 5), remaining: 150)
        let base  = Date()
        let slot1 = BasicTimeSlot(id: UUID(), startDate: base, availableMinutes: 90)
        let slot2 = BasicTimeSlot(id: UUID(), startDate: base.addingTimeInterval(3600),
                                  availableMinutes: 90)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot1, slot2])

        XCTAssertEqual(sessions.count, 2, "Task must be split across two slots")
        let total = sessions.reduce(0) { $0 + $1.durationMinutes }
        XCTAssertEqual(total, 150, "Total scheduled minutes must equal task's remainingMinutes")
        XCTAssertEqual(sessions[0].durationMinutes, 90)
        XCTAssertEqual(sessions[1].durationMinutes, 60)
    }


    func testMaxSessionSplitInLargeSlot() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 150)
        let slot = makeSlot(available: 240)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 2)
        XCTAssertEqual(sessions[0].durationMinutes, 120)
        XCTAssertEqual(sessions[1].durationMinutes, 30)
    }


    func testEDFOrderingInOutputWithMultipleTasks() {
        let urgentDeadline = makeDate(daysFromNow: 1)
        let laterDeadline  = makeDate(daysFromNow: 5)

        let urgent = SchedulerTask(id: UUID(), title: "Urgent", subjectName: "A",
                                   deadline: urgentDeadline, priority: 2, remainingMinutes: 60)
        let later  = SchedulerTask(id: UUID(), title: "Later",  subjectName: "B",
                                   deadline: laterDeadline,  priority: 2, remainingMinutes: 60)

        let slot     = makeSlot(available: 300)
        let sessions = scheduler.generatePlan(tasks: [later, urgent], slots: [slot])

        XCTAssertGreaterThanOrEqual(sessions.count, 2)

        let lastUrgentIndex = sessions.lastIndex  { $0.task.deadline == urgentDeadline }!
        let firstLaterIndex = sessions.firstIndex { $0.task.deadline == laterDeadline }!
        XCTAssertLessThan(lastUrgentIndex, firstLaterIndex,
                          "Urgent task sessions must all appear before later task sessions")
    }


    func testEmptyTasksReturnsEmpty() {
        let slot = makeSlot(available: 120)
        XCTAssertEqual(scheduler.generatePlan(tasks: [], slots: [slot]).count, 0)
    }

    func testEmptySlotsReturnsEmpty() {
        let task = makeTask(deadline: makeDate(daysFromNow: 2), remaining: 60)
        XCTAssertEqual(scheduler.generatePlan(tasks: [task], slots: []).count, 0)
    }

    func testBothEmptyReturnsEmpty() {
        XCTAssertEqual(scheduler.generatePlan(tasks: [], slots: []).count, 0)
    }


    func testInsufficientSlotsSchedulesPartially() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 180)
        let slot = makeSlot(available: 60)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].durationMinutes, 60)
    }


    func testZeroRemainingMinutesTaskIsSkipped() {
        let done    = makeTask(deadline: makeDate(daysFromNow: 1), remaining: 0)
        let pending = makeTask(deadline: makeDate(daysFromNow: 2), remaining: 60)

        let slot     = makeSlot(available: 120)
        let sessions = scheduler.generatePlan(tasks: [done, pending], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].task.remainingMinutes, 60)
    }


    func testSessionStartTimesWithinSlot() {
        let slotStart = Date(timeIntervalSinceNow: 3600)
        let task1 = makeTask(deadline: makeDate(daysFromNow: 1), remaining: 30)
        let task2 = makeTask(deadline: makeDate(daysFromNow: 2), remaining: 30)
        let slot  = BasicTimeSlot(id: UUID(), startDate: slotStart, availableMinutes: 60)

        let sessions = scheduler.generatePlan(tasks: [task1, task2], slots: [slot])

        XCTAssertEqual(sessions.count, 2)
        XCTAssertEqual(sessions[0].startDate, slotStart,
                       "First session must start at the beginning of the slot")
        let expectedSecondStart = Calendar.current.date(byAdding: .minute, value: 30, to: slotStart)!
        XCTAssertEqual(sessions[1].startDate, expectedSecondStart,
                       "Second session must start 30 minutes after the first")
    }
}
