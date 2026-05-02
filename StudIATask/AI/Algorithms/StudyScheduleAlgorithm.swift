import Foundation
import CoreData

// MARK: - StudyPreferences

struct StudyPreferences: Codable {
    var maxDailyStudyHours: Double = 6.0
    var studyStartHour: Int        = 9
    var studyEndHour: Int          = 22
    var sessionDurationMinutes: Int = 60
    var minSessionMinutes: Int      = 30
    var weeklyStudyHoursPerSubject: Double = 3.0

    var pomodoroWorkMinutes: Int          = 25
    var pomodoroShortBreakMinutes: Int    = 5
    var pomodoroLongBreakMinutes: Int     = 15
    var pomodoroSessionsBeforeLongBreak: Int = 4

    static var defaults: StudyPreferences { StudyPreferences() }
}

// MARK: - UserEntity+StudyPreferences

extension UserEntity {
    var studyPreferences: StudyPreferences {
        guard let json = preferencesJSON,
              let data = json.data(using: .utf8),
              let prefs = try? JSONDecoder().decode(StudyPreferences.self, from: data)
        else { return .defaults }
        return prefs
    }
}

// MARK: - WeeklyAvailability

struct WeeklyAvailability: Codable {
    var monday:    [[Int]] = [[9, 22]]
    var tuesday:   [[Int]] = [[9, 22]]
    var wednesday: [[Int]] = [[9, 22]]
    var thursday:  [[Int]] = [[9, 22]]
    var friday:    [[Int]] = [[9, 22]]
    var saturday:  [[Int]] = []
    var sunday:    [[Int]] = []

    func slots(for weekday: Int) -> [[Int]] {
        switch weekday {
        case 2: return monday
        case 3: return tuesday
        case 4: return wednesday
        case 5: return thursday
        case 6: return friday
        case 7: return saturday
        case 1: return sunday
        default: return []
        }
    }

    static var defaults: WeeklyAvailability { WeeklyAvailability() }
}

// MARK: - UserEntity+WeeklyAvailability

extension UserEntity {
    var weeklyAvailability: WeeklyAvailability {
        guard let json = availabilityJSON,
              let data = json.data(using: .utf8),
              let avail = try? JSONDecoder().decode(WeeklyAvailability.self, from: data)
        else { return .defaults }
        return avail
    }
}

// MARK: - Models d'entrada/sortida

struct SchedulerInput {
    let tasks: [TaskEntity]
    let exams: [ExamEntity]
    let blockedTimes: [BlockedTimeEntity]
    let existingSessions: [StudySessionEntity]
    let preferences: StudyPreferences
    let availability: WeeklyAvailability
    let holidays: [HolidayEntity]
    let horizonDays: Int
    var subjects: [SubjectEntity] = []
}

struct SchedulerResult {
    let proposals: [SessionProposal]
    let warnings: [String]
}

// MARK: - StudySchedulerAlgorithm

final class StudySchedulerAlgorithm {
    static func examStudyHorizonDays(_ type: String) -> Int {
        let t = type.lowercased()
        if t.contains("final") { return 21 }
        if t.contains("parcial") || t.contains("midterm") || t.contains("partial") { return 14 }
        return 10
    }

    static func examTotalStudyHours(_ type: String, subjectWeeklyHours: Double) -> Double {
        let t = type.lowercased()
        if t.contains("final") { return max(15.0, subjectWeeklyHours * 3.0) }
        if t.contains("parcial") || t.contains("midterm") || t.contains("partial") { return max(8.0, subjectWeeklyHours * 1.5) }
        return max(4.0, subjectWeeklyHours * 1.0)
    }

    static func proximityBudget(daysUntilDeadline: Int) -> Int {
        if daysUntilDeadline <= 0  { return 0 }
        if daysUntilDeadline <= 2  { return 4 }
        if daysUntilDeadline <= 7  { return 3 }
        if daysUntilDeadline <= 14 { return 2 }
        return 1
    }

    static func suggestedStudyHours(examType: String, subjectWeeklyHours: Double) -> Double {
        examTotalStudyHours(examType, subjectWeeklyHours: subjectWeeklyHours)
    }

    // MARK: - Punt d'entrada

    static func run(_ input: SchedulerInput) -> SchedulerResult {
        var proposals: [SessionProposal] = []
        var warnings:  [String]          = []
        let calendar  = Calendar.current
        let today     = calendar.startOfDay(for: Date())
        var subjectDaySessions: [ObjectIdentifier: [Int: Int]] = [:]
        var workItems = buildWorkItems(from: input)
        guard !workItems.isEmpty else {
            return SchedulerResult(proposals: [], warnings: ["No hi ha tasques o exàmens per planificar."])
        }
        for dayOffset in 0..<input.horizonDays {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            if isHoliday(day, holidays: input.holidays) { continue }
            workItems = workItems.filter { !$0.deadlineExceeded(on: day) }
            guard !workItems.isEmpty else { break }
            workItems.sort { $0.score(on: day) > $1.score(on: day) }
            let slots = freeSlots(
                on: day,
                availability: input.availability,
                blockedTimes: input.blockedTimes,
                existing: input.existingSessions,
                placed: proposals,
                prefs: input.preferences
            )
            let maxMinutes = Int(input.preferences.maxDailyStudyHours * 60)
            var usedMinutes = 0
            let dayOrdinal = calendar.ordinality(of: .day, in: .era, for: day) ?? 0
            for slot in slots {
                guard usedMinutes < maxMinutes, !workItems.isEmpty else { break }
                let remaining = maxMinutes - usedMinutes
                guard let itemIdx = workItems.indices.first(where: { idx in
                    let item = workItems[idx]
                    if let notBefore = item.notBefore, slot.start < notBefore { return false }
                    let daysUntil = max(0, calendar.dateComponents([.day], from: calendar.startOfDay(for: day), to: calendar.startOfDay(for: item.deadline)).day ?? 0)
                    let budget = (daysUntil == 0 && item.exam == nil) ? 1 : StudySchedulerAlgorithm.proximityBudget(daysUntilDeadline: daysUntil)
                    let todayCount = subjectDaySessions[ObjectIdentifier(item.subject)]?[dayOrdinal] ?? 0
                    return budget > 0 && todayCount < budget
                }) else { continue }
                let item = workItems[itemIdx]
                let daysUntil = max(0, calendar.dateComponents([.day], from: calendar.startOfDay(for: day), to: calendar.startOfDay(for: item.deadline)).day ?? 0)
                let isUrgent = daysUntil == 0 && item.exam == nil
                let target = min(slot.duration, remaining, item.remainingMinutes, input.preferences.sessionDurationMinutes)
                guard target >= input.preferences.minSessionMinutes else { continue }
                let sessionEnd = calendar.date(byAdding: .minute, value: target, to: slot.start)!
                proposals.append(SessionProposal(
                    subject: item.subject,
                    task: item.task,
                    exam: item.exam,
                    startTime: slot.start,
                    endTime: sessionEnd,
                    desc: isUrgent ? "Entrega avui — sessió urgent · \(item.title)" : "Sessió generada automàticament · \(item.title)"
                ))
                let subjectKey = ObjectIdentifier(item.subject)
                subjectDaySessions[subjectKey, default: [:]][dayOrdinal, default: 0] += 1
                usedMinutes += target
                workItems[itemIdx].remainingMinutes -= target
                if workItems[itemIdx].remainingMinutes <= 0 { workItems.remove(at: itemIdx) }
            }
        }
        var subjectMinutes: [ObjectIdentifier: (SubjectEntity, Int)] = [:]
        for p in proposals {
            let key = ObjectIdentifier(p.subject)
            let mins = Int(p.endTime.timeIntervalSince(p.startTime) / 60)
            if subjectMinutes[key] == nil { subjectMinutes[key] = (p.subject, 0) }
            subjectMinutes[key]!.1 += mins
        }
        if !subjectMinutes.isEmpty {
            for dayOffset in 0..<input.horizonDays {
                guard let day = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
                if isHoliday(day, holidays: input.holidays) { continue }
                let reviewSlots = freeSlots(on: day, availability: input.availability,
                                            blockedTimes: input.blockedTimes,
                                            existing: input.existingSessions,
                                            placed: proposals, prefs: input.preferences)
                for slot in reviewSlots where slot.duration >= input.preferences.minSessionMinutes {
                    guard let (leastSubject, _) = subjectMinutes.values.min(by: { $0.1 < $1.1 }) else { continue }
                    let duration = min(slot.duration, input.preferences.sessionDurationMinutes)
                    guard duration >= input.preferences.minSessionMinutes else { continue }
                    let end = calendar.date(byAdding: .minute, value: duration, to: slot.start)!
                    proposals.append(SessionProposal(subject: leastSubject, task: nil, exam: nil,
                                                     startTime: slot.start, endTime: end,
                                                     desc: "Estudi general de repàs"))
                    subjectMinutes[ObjectIdentifier(leastSubject)]!.1 += duration
                }
            }
        }
        injectPreExamSessions(&proposals, input: input, calendar: calendar)
        for item in workItems where item.remainingMinutes > 15 {
            warnings.append("Temps insuficient per: \(item.title)")
        }
        return SchedulerResult(proposals: proposals, warnings: warnings)
    }

    // MARK: - Construcció de tasques

    private static func buildWorkItems(from input: SchedulerInput) -> [WorkItem] {
        var items: [WorkItem] = []

        for task in input.tasks {
            guard task.isActive, let due = task.dueDate else { continue }
            guard let subject = task.subject else { continue }
            let estimatedMins: Int
            if task.estimatedHours > 0 {
                estimatedMins = Int(task.estimatedHours * 60)
            } else {
                switch task.priorityEnum {
                case .high:   estimatedMins = 360
                case .medium: estimatedMins = 240
                case .low:    estimatedMins = 120
                }
            }
            let spentMins = Int(task.spentHours * 60)
            let remaining = max(0, estimatedMins - spentMins)
            guard remaining > 0 else { continue }
            items.append(WorkItem(
                id: task.id ?? UUID(),
                title: task.name ?? "Tasca",
                deadline: due,
                priorityScore: taskPriority(task),
                remainingMinutes: remaining,
                subject: subject,
                task: task,
                exam: nil,
                notBefore: nil
            ))
        }
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: Date())
        for exam in input.exams {
            guard exam.isUpcoming, let date = exam.examDate else { continue }
            guard let subject = exam.examSubject else { continue }
            let examDayStart = cal.startOfDay(for: date)
            let daysUntil = max(1, cal.dateComponents([.day], from: todayStart, to: examDayStart).day ?? 1)
            let examLookaheadDays = 35
            guard daysUntil <= examLookaheadDays else { continue }

            let weeklyHours = subject.credits > 0 ? Double(subject.credits) : input.preferences.weeklyStudyHoursPerSubject
            let totalMins = Int(StudySchedulerAlgorithm.examTotalStudyHours(exam.type ?? "", subjectWeeklyHours: weeklyHours) * 60)
            let alreadyDone = completedMinutes(for: subject, in: input.existingSessions)
            let remaining = max(0, totalMins - alreadyDone)
            guard remaining >= input.preferences.minSessionMinutes else { continue }

            let numWeeks = max(1, Int(ceil(Double(daysUntil) / 7.0)))
            let baseAlloc = remaining / numWeeks
            for weekOffset in 0..<numWeeks {
                guard let weekStart = cal.date(byAdding: .day, value: weekOffset * 7, to: todayStart),
                      weekStart < date else { break }
                guard let tentativeWeekEnd = cal.date(byAdding: .day, value: (weekOffset + 1) * 7, to: todayStart)
                else { continue }
                let weekDeadline = min(tentativeWeekEnd, date)
                let isLastWeek = weekOffset == numWeeks - 1
                let weekAlloc = isLastWeek ? max(input.preferences.minSessionMinutes, remaining - baseAlloc * (numWeeks - 1)) : baseAlloc
                guard weekAlloc >= input.preferences.minSessionMinutes else { continue }
                items.append(WorkItem(
                    id: UUID(),
                    title: "Preparació: \(exam.name ?? "Examen")",
                    deadline: weekDeadline,
                    priorityScore: 3.5,
                    remainingMinutes: weekAlloc,
                    subject: subject,
                    task: nil,
                    exam: exam,
                    notBefore: weekStart
                ))
            }
        }
        let coveredIDs = Set(items.map { ObjectIdentifier($0.subject) })
        let allSubjects: [SubjectEntity] = {
            var seen = Set<ObjectIdentifier>()
            var result: [SubjectEntity] = []
            let candidates = input.subjects
                + input.exams.compactMap { $0.examSubject }
                + input.tasks.compactMap { $0.subject }
            for s in candidates {
                let key = ObjectIdentifier(s)
                if seen.insert(key).inserted { result.append(s) }
            }
            return result
        }()
        let weeksInHorizon = max(1, Int(ceil(Double(input.horizonDays) / 7.0)))
        for subject in allSubjects {
            guard !coveredIDs.contains(ObjectIdentifier(subject)) else { continue }
            guard let name = subject.name, !name.isEmpty else { continue }
            let weeklyHours = subject.credits > 0 ? Double(subject.credits) : 3.0
            let weeklyMins = max(30, Int(weeklyHours * 60))
            for weekOffset in 0..<weeksInHorizon {
                guard let weekStart = cal.date(byAdding: .day, value: weekOffset * 7, to: todayStart),
                      let weekEnd   = cal.date(byAdding: .day, value: (weekOffset + 1) * 7, to: todayStart)
                else { continue }
                let plannedThisWeek = input.existingSessions.filter { s in
                    guard let st = s.startTime, s.subject?.objectID == subject.objectID,
                          !s.isCompleted else { return false }
                    return st >= weekStart && st < weekEnd
                }.reduce(0) { $0 + $1.durationMinutes }
                let remaining = max(0, weeklyMins - plannedThisWeek)
                guard remaining >= 30 else { continue }
                items.append(WorkItem(
                    id: UUID(),
                    title: "Estudi general: \(name)",
                    deadline: weekEnd,
                    priorityScore: 1.0,
                    remainingMinutes: remaining,
                    subject: subject,
                    task: nil,
                    exam: nil,
                    notBefore: weekStart
                ))
            }
        }
        return items
    }

    // MARK: - Helpers de puntuació

    private static func taskPriority(_ task: TaskEntity) -> Double {
        switch task.priorityEnum {
        case .high:   return 3.0
        case .medium: return 2.0
        case .low:    return 1.0
        }
    }

    private static func completedMinutes(for subject: SubjectEntity,
                                          in sessions: [StudySessionEntity]) -> Int {
        sessions
            .filter { $0.subject?.objectID == subject.objectID && $0.isCompleted }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    // MARK: - Franges lliures

    private static func freeSlots(
        on day: Date,
        availability: WeeklyAvailability,
        blockedTimes: [BlockedTimeEntity],
        existing: [StudySessionEntity],
        placed: [SessionProposal],
        prefs: StudyPreferences
    ) -> [TimeSlot] {
        let calendar  = Calendar.current
        let weekday   = calendar.component(.weekday, from: day)
        let availSlots = availability.slots(for: weekday)
        guard !availSlots.isEmpty else { return [] }

        let baseSlots: [TimeSlot] = availSlots.compactMap { pair in
            guard pair.count == 2,
                  let start = calendar.date(bySettingHour: pair[0], minute: 0, second: 0, of: day),
                  let end   = calendar.date(bySettingHour: pair[1], minute: 0, second: 0, of: day),
                  start < end
            else { return nil }
            return TimeSlot(start: start, end: end)
        }

        var busy: [(Date, Date)] = []

        for bt in blockedTimes {
            guard let btDate = bt.date,
                  calendar.isDate(btDate, inSameDayAs: day),
                  let s = bt.startTime, let e = bt.endTime
            else { continue }
            let startComponents = calendar.dateComponents([.hour, .minute], from: s)
            let endComponents   = calendar.dateComponents([.hour, .minute], from: e)
            if let bs = calendar.date(bySettingHour: startComponents.hour ?? 0,
                                       minute: startComponents.minute ?? 0, second: 0, of: day),
               let be = calendar.date(bySettingHour: endComponents.hour ?? 0,
                                       minute: endComponents.minute ?? 0, second: 0, of: day) {
                busy.append((bs, be))
            }
        }

        for s in existing {
            guard let st = s.startTime, let et = s.endTime,
                  calendar.isDate(st, inSameDayAs: day) else { continue }
            busy.append((st, et))
        }

        for p in placed where calendar.isDate(p.startTime, inSameDayAs: day) {
            busy.append((p.startTime, p.endTime))
        }

        busy.sort { $0.0 < $1.0 }

        var result: [TimeSlot] = []
        for base in baseSlots {
            var cursor = base.start
            for (bs, be) in busy {
                guard bs < base.end && be > base.start else { continue }
                if cursor < bs {
                    result.append(TimeSlot(start: cursor, end: min(bs, base.end)))
                }
                cursor = max(cursor, be)
            }
            if cursor < base.end {
                result.append(TimeSlot(start: cursor, end: base.end))
            }
        }

        return result.filter { $0.duration >= prefs.minSessionMinutes }
    }

    // MARK: - Revisió pre-examen

    private static func injectPreExamSessions(
        _ proposals: inout [SessionProposal],
        input: SchedulerInput,
        calendar: Calendar
    ) {
        let now = Date()
        for exam in input.exams {
            guard let examDate = exam.examDate, examDate > now,
                  let subject  = exam.examSubject else { continue }

            let examDayStart = calendar.startOfDay(for: examDate)
            guard let dayBefore = calendar.date(byAdding: .day, value: -1, to: examDayStart),
                  dayBefore >= calendar.startOfDay(for: now) else { continue }

            let hasSession = proposals.contains {
                $0.subject.objectID == subject.objectID &&
                calendar.isDate($0.startTime, inSameDayAs: dayBefore)
            }
            guard !hasSession else { continue }

            let slots = freeSlots(on: dayBefore, availability: input.availability,
                                   blockedTimes: input.blockedTimes,
                                   existing: input.existingSessions,
                                   placed: proposals,
                                   prefs: input.preferences)

            guard let slot = slots.first(where: { $0.duration >= input.preferences.minSessionMinutes })
            else { continue }

            let duration   = min(slot.duration, input.preferences.sessionDurationMinutes, 90)
            guard duration >= input.preferences.minSessionMinutes else { continue }
            let sessionEnd = calendar.date(byAdding: .minute, value: duration, to: slot.start)!
            proposals.append(SessionProposal(
                subject: subject, task: nil, exam: exam,
                startTime: slot.start, endTime: sessionEnd,
                desc: "Repàs previ: \(exam.name ?? subject.name ?? "Examen")"
            ))
        }
    }

    // MARK: - Festius

    private static func isHoliday(_ date: Date, holidays: [HolidayEntity]) -> Bool {
        let cal = Calendar.current
        return holidays.contains { h in
            guard let start = h.startDate, let end = h.endDate else { return false }
            let dayStart = cal.startOfDay(for: date)
            return dayStart >= cal.startOfDay(for: start) && dayStart <= cal.startOfDay(for: end)
        }
    }
}

// MARK: - WorkItem

private class WorkItem {
    let id: UUID
    let title: String
    let deadline: Date
    let priorityScore: Double
    var remainingMinutes: Int
    let subject: SubjectEntity
    let task: TaskEntity?
    let exam: ExamEntity?
    let notBefore: Date?

    init(id: UUID, title: String, deadline: Date, priorityScore: Double,
         remainingMinutes: Int, subject: SubjectEntity,
         task: TaskEntity?, exam: ExamEntity?, notBefore: Date? = nil) {
        self.id = id; self.title = title; self.deadline = deadline
        self.priorityScore = priorityScore; self.remainingMinutes = remainingMinutes
        self.subject = subject; self.task = task; self.exam = exam
        self.notBefore = notBefore
    }

    func score(on day: Date) -> Double {
        let daysLeft = max(1.0, deadline.timeIntervalSince(day) / 86400)
        return priorityScore * (10.0 / daysLeft)
    }

    func deadlineExceeded(on day: Date) -> Bool { deadline < day }
}

// MARK: - TimeSlot

private struct TimeSlot {
    let start: Date
    let end: Date
    var duration: Int { max(0, Int(end.timeIntervalSince(start) / 60)) }
}
