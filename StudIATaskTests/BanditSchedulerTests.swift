import XCTest
@testable import StudIATask

final class BanditSchedulerTests: XCTestCase {

    private let scheduler = BanditScheduler()

    override func setUp() {
        super.setUp()
        BanditState.reset()
    }

    override func tearDown() {
        BanditState.reset()
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeDate(daysFromNow days: Double, hour: Int = 12) -> Date {
        let base = Date(timeIntervalSinceNow: days * 86400)
        return Calendar.current.date(bySetting: .hour, value: hour, of: base) ?? base
    }

    private func makeTask(
        subjectName: String = "Math",
        deadline: Date,
        priority: Int = 2,
        remaining: Int = 60
    ) -> SchedulerTask {
        SchedulerTask(
            id: UUID(),
            title: "Task",
            subjectName: subjectName,
            deadline: deadline,
            priority: priority,
            remainingMinutes: remaining
        )
    }

    private func makeSlot(startDate: Date, minutes: Int) -> BasicTimeSlot {
        BasicTimeSlot(id: UUID(), startDate: startDate, availableMinutes: minutes)
    }

    // MARK: - Test 1: Empty inputs

    func testEmptyTasksReturnsEmpty() {
        let slot = makeSlot(startDate: Date(), minutes: 120)
        XCTAssertTrue(scheduler.generatePlan(tasks: [], slots: [slot]).isEmpty)
    }

    func testEmptySlotsReturnsEmpty() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3))
        XCTAssertTrue(scheduler.generatePlan(tasks: [task], slots: []).isEmpty)
    }

    // MARK: - Test 2: Single task fits in slot

    func testSingleTaskSingleSlot() {
        let task = makeTask(deadline: makeDate(daysFromNow: 7), remaining: 60)
        let slot = makeSlot(startDate: makeDate(daysFromNow: 1, hour: 9), minutes: 120)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertFalse(sessions.isEmpty, "Should produce at least one session")
        XCTAssertEqual(sessions[0].durationMinutes, 60)
    }

    // MARK: - Test 3: MIN_SESSION floor — slot below 30 min is skipped

    func testSlotBelowMinSessionIsSkipped() {
        let task = makeTask(deadline: makeDate(daysFromNow: 3), remaining: 60)
        let slot = makeSlot(startDate: Date(), minutes: 20)

        XCTAssertTrue(scheduler.generatePlan(tasks: [task], slots: [slot]).isEmpty,
                      "Slot below MIN_SESSION (30 min) must be skipped")
    }

    // MARK: - Test 4: MAX_SESSION cap — no single session exceeds 120 min

    func testMaxSessionCap() {
        let task = makeTask(deadline: makeDate(daysFromNow: 7), remaining: 180)
        let slot = makeSlot(startDate: makeDate(daysFromNow: 1, hour: 9), minutes: 240)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        for session in sessions {
            XCTAssertLessThanOrEqual(session.durationMinutes, 120,
                                     "No session must exceed MAX_SESSION (120 min)")
        }
    }

    // MARK: - Test 5: Daily cap is respected

    func testDailyCapIsRespected() {
        let today = Calendar.current.startOfDay(for: Date())
        let tasks = (0..<8).map {
            makeTask(subjectName: "Sub\($0)", deadline: makeDate(daysFromNow: 14), remaining: 60)
        }
        let slots = (8..<16).map { hour -> BasicTimeSlot in
            let start = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: today)!
            return makeSlot(startDate: start, minutes: 60)
        }

        let sessions = scheduler.generatePlan(tasks: tasks, slots: slots, maxDailyLoadMinutes: 180)
        let total    = sessions.reduce(0) { $0 + $1.durationMinutes }

        XCTAssertLessThanOrEqual(total, 180,
                                  "Total minutes must not exceed maxDailyLoadMinutes (180); got \(total)")
    }

    // MARK: - Test 6: Session start time is correctly offset within slot

    func testSessionStartTimeWithinSlot() {
        let slotStart = makeDate(daysFromNow: 1, hour: 10)
        let task = makeTask(deadline: makeDate(daysFromNow: 7), remaining: 60)
        let slot = makeSlot(startDate: slotStart, minutes: 60)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions[0].startDate, slotStart,
                       "First session must start at slot.startDate")
    }

    // MARK: - Test 7: Unexplored arm gets UCB1 = ∞ and is always picked first

    func testNewSubjectExploredBeforeKnown() {
        let deadline = makeDate(daysFromNow: 7)
        let knownTask = makeTask(subjectName: "Known", deadline: deadline)
        let newTask   = makeTask(subjectName: "New",   deadline: deadline)

        var state = BanditState()
        let key = "Known\u{0}5" // hour 10 → bucket 5
        state.n[key] = 3
        state.Q[key] = 0.8
        state.N      = 3
        state.save()

        let slotStart = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date())!
        let slot = makeSlot(startDate: slotStart, minutes: 60)

        let sessions = scheduler.generatePlan(tasks: [knownTask, newTask], slots: [slot])

        XCTAssertFalse(sessions.isEmpty)
        XCTAssertEqual(sessions[0].task.subjectName, "New",
                       "Unexplored arm must be selected first (UCB1 = ∞)")
    }

    // MARK: - Test 8: updateReward increases Q after completed session

    func testUpdateRewardCompletedIncreasesQ() {
        var state = BanditState()
        let key = "Biology\u{0}4" // hour 8 → bucket 4
        state.Q[key] = 0.5
        state.n[key] = 1
        state.N      = 1
        state.save()

        scheduler.updateReward(subjectName: "Biology", hour: 8, wasCompleted: true)

        let after = BanditState.load()
        XCTAssertGreaterThan(after.Q[key] ?? 0, 0.5,
                             "Q must increase after a completed session (reward = 1.0)")
    }

    // MARK: - Test 9: updateReward decreases Q after skipped session

    func testUpdateRewardSkippedDecreasesQ() {
        var state = BanditState()
        let key = "Chemistry\u{0}6" // hour 12 → bucket 6
        state.Q[key] = 0.9
        state.n[key] = 5
        state.N      = 5
        state.save()

        scheduler.updateReward(subjectName: "Chemistry", hour: 12, wasCompleted: false)

        let after = BanditState.load()
        XCTAssertLessThan(after.Q[key] ?? 1, 0.9,
                          "Q must decrease after a skipped session (reward = 0.0)")
    }

    // MARK: - Test 10: Task past the 2h-before-deadline cutoff is not scheduled

    func testTaskPastCutoffIsNotScheduled() {
        let deadline = Date(timeIntervalSinceNow: 60)
        let task = makeTask(deadline: deadline, remaining: 60)
        let slot = makeSlot(startDate: Date(), minutes: 120)

        let sessions = scheduler.generatePlan(tasks: [task], slots: [slot])

        XCTAssertTrue(sessions.isEmpty,
                      "Task whose cutoff has passed must not be scheduled")
    }
}
