import Foundation
import Combine
import CoreData

// MARK: - ScheduleError

enum ScheduleError: LocalizedError, Equatable {
    case noTasks
    case noSlots
    case llmGenerationFailed(String)

    var errorDescription: String? {
        switch self {
        case .noTasks:
            return "No pending tasks to schedule."
        case .noSlots:
            return "No available time slots found. Check your availability settings."
        case .llmGenerationFailed(let msg):
            return msg
        }
    }
}

// MARK: - ScheduleComparison

struct ScheduleComparison {
    struct SubjectDiff: Identifiable {
        let id            = UUID()
        let subjectName:  String
        let colorHex:     String
        let sessionsDelta: Int
        let minutesDelta:  Int
    }

    let oldSessionCount: Int
    let newSessionCount: Int
    let oldTotalMinutes: Int
    let newTotalMinutes: Int
    let subjectDiffs:    [SubjectDiff]

    var sessionsDelta: Int { newSessionCount - oldSessionCount }
    var minutesDelta:  Int { newTotalMinutes - oldTotalMinutes }

    static func compute(old: [StudySessionEntity], new: [SessionProposal]) -> ScheduleComparison {
        let oldBySubject = Dictionary(grouping: old) { $0.subject?.name ?? "" }
        let newBySubject = Dictionary(grouping: new) { $0.subject.name ?? "" }
        let allSubjects  = Set(oldBySubject.keys).union(Set(newBySubject.keys)).filter { !$0.isEmpty }

        var diffs: [SubjectDiff] = []
        for name in allSubjects {
            let o    = oldBySubject[name] ?? []
            let n    = newBySubject[name] ?? []
            let oMin = o.reduce(0) { $0 + $1.durationMinutes }
            let nMin = n.reduce(0) { $0 + Int($1.endTime.timeIntervalSince($1.startTime) / 60) }
            let hex  = o.first?.subject?.colorHex ?? n.first?.subject.colorHex ?? "#888888"
            let diff = SubjectDiff(subjectName: name, colorHex: hex,
                                   sessionsDelta: n.count - o.count, minutesDelta: nMin - oMin)
            if diff.sessionsDelta != 0 || diff.minutesDelta != 0 { diffs.append(diff) }
        }

        return ScheduleComparison(
            oldSessionCount: old.count,
            newSessionCount: new.count,
            oldTotalMinutes: old.reduce(0) { $0 + $1.durationMinutes },
            newTotalMinutes: new.reduce(0) { $0 + Int($1.endTime.timeIntervalSince($1.startTime) / 60) },
            subjectDiffs:    diffs.sorted { abs($0.minutesDelta) > abs($1.minutesDelta) }
        )
    }
}

// MARK: - ScheduleGeneratorViewModel

@MainActor
final class ScheduleGeneratorViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var isGenerating:    Bool               = false
    @Published var error:           ScheduleError?
    @Published var lastComparison:  ScheduleComparison?

    private let taskRepo    = TaskRepository.shared
    private let examRepo    = ExamRepository.shared
    private let sessionRepo = StudySessionRepository.shared
    private let blockedRepo = BlockedTimeRepository.shared
    private let holidayRepo = HolidayRepository.shared
    private let userRepo    = UserRepository.shared

    // MARK: - Generació d'horari

    func generateSchedule(algorithm: ScheduleAlgorithm, horizonDays: Int = 14) async {
        guard !isGenerating else { return }
        isGenerating   = true
        error          = nil
        lastComparison = nil
        defer { isGenerating = false }

        let allTasks    = taskRepo.fetchAll()
        let allExams    = examRepo.fetchAll()
        let blocked     = (try? blockedRepo.fetchAll()) ?? []
        let existing    = (try? sessionRepo.fetchAll()) ?? []
        let holidays    = (try? holidayRepo.fetchAll()) ?? []
        let user        = userRepo.user
        let prefs       = user?.studyPreferences ?? .defaults
        let availJSON   = user?.availabilityJSON
        let allSubjects = (try? SubjectRepository.shared.fetchAll()) ?? []

        let now = Date()

        let oldFutureSessions = existing.filter {
            $0.sourceEnum == .algorithm && !$0.isCompleted &&
            ($0.startTime ?? .distantPast) > now
        }

        let existingForScheduling = existing.filter {
            !($0.sourceEnum == .algorithm && !$0.isCompleted &&
              ($0.startTime ?? .distantPast) > now)
        }

        let dynamicHorizon = computeHorizon(tasks: allTasks, exams: allExams,
                                            subjects: allSubjects, base: horizonDays)

        let calendar = Calendar.current
        let today    = calendar.startOfDay(for: now)
        var taskMap: [UUID: TaskEntity] = [:]
        let schedulerTasks: [SchedulerTask] = allTasks.compactMap { entity in
            guard entity.isActive, let subject = entity.subject else { return nil }
            let id = entity.id ?? UUID()
            let alreadyPlanned = existingForScheduling.filter {
                $0.task?.id == id && !$0.isCompleted && ($0.startTime ?? .distantPast) > now
            }.reduce(0) { $0 + $1.durationMinutes }
            let estimatedMins: Int
            if entity.estimatedHours > 0 {
                estimatedMins = Int(entity.estimatedHours * 60)
            } else {
                switch entity.priorityEnum {
                case .high:   estimatedMins = 360
                case .medium: estimatedMins = 240
                case .low:    estimatedMins = 120
                }
            }
            let spentMins = Int(entity.spentHours * 60)
            let remaining = max(0, estimatedMins - spentMins - alreadyPlanned)
            guard remaining >= 30 else { return nil }
            taskMap[id] = entity
            return SchedulerTask(id: id, title: entity.name ?? "",
                                 subjectName: subject.name ?? "",
                                 deadline: entity.dueDate ?? Date.distantFuture,
                                 priority: Int(entity.priority) + 1,
                                 remainingMinutes: remaining,
                                 notBefore: nil)
        }

        var examMap: [UUID: ExamEntity] = [:]
        var examPrepTasks: [SchedulerTask] = []
        for exam in allExams {
            guard exam.isUpcoming, let examDate = exam.examDate,
                  let subject = exam.examSubject, let subjectName = subject.name else { continue }
            let hasLinkedTask = allTasks.contains {
                $0.subject?.objectID == subject.objectID &&
                ($0.dueDate.map { Calendar.current.isDate($0, inSameDayAs: examDate) } ?? false)
            }
            guard !hasLinkedTask else { continue }
            let alreadyPlanned = existingForScheduling.filter {
                $0.subject?.objectID == subject.objectID && !$0.isCompleted &&
                ($0.startTime ?? .distantPast) > now
            }.reduce(0) { $0 + $1.durationMinutes }
            let examDayStart = calendar.startOfDay(for: examDate)
            let daysUntil = max(1, calendar.dateComponents([.day], from: today, to: examDayStart).day ?? 1)
            let examLookaheadDays = 35
            guard daysUntil <= examLookaheadDays else { continue }

            let weeklyHours = subject.credits > 0 ? Double(subject.credits) : prefs.weeklyStudyHoursPerSubject
            let totalMins = Int(StudySchedulerAlgorithm.examTotalStudyHours(exam.type ?? "", subjectWeeklyHours: weeklyHours) * 60)
            let remaining = max(0, totalMins - alreadyPlanned)
            guard remaining >= 30 else { continue }

            let numWeeks = max(1, Int(ceil(Double(daysUntil) / 7.0)))
            let baseAlloc = remaining / numWeeks
            for weekOffset in 0..<numWeeks {
                guard let weekStart = calendar.date(byAdding: .day, value: weekOffset * 7, to: today),
                      weekStart < examDate else { break }
                guard let tentativeWeekEnd = calendar.date(byAdding: .day, value: (weekOffset + 1) * 7, to: today)
                else { continue }
                let weekDeadline = min(tentativeWeekEnd, examDate)
                let isLastWeek = weekOffset == numWeeks - 1
                let weekAlloc = isLastWeek ? max(30, remaining - baseAlloc * (numWeeks - 1)) : baseAlloc
                guard weekAlloc >= 30 else { continue }
                let taskID = UUID()
                examMap[taskID] = exam
                examPrepTasks.append(SchedulerTask(
                    id: taskID, title: "Preparació: \(exam.name ?? subjectName)",
                    subjectName: subjectName, deadline: weekDeadline,
                    priority: 3, remainingMinutes: weekAlloc,
                    notBefore: weekStart
                ))
            }
        }

        let profile  = UserLearningProfile.load()

        var generalStudySubjectMap: [UUID: SubjectEntity] = [:]
        var generalStudyTasks: [SchedulerTask] = []

        for subject in allSubjects {
            guard let subjectName = subject.name else { continue }

            let nearestExamDate = allExams.compactMap { exam -> Date? in
                guard exam.examSubject?.objectID == subject.objectID,
                      let d = exam.examDate, d > now else { return nil }
                return d
            }.min()

            let subjectExpiry: Date = subject.createdAt.flatMap {
                calendar.date(byAdding: .month, value: 4, to: $0)
            } ?? Date.distantFuture

            let completionRate       = profile.completionRateBySubject[subjectName] ?? 1.0
            let adaptedHoursPerWeek  = prefs.weeklyStudyHoursPerSubject * max(0.3, completionRate)
            let weeksInHorizon       = max(1, Int(ceil(Double(dynamicHorizon) / 7.0)))

            for weekOffset in 0..<weeksInHorizon {
                guard let weekStart = calendar.date(byAdding: .day, value: weekOffset * 7, to: today),
                      let weekEnd   = calendar.date(byAdding: .day, value: (weekOffset + 1) * 7, to: today)
                else { continue }

                if let examDate = nearestExamDate, weekStart > examDate { continue }
                if weekStart > subjectExpiry { continue }

                let intensity: Double
                if let examDate = nearestExamDate {
                    let weeksLeft = max(0, calendar.dateComponents([.weekOfYear],
                                                                   from: weekStart,
                                                                   to: examDate).weekOfYear ?? 99)
                    switch weeksLeft {
                    case 0:  intensity = 0.5
                    case 1:  intensity = 4.0
                    case 2:  intensity = 3.0
                    case 3:  intensity = 2.0
                    default: intensity = 1.0
                    }
                } else {
                    intensity = 1.0
                }

                let weeklyMinutes = Int(adaptedHoursPerWeek * intensity * 60)
                guard weeklyMinutes >= 30 else { continue }

                let plannedThisWeek = existingForScheduling.filter { s in
                    guard let st = s.startTime, s.subject?.objectID == subject.objectID,
                          !s.isCompleted, st > now else { return false }
                    return st >= weekStart && st < weekEnd
                }.reduce(0) { $0 + $1.durationMinutes }

                let remaining = max(0, weeklyMinutes - plannedThisWeek)
                guard remaining >= 30 else { continue }

                let taskID = UUID()
                generalStudySubjectMap[taskID] = subject
                generalStudyTasks.append(SchedulerTask(
                    id: taskID, title: "Estudi general: \(subjectName)",
                    subjectName: subjectName, deadline: weekEnd,
                    priority: 1, remainingMinutes: remaining,
                    notBefore: weekStart
                ))
            }
        }

        let allSchedulerTasks = schedulerTasks + examPrepTasks + generalStudyTasks
        guard !allSchedulerTasks.isEmpty else { error = .noTasks; return }

        let schedulerExams: [SchedulerExam] = allExams.compactMap { entity in
            guard entity.isUpcoming, let date = entity.examDate,
                  let subjectName = entity.examSubject?.name else { return nil }
            return SchedulerExam(id: entity.id ?? UUID(), subjectName: subjectName, examDate: date)
        }

        let slots = buildSlots(
            horizonDays: dynamicHorizon, availabilityJSON: availJSON,
            blocked: blocked, existing: existingForScheduling, holidays: holidays,
            prefs: prefs, tasks: allTasks, exams: allExams
        )
        guard !slots.isEmpty else { error = .noSlots; return }

        var sessions: [StudySession] = []
        switch algorithm {
        case .basic:
            sessions = BasicScheduler().generatePlan(tasks: allSchedulerTasks, slots: slots)
        case .intelligent:
            sessions = IntelligentScheduler().generatePlan(
                tasks: allSchedulerTasks, slots: slots, exams: schedulerExams, profile: profile)
        case .bandit:
            sessions = BanditScheduler().generatePlan(
                tasks: allSchedulerTasks, slots: slots,
                maxDailyLoadMinutes: Int(prefs.maxDailyStudyHours * 60))
        case .llm:
            _ = await ScheduleGenerationService.shared.generateBest(daysAhead: dynamicHorizon)
            let newSessions = (try? sessionRepo.fetchAll()) ?? []
            let newFuture = newSessions.filter {
                $0.sourceEnum == .algorithm && !$0.isCompleted &&
                ($0.startTime ?? .distantPast) > now
            }
            let newProposals: [SessionProposal] = newFuture.compactMap { s in
                guard let subject = s.subject, let start = s.startTime, let end = s.endTime else { return nil }
                return SessionProposal(subject: subject, task: s.task, exam: s.exam,
                                       startTime: start, endTime: end, desc: s.desc)
            }
            ScheduleAlgorithm.lastUsed = algorithm
            lastComparison = ScheduleComparison.compute(old: oldFutureSessions, new: newProposals)
            return
        }

        var proposals: [SessionProposal] = sessions.compactMap { session in
            let end   = Calendar.current.date(byAdding: .minute, value: session.durationMinutes,
                                              to: session.startDate) ?? session.startDate
            let label = "[\(algorithm.displayName)] \(session.task.title)"
            if let taskEntity = taskMap[session.task.id], let subject = taskEntity.subject {
                return SessionProposal(subject: subject, task: taskEntity, exam: nil,
                                       startTime: session.startDate, endTime: end, desc: label)
            } else if let examEntity = examMap[session.task.id], let subject = examEntity.examSubject {
                return SessionProposal(subject: subject, task: nil, exam: examEntity,
                                       startTime: session.startDate, endTime: end, desc: label)
            } else if let subjectEntity = generalStudySubjectMap[session.task.id] {
                return SessionProposal(subject: subjectEntity, task: nil, exam: nil,
                                       startTime: session.startDate, endTime: end, desc: label)
            }
            return nil
        }

        injectPreExamReviews(into: &proposals, exams: allExams, slots: slots, prefs: prefs)
        let finalProposals = mergeConsecutiveProposals(proposals)
        sessionRepo.applyAlgorithmResult(finalProposals)
        ScheduleAlgorithm.lastUsed = algorithm
        lastComparison = ScheduleComparison.compute(old: oldFutureSessions, new: finalProposals)
    }
}

private extension ScheduleGeneratorViewModel {

    func computeHorizon(tasks: [TaskEntity], exams: [ExamEntity],
                        subjects: [SubjectEntity], base: Int) -> Int {
        let now = Date()
        var candidates: [Date] = []
        candidates += exams.compactMap { $0.examDate }.filter { $0 > now }
        candidates += tasks.compactMap { $0.isActive ? $0.dueDate : nil }.compactMap { $0 }.filter { $0 > now }

        if let last = candidates.max() {
            let days = Calendar.current.dateComponents([.day], from: now, to: last).day ?? base
            return max(base, days + 1)
        }

        let calendar = Calendar.current
        if let latestCreation = subjects.compactMap({ $0.createdAt }).max() {
            let expiry = calendar.date(byAdding: .month, value: 4, to: latestCreation) ?? now
            if expiry > now {
                let days = calendar.dateComponents([.day], from: now, to: expiry).day ?? base
                return max(base, days)
            }
        }
        return base
    }
}

private extension ScheduleGeneratorViewModel {

    func injectPreExamReviews(
        into proposals: inout [SessionProposal],
        exams: [ExamEntity],
        slots: [BasicTimeSlot],
        prefs: StudyPreferences
    ) {
        let calendar = Calendar.current
        let now      = Date()

        for exam in exams {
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

            if let (start, avail) = findFreeTime(on: dayBefore, slots: slots,
                                                 proposals: proposals,
                                                 minMinutes: prefs.minSessionMinutes) {
                let duration   = min(avail, prefs.sessionDurationMinutes, 90)
                guard duration >= prefs.minSessionMinutes else { continue }
                let sessionEnd = calendar.date(byAdding: .minute, value: duration, to: start)!
                proposals.append(SessionProposal(
                    subject: subject, task: nil, exam: exam,
                    startTime: start, endTime: sessionEnd,
                    desc: "Repàs previ: \(exam.name ?? subject.name ?? "Examen")"
                ))
            }
        }
    }

    private func findFreeTime(
        on day: Date,
        slots: [BasicTimeSlot],
        proposals: [SessionProposal],
        minMinutes: Int
    ) -> (Date, Int)? {
        let calendar = Calendar.current
        let daySlots = slots.filter { calendar.isDate($0.startDate, inSameDayAs: day) }
        guard !daySlots.isEmpty else { return nil }

        let occupied: [(Date, Date)] = proposals
            .filter { calendar.isDate($0.startTime, inSameDayAs: day) }
            .map { ($0.startTime, $0.endTime) }
            .sorted { $0.0 < $1.0 }

        for slot in daySlots.sorted(by: { $0.startDate < $1.startDate }) {
            guard let slotEnd = calendar.date(byAdding: .minute, value: slot.availableMinutes,
                                              to: slot.startDate) else { continue }
            var cursor = slot.startDate
            for (bs, be) in occupied {
                guard bs < slotEnd && be > slot.startDate else { continue }
                if cursor < bs {
                    let mins = Int(min(bs, slotEnd).timeIntervalSince(cursor) / 60)
                    if mins >= minMinutes { return (cursor, mins) }
                }
                cursor = max(cursor, be)
            }
            if cursor < slotEnd {
                let mins = Int(slotEnd.timeIntervalSince(cursor) / 60)
                if mins >= minMinutes { return (cursor, mins) }
            }
        }
        return nil
    }
}

private extension ScheduleGeneratorViewModel {

    func mergeConsecutiveProposals(_ proposals: [SessionProposal]) -> [SessionProposal] {
        guard proposals.count > 1 else { return proposals }
        let sorted  = proposals.sorted { $0.startTime < $1.startTime }
        var result: [SessionProposal] = []
        var current = sorted[0]

        for candidate in sorted.dropFirst() {
            let gap      = candidate.startTime.timeIntervalSince(current.endTime)
            let sameGoal = current.subject.objectID == candidate.subject.objectID
                        && current.task?.objectID   == candidate.task?.objectID
                        && current.exam?.objectID   == candidate.exam?.objectID

            if sameGoal && gap <= 300 {
                current = SessionProposal(subject: current.subject, task: current.task,
                                          exam: current.exam, startTime: current.startTime,
                                          endTime: candidate.endTime, desc: current.desc)
            } else {
                result.append(current)
                current = candidate
            }
        }
        result.append(current)
        return result
    }
}

private extension ScheduleGeneratorViewModel {

    func buildSlots(
        horizonDays: Int,
        availabilityJSON: String?,
        blocked: [BlockedTimeEntity],
        existing: [StudySessionEntity],
        holidays: [HolidayEntity],
        prefs: StudyPreferences,
        tasks: [TaskEntity],
        exams: [ExamEntity]
    ) -> [BasicTimeSlot] {
        let calendar    = Calendar.current
        let today       = calendar.startOfDay(for: Date())
        let now         = Date()
        var result:     [BasicTimeSlot] = []
        let availMatrix = decodeAvailabilityMatrix(availabilityJSON)

        for offset in 0..<horizonDays {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            guard !isHoliday(day, holidays: holidays) else { continue }

            let weekday  = calendar.component(.weekday, from: day)
            let dayIndex = (weekday + 5) % 7

            for (startH, endH) in availableHourRanges(dayIndex: dayIndex, matrix: availMatrix) {
                guard let winStart = calendar.date(bySettingHour: startH, minute: 0, second: 0, of: day),
                      let winEnd   = calendar.date(bySettingHour: endH,   minute: 0, second: 0, of: day),
                      winStart < winEnd else { continue }

                let effectiveStart = offset == 0 ? max(winStart, now) : winStart
                guard effectiveStart < winEnd else { continue }

                var busy: [(Date, Date)] = []

                for bt in blocked {
                    guard let btDate = bt.date, calendar.isDate(btDate, inSameDayAs: day),
                          let s = bt.startTime, let e = bt.endTime else { continue }
                    if let bs = timeOnDay(s, day: day, calendar: calendar),
                       let be = timeOnDay(e, day: day, calendar: calendar), bs < be {
                        busy.append((bs, be))
                    }
                }
                for s in existing {
                    guard let st = s.startTime, let et = s.endTime,
                          calendar.isDate(st, inSameDayAs: day) else { continue }
                    busy.append((st, et))
                }
                for task in tasks {
                    guard let dueDate = task.dueDate, calendar.isDate(dueDate, inSameDayAs: day),
                          let sH = task.dueStartHour, let eH = task.dueEndHour else { continue }
                    if let bs = timeOnDay(sH, day: day, calendar: calendar),
                       let be = timeOnDay(eH, day: day, calendar: calendar), bs < be {
                        busy.append((bs, be))
                    }
                }
                for exam in exams {
                    guard let examDate = exam.examDate, calendar.isDate(examDate, inSameDayAs: day),
                          let sH = exam.startHour, let eH = exam.endHour else { continue }
                    if let bs = timeOnDay(sH, day: day, calendar: calendar),
                       let be = timeOnDay(eH, day: day, calendar: calendar), bs < be {
                        busy.append((bs, be))
                    }
                }

                busy.sort { $0.0 < $1.0 }

                var cursor = effectiveStart
                for (bs, be) in busy {
                    guard bs < winEnd && be > effectiveStart else { continue }
                    if cursor < bs {
                        let minutes = Int(min(bs, winEnd).timeIntervalSince(cursor) / 60)
                        if minutes >= prefs.minSessionMinutes {
                            result.append(BasicTimeSlot(startDate: cursor, availableMinutes: minutes))
                        }
                    }
                    cursor = max(cursor, be)
                }
                if cursor < winEnd {
                    let minutes = Int(winEnd.timeIntervalSince(cursor) / 60)
                    if minutes >= prefs.minSessionMinutes {
                        result.append(BasicTimeSlot(startDate: cursor, availableMinutes: minutes))
                    }
                }
            }
        }
        return result
    }

    private func decodeAvailabilityMatrix(_ json: String?) -> [Int: Set<Int>] {
        guard let json, let data = json.data(using: .utf8),
              let raw = try? JSONSerialization.jsonObject(with: data) as? [String: Bool]
        else { return [:] }
        var matrix: [Int: Set<Int>] = [:]
        for (key, available) in raw where available {
            let parts = key.split(separator: "-")
            guard parts.count == 2, let dayIndex = Int(parts[0]),
                  let hour = Int(parts[1]) else { continue }
            matrix[dayIndex, default: []].insert(hour)
        }
        return matrix
    }

    private func availableHourRanges(dayIndex: Int, matrix: [Int: Set<Int>]) -> [(Int, Int)] {
        guard !matrix.isEmpty else { return dayIndex < 5 ? [(9, 22)] : [] }
        guard let hours = matrix[dayIndex], !hours.isEmpty else { return [] }
        let sorted = hours.sorted()
        var ranges: [(Int, Int)] = []
        var rangeStart = sorted[0]
        var prev       = sorted[0]
        for hour in sorted.dropFirst() {
            if hour == prev + 1 { prev = hour }
            else { ranges.append((rangeStart, prev + 1)); rangeStart = hour; prev = hour }
        }
        ranges.append((rangeStart, prev + 1))
        return ranges
    }

    private func timeOnDay(_ time: Date, day: Date, calendar: Calendar) -> Date? {
        let comps = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: comps.hour ?? 0, minute: comps.minute ?? 0,
                             second: 0, of: day)
    }

    func isHoliday(_ date: Date, holidays: [HolidayEntity]) -> Bool {
        let cal = Calendar.current
        return holidays.contains { h in
            guard let start = h.startDate, let end = h.endDate else { return false }
            let day = cal.startOfDay(for: date)
            return day >= cal.startOfDay(for: start) && day <= cal.startOfDay(for: end)
        }
    }
}
