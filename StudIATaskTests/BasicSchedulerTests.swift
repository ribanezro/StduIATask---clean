import XCTest
@testable import StudIATask

@MainActor
final class BasicSchedulerTests: XCTestCase {

    private let scheduler = BasicScheduler()

    // MARK: - Helpers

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

    // MARK: - Test 1: EDF ordering by deadline

    func testEDFSortByDeadline() {
        let near   = makeTask(deadline: makeDate(daysFromNow: 1))
        let middle = makeTask(deadline: makeDate(daysFromNow: 3))
        let far    = makeTask(deadline: makeDate(daysFromNow: 7))

        let slot = makeSlot(available: 600)
        let sessions = scheduler.generatePlan(tasks: [far, near, middle], slots: [slot])

        XCTAssertEqual(sessions[0].task.deadline, near.deadline,
                       "Task with nearest deadline should be scheduled first")
    }

    // MARK: - Test 2: Priority tiebreaker (same deadline)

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

    // MARK: - Test 3: RemainingMinutes tiebreaker (same deadline and priority)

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

    // MARK: - Test 4: Basic assignment (1 task, 1 slot, task fits)

    func testBasicAssignment() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 90)
        let slot = makeSlot(available: 120)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].durationMinutes, 90)
    }

    // MARK: - Test 5: MAX_SESSION cap (task > 120 min, single large slot)

    func testMaxSessionCap() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 180)
        let slot = makeSlot(available: 240)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertFalse(sessions.isEmpty)
        XCTAssertEqual(sessions[0].durationMinutes, 120,
                       "Session duration must be capped at MAX_SESSION (120 min)")
    }

    // MARK: - Test 6: MIN_SESSION floor (slot too short)

    func testMinSessionFloor() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 60)
        let slot = makeSlot(available: 20)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertTrue(sessions.isEmpty,
                      "No session should be created when slot is below MIN_SESSION (30 min)")
    }

    // MARK: - Test 7: Task spans multiple slots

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

    // MARK: - Test 7b: MAX_SESSION split within a single large slot

    func testMaxSessionSplitInLargeSlot() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 150)
        let slot = makeSlot(available: 240)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 2)
        XCTAssertEqual(sessions[0].durationMinutes, 120)
        XCTAssertEqual(sessions[1].durationMinutes, 30)
    }

    // MARK: - Test 8: EDF ordering reflected in output with multiple tasks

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

    // MARK: - Test 9: Empty inputs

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

    // MARK: - Test 10: Insufficient slots (partial scheduling)

    func testInsufficientSlotsSchedulesPartially() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 180)
        let slot = makeSlot(available: 60)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].durationMinutes, 60)
    }

    // MARK: - Test 11: Task with remainingMinutes = 0 is skipped

    func testZeroRemainingMinutesTaskIsSkipped() {
        let done    = makeTask(deadline: makeDate(daysFromNow: 1), remaining: 0)
        let pending = makeTask(deadline: makeDate(daysFromNow: 2), remaining: 60)

        let slot     = makeSlot(available: 120)
        let sessions = scheduler.generatePlan(tasks: [done, pending], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].task.remainingMinutes, 60)
    }

    // MARK: - Test 12: Session start times are correctly offset within a slot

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
