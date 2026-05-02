import XCTest
@testable import StudIATask

@MainActor
final class IntelligentSchedulerTests: XCTestCase {

    private let scheduler = IntelligentScheduler()

    // MARK: - Helpers

    private func makeDate(daysFromNow days: Double, hour: Int = 12) -> Date {
        let base = Date(timeIntervalSinceNow: days * 86400)
        return Calendar.current.date(bySetting: .hour, value: hour, of: base) ?? base
    }

    private func makeTask(
        subjectName: String = "Math",
        deadline: Date,
        priority: Int = 2,
        remaining: Int = 90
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
        BasicTimeSlot(
            startDate: startDate,
            availableMinutes: minutes
        )
    }

    private func makeExam(subjectName: String, daysFromNow: Double) -> SchedulerExam {
        SchedulerExam(
            id: UUID(),
            subjectName: subjectName,
            examDate: makeDate(daysFromNow: daysFromNow)
        )
    }

    // MARK: - Test 1: Base score ≥ 0.85 (deadline <24 h + exam same day)

    func testBaseScoreHighUrgencyWithExamProximity() {
        let now = Date()
        let task = makeTask(
            subjectName: "Physics",
            deadline: Date(timeIntervalSinceNow: 3600),  // 1 hour from now
            priority: 3,
            remaining: 120
        )
        let exam = makeExam(subjectName: "Physics", daysFromNow: 0.5)
        let profile = UserLearningProfile.defaults

        let score = scheduler.testBaseScore(
            task: task,
            allTasks: [task],
            exams: [exam],
            profile: profile,
            referenceDate: now
        )

        XCTAssertGreaterThanOrEqual(score, 0.85,
            "Score should be ≥ 0.85 for a task due in <24h with an exam the same day; got \(score)")
    }

    // MARK: - Test 2: Energy adjustment favours high-productivity slots for hard tasks

    func testEnergyAdjustmentHighProductivityHardTask() {
        let task = makeTask(deadline: makeDate(daysFromNow: 5), priority: 3)
        var highProdProfile = UserLearningProfile.defaults
        highProdProfile.productivityByHour[9] = 0.9  // high-productivity hour
        highProdProfile.productivityByHour[2] = 0.2  // low-productivity hour

        let highSlot = makeSlot(
            startDate: Calendar.current.date(bySetting: .hour, value: 9, of: Date())!,
            minutes: 120
        )
        let lowSlot = makeSlot(
            startDate: Calendar.current.date(bySetting: .hour, value: 2, of: Date())!,
            minutes: 120
        )

        let highAdj = scheduler.testEnergyAdjustment(task: task, slot: highSlot, profile: highProdProfile)
        let lowAdj  = scheduler.testEnergyAdjustment(task: task, slot: lowSlot,  profile: highProdProfile)

        XCTAssertGreaterThan(highAdj, lowAdj,
            "Hard task in high-productivity slot should score higher than in low-productivity slot")
    }

    // MARK: - Test 3: Variety penalty after 2 consecutive same-subject sessions

    func testVarietyPenaltyAfterTwoConsecutiveSameSub() {
        let subject = "History"
        let task = makeTask(subjectName: subject, deadline: makeDate(daysFromNow: 7))
        let slotTemplate = makeSlot(startDate: Date(), minutes: 60)

        let session1 = StudySession(task: task, slot: slotTemplate, durationMinutes: 60, startDate: Date())
        let session2 = StudySession(task: task, slot: slotTemplate, durationMinutes: 60, startDate: Date())

        let penaltyAfterTwo = scheduler.testVarietyAdjustment(
            task: task,
            currentPlan: [session1, session2]
        )

        XCTAssertEqual(penaltyAfterTwo, -0.25, accuracy: 0.001,
            "Third consecutive same-subject session should receive -0.25 variety penalty")
    }

    // MARK: - Test 4: Daily cap — no sessions generated once 360 min is consumed

    func testDailyCapBlocksSessionsAfter360Min() {
        let today = Calendar.current.startOfDay(for: Date())
        var tasks: [SchedulerTask] = []
        for i in 0..<8 {
            tasks.append(makeTask(
                subjectName: "Sub\(i)",
                deadline: makeDate(daysFromNow: 14),
                priority: 2,
                remaining: 60
            ))
        }
        var slots: [BasicTimeSlot] = []
        for hour in 8..<15 {
            let start = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: today)!
            slots.append(makeSlot(startDate: start, minutes: 60))
        }

        let sessions = scheduler.generatePlan(
            tasks: tasks,
            slots: slots,
            exams: [],
            profile: .defaults
        )

        let totalMinutes = sessions.reduce(0) { $0 + $1.durationMinutes }
        XCTAssertLessThanOrEqual(totalMinutes, 360,
            "Scheduler must not plan more than 360 min per day; got \(totalMinutes)")
    }

    // MARK: - Test 5: Profile avgActualDuration caps session length for that subject

    func testAvgActualDurationCapsSessions() {
        let subject = "Chemistry"
        var profile = UserLearningProfile.defaults
        profile.avgActualDurationBySubject[subject] = 40

        let task = makeTask(subjectName: subject, deadline: makeDate(daysFromNow: 7), remaining: 200)
        let slot = makeSlot(startDate: makeDate(daysFromNow: 1, hour: 10), minutes: 120)

        let sessions = scheduler.generatePlan(
            tasks: [task],
            slots: [slot],
            exams: [],
            profile: profile
        )

        for session in sessions where session.task.subjectName == subject {
            XCTAssertLessThanOrEqual(session.durationMinutes, 40,
                "Session for '\(subject)' should respect avgActualDuration of 40 min; got \(session.durationMinutes)")
        }
    }

    // MARK: - Test 6: Profile update — productivity at hour increases after completed session

    func testProfileUpdateIncreasesProductivityOnCompletion() {
        var profile = UserLearningProfile.defaults
        let hour = 10
        let task = makeTask(deadline: makeDate(daysFromNow: 3))
        let slotStart = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
        let slot = makeSlot(startDate: slotStart, minutes: 60)
        let session = StudySession(task: task, slot: slot, durationMinutes: 60, startDate: slotStart)

        let before = profile.productivityByHour[hour] ?? 0.5
        scheduler.updateProfile(&profile, session: session, wasCompleted: true)
        let after = profile.productivityByHour[hour] ?? 0.5

        XCTAssertGreaterThan(after, before,
            "Productivity at hour \(hour) should increase after a completed session")
    }

    // MARK: - Test 7: Empty profile — algorithm runs and produces sessions using 0.5 defaults

    func testEmptyProfileUsesDefaultsAndProducesSessions() {
        let profile = UserLearningProfile.defaults
        XCTAssertEqual(profile.totalCompletedSessions, 0,
            "Fresh profile should have 0 completed sessions")

        let task = makeTask(deadline: makeDate(daysFromNow: 7), remaining: 90)
        let slot = makeSlot(startDate: makeDate(daysFromNow: 1, hour: 9), minutes: 120)

        let sessions = scheduler.generatePlan(
            tasks: [task],
            slots: [slot],
            exams: [],
            profile: profile
        )

        XCTAssertFalse(sessions.isEmpty,
            "Scheduler with empty profile should still generate sessions using 0.5 defaults")
    }

    // MARK: - Test 8: Exam proximity causes urgent subject to be scheduled first

    func testExamProximityCausesUrgentSubjectFirst() {
        let today = Calendar.current.startOfDay(for: Date())
        let mathTask = makeTask(
            subjectName: "Math",
            deadline: makeDate(daysFromNow: 14),
            priority: 2,
            remaining: 90
        )
        let historyTask = makeTask(
            subjectName: "History",
            deadline: makeDate(daysFromNow: 14),
            priority: 2,
            remaining: 90
        )
        let exam = makeExam(subjectName: "Math", daysFromNow: 2)

        let slot1 = makeSlot(
            startDate: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
            minutes: 90
        )
        let slot2 = makeSlot(
            startDate: Calendar.current.date(bySettingHour: 11, minute: 0, second: 0, of: today)!,
            minutes: 90
        )

        let sessions = scheduler.generatePlan(
            tasks: [historyTask, mathTask],  // History first in input order
            slots: [slot1, slot2],
            exams: [exam],
            profile: .defaults
        )

        XCTAssertFalse(sessions.isEmpty, "Should produce at least one session")
        XCTAssertEqual(sessions.first?.task.subjectName, "Math",
            "Math (exam in 2 days) should be scheduled before History (no exam)")
    }
}
