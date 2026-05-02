import XCTest
import CoreData
@testable import StudIATask

@MainActor
final class StudySchedulerAlgorithmTests: XCTestCase {

    private var context: NSManagedObjectContext!

    override func setUp() {
        super.setUp()
        context = PersistenceController(inMemory: true).container.viewContext
    }

    override func tearDown() {
        context = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeDate(daysFromNow days: Double, hour: Int = 14) -> Date {
        let base = Date(timeIntervalSinceNow: days * 86400)
        return Calendar.current.date(bySetting: .hour, value: hour, of: base) ?? base
    }

    private func makeSubject(name: String = "Matemàtiques") -> SubjectEntity {
        let s       = SubjectEntity(context: context)
        s.id        = UUID()
        s.name      = name
        s.colorHex  = "#6645D6"
        s.createdAt = Date()
        s.credits   = 6
        return s
    }

    private func makeTask(
        subject: SubjectEntity,
        name: String = "Tasca de prova",
        daysUntilDue: Double = 7,
        estimatedHours: Double = 2,
        spentHours: Double = 0,
        status: TaskEntity.Status = .pending
    ) -> TaskEntity {
        let t           = TaskEntity(context: context)
        t.id            = UUID()
        t.name          = name
        t.dueDate       = makeDate(daysFromNow: daysUntilDue)
        t.status        = status.rawValue
        t.priority      = TaskEntity.Priority.medium.rawValue
        t.estimatedHours = estimatedHours
        t.spentHours    = spentHours
        t.createdAt     = Date()
        t.subject       = subject
        return t
    }

    private func makeExam(
        subject: SubjectEntity,
        name: String = "Examen de prova",
        daysFromNow: Double = 7
    ) -> ExamEntity {
        let e       = ExamEntity(context: context)
        e.id        = UUID()
        e.name      = name
        e.examDate  = makeDate(daysFromNow: daysFromNow)
        e.createdAt = Date()
        e.examSubject = subject
        return e
    }

    private func makeHoliday(startDays: Double, endDays: Double) -> HolidayEntity {
        let h       = HolidayEntity(context: context)
        h.id        = UUID()
        h.name      = "Vacances"
        h.startDate = Calendar.current.startOfDay(for: makeDate(daysFromNow: startDays))
        h.endDate   = makeDate(daysFromNow: endDays)
        return h
    }

    private var defaultPrefs: StudyPreferences {
        var p = StudyPreferences()
        p.maxDailyStudyHours   = 3
        p.studyStartHour       = 9
        p.studyEndHour         = 22
        p.sessionDurationMinutes = 60
        p.minSessionMinutes    = 30
        return p
    }

    private var allDaysAvailability: WeeklyAvailability {
        var av     = WeeklyAvailability()
        av.saturday = [[9, 22]]
        av.sunday   = [[9, 22]]
        return av
    }

    private func makeInput(
        tasks: [TaskEntity] = [],
        exams: [ExamEntity] = [],
        holidays: [HolidayEntity] = [],
        prefs: StudyPreferences? = nil,
        horizonDays: Int = 14
    ) -> SchedulerInput {
        SchedulerInput(
            tasks: tasks,
            exams: exams,
            blockedTimes: [],
            existingSessions: [],
            preferences: prefs ?? defaultPrefs,
            availability: allDaysAvailability,
            holidays: holidays,
            horizonDays: horizonDays
        )
    }

    // MARK: - Test 1: Empty input → empty proposals + warning

    func testEmptyInputReturnsWarning() {
        let result = StudySchedulerAlgorithm.run(makeInput())

        XCTAssertTrue(result.proposals.isEmpty)
        XCTAssertFalse(result.warnings.isEmpty,
                       "Empty input must produce at least one warning")
    }

    // MARK: - Test 2: Active task with future deadline → session generated

    func testActiveTaskGeneratesSession() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, estimatedHours: 2)

        let result = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))

        XCTAssertFalse(result.proposals.isEmpty, "At least one session must be proposed")
        XCTAssertEqual(result.proposals.first?.subject.objectID, subject.objectID)
    }

    // MARK: - Test 3: Completed task is skipped

    func testCompletedTaskIsSkipped() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, status: .completed)

        let result = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))

        XCTAssertTrue(result.proposals.isEmpty, "Completed task must not generate sessions")
    }

    // MARK: - Test 4: Task with zero remaining hours is skipped

    func testTaskWithZeroRemainingIsSkipped() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, estimatedHours: 2, spentHours: 2)

        let result = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))

        XCTAssertTrue(result.proposals.isEmpty, "Task with 0 remaining hours must be skipped")
    }

    // MARK: - Test 5: Overdue task is not scheduled

    func testExpiredTaskIsNotScheduled() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, daysUntilDue: -1, estimatedHours: 2)

        let result = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))

        XCTAssertTrue(result.proposals.isEmpty, "Overdue task must not be scheduled")
    }

    // MARK: - Test 6: Holiday blocks scheduling entirely

    func testHolidayDaysAreSkipped() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, daysUntilDue: 4, estimatedHours: 2)
        let holiday = makeHoliday(startDays: 0, endDays: 4)

        let result = StudySchedulerAlgorithm.run(
            makeInput(tasks: [task], holidays: [holiday], horizonDays: 4)
        )

        XCTAssertTrue(result.proposals.isEmpty, "No sessions must be placed on holiday days")
    }

    // MARK: - Test 7: Daily study cap is respected per day

    func testDailyStudyCapIsRespected() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, daysUntilDue: 14, estimatedHours: 8)

        var prefs = defaultPrefs
        prefs.maxDailyStudyHours   = 2
        prefs.sessionDurationMinutes = 60

        let result   = StudySchedulerAlgorithm.run(makeInput(tasks: [task], prefs: prefs))
        let calendar = Calendar.current

        let grouped = Dictionary(grouping: result.proposals) {
            calendar.startOfDay(for: $0.startTime)
        }
        for (day, sessions) in grouped {
            let totalMin = sessions.reduce(0) {
                $0 + Int($1.endTime.timeIntervalSince($1.startTime) / 60)
            }
            XCTAssertLessThanOrEqual(totalMin, 120,
                "Day \(day): exceeds 2 h cap; got \(totalMin) min")
        }
    }

    // MARK: - Test 8: Pre-exam review is injected the day before the exam

    func testPreExamReviewInjected() {
        let subject = makeSubject()
        let exam    = makeExam(subject: subject, daysFromNow: 5)

        let result   = StudySchedulerAlgorithm.run(makeInput(exams: [exam]))
        let calendar = Calendar.current
        let dayBefore = calendar.date(
            byAdding: .day, value: -1,
            to: calendar.startOfDay(for: exam.examDate!)
        )!

        let hasReviewSession = result.proposals.contains {
            calendar.isDate($0.startTime, inSameDayAs: dayBefore)
        }

        XCTAssertTrue(hasReviewSession,
                      "A session must exist on the day before the exam (pre-exam review)")
    }

    // MARK: - Test 9: Each proposal duration ≥ minSessionMinutes

    func testAllSessionsDurationAboveMinimum() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, estimatedHours: 4)

        let result = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))

        for proposal in result.proposals {
            let minutes = Int(proposal.endTime.timeIntervalSince(proposal.startTime) / 60)
            XCTAssertGreaterThanOrEqual(minutes, 30,
                "Proposed session of \(minutes) min is below minSessionMinutes (30)")
        }
    }

    // MARK: - Test 10: Sessions respect the availability window

    func testSessionsAreWithinAvailabilityWindow() {
        let subject = makeSubject()
        let task    = makeTask(subject: subject, estimatedHours: 4)

        let result   = StudySchedulerAlgorithm.run(makeInput(tasks: [task]))
        let calendar = Calendar.current

        for proposal in result.proposals {
            let startHour = calendar.component(.hour, from: proposal.startTime)
            let endHour   = calendar.component(.hour, from: proposal.endTime)

            XCTAssertGreaterThanOrEqual(startHour, 9,
                "Session starts before availability window (hour \(startHour))")
            XCTAssertLessThanOrEqual(endHour, 22,
                "Session ends after availability window (hour \(endHour))")
        }
    }
}
