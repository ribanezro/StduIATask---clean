import Foundation

// MARK: - SchedulerExam

struct SchedulerExam {
    let id: UUID
    let subjectName: String
    let examDate: Date
}

// MARK: - IntelligentScheduler

struct IntelligentScheduler {

    // MARK: - Propietats

    let minSession = 30
    let maxSession = 120
    let maxDailyLoad = 360

    let weightUrgency: Double = 0.35
    let weightDifficulty: Double = 0.20
    let weightRemaining: Double = 0.15
    let weightHistorical: Double = 0.15
    let weightExamProximity: Double = 0.15

    private let slotLookahead = 5

    // MARK: - Generació de pla

    func generatePlan(
        tasks: [SchedulerTask],
        slots: [BasicTimeSlot],
        exams: [SchedulerExam],
        profile: UserLearningProfile
    ) -> [StudySession] {
        guard !tasks.isEmpty, !slots.isEmpty else { return [] }

        let referenceDate = Date()

        var scoredTasks: [ScoredTask] = tasks.map { task in
            ScoredTask(
                task: task,
                baseScore: computeBaseScore(
                    task: task,
                    allTasks: tasks,
                    exams: exams,
                    profile: profile,
                    ref: referenceDate
                ),
                remainingMinutes: task.remainingMinutes
            )
        }
        .sorted { a, b in
            if a.task.deadline != b.task.deadline {
                return a.task.deadline < b.task.deadline
            }

            if a.task.priority != b.task.priority {
                return a.task.priority > b.task.priority
            }

            if a.task.remainingMinutes != b.task.remainingMinutes {
                return a.task.remainingMinutes > b.task.remainingMinutes
            }

            return a.baseScore > b.baseScore
        }

        var workingSlots = slots.sorted { $0.startDate < $1.startDate }
        var sessions: [StudySession] = []
        var dailyMinutes: [Int: Int] = [:]
        var subjectDaySessions: [String: Int] = [:]

        let calendar = Calendar.current

        for index in 0..<scoredTasks.count {
            let cutoff = scoredTasks[index].task.deadline.addingTimeInterval(-2 * 3600)

            while scoredTasks[index].remainingMinutes >= minSession {
                var candidates: [(index: Int, score: Double)] = []

                for slotIndex in 0..<workingSlots.count {
                    guard candidates.count < slotLookahead else { break }

                    let slot = workingSlots[slotIndex]

                    guard slot.availableMinutes >= minSession else { continue }

                    let sessionStart = calendar.date(
                        byAdding: .minute,
                        value: slot.usedMinutes,
                        to: slot.startDate
                    ) ?? slot.startDate

                    if let notBefore = scoredTasks[index].task.notBefore,
                       sessionStart < notBefore {
                        continue
                    }

                    guard sessionStart < cutoff else { break }

                    let dayKey = calendar.ordinality(
                        of: .day,
                        in: .era,
                        for: sessionStart
                    ) ?? 0

                    let dayUsed = dailyMinutes[dayKey] ?? 0

                    guard dayUsed < maxDailyLoad else { continue }

                    let daysUntil = max(
                        0,
                        Int(scoredTasks[index].task.deadline.timeIntervalSince(sessionStart) / 86400)
                    )

                    let budget = StudySchedulerAlgorithm.proximityBudget(
                        daysUntilDeadline: daysUntil
                    )

                    let subjectDayKey = "\(scoredTasks[index].task.subjectName)-\(dayKey)"

                    guard budget > 0 && (subjectDaySessions[subjectDayKey] ?? 0) < budget else {
                        continue
                    }

                    let score = contextualScore(
                        scoredTasks[index],
                        slot: slot,
                        sessionStart: sessionStart,
                        sessions: sessions,
                        profile: profile,
                        dayUsed: dayUsed
                    )

                    candidates.append((slotIndex, score))
                }

                guard let best = candidates.max(by: { $0.score < $1.score }) else {
                    break
                }

                let bestSlotIndex = best.index
                let slot = workingSlots[bestSlotIndex]

                let sessionStart = calendar.date(
                    byAdding: .minute,
                    value: slot.usedMinutes,
                    to: slot.startDate
                ) ?? slot.startDate

                let dayKey = calendar.ordinality(
                    of: .day,
                    in: .era,
                    for: sessionStart
                ) ?? 0

                let dayUsed = dailyMinutes[dayKey] ?? 0
                let dailyLeft = maxDailyLoad - dayUsed

                let profileEstimate = profile.avgActualDurationBySubject[
                    scoredTasks[index].task.subjectName
                ]

                let estimatedDuration = max(
                    minSession,
                    profileEstimate ?? scoredTasks[index].remainingMinutes
                )

                let duration = min(
                    estimatedDuration,
                    slot.availableMinutes,
                    maxSession,
                    dailyLeft,
                    scoredTasks[index].remainingMinutes
                )

                guard duration >= minSession else {
                    break
                }

                sessions.append(
                    StudySession(
                        task: scoredTasks[index].task,
                        slot: slot,
                        durationMinutes: duration,
                        startDate: sessionStart
                    )
                )

                let subjectDayKey = "\(scoredTasks[index].task.subjectName)-\(dayKey)"

                subjectDaySessions[subjectDayKey, default: 0] += 1
                dailyMinutes[dayKey, default: 0] = dayUsed + duration

                scoredTasks[index].remainingMinutes -= duration
                workingSlots[bestSlotIndex].availableMinutes -= duration
                workingSlots[bestSlotIndex].usedMinutes += duration
            }
        }

        return sessions
    }

    // MARK: - Actualització de perfil

    func updateProfile(
        _ profile: inout UserLearningProfile,
        subjectName: String,
        sessionDate: Date,
        scheduledDurationMinutes: Int,
        wasCompleted: Bool,
        actualDurationMinutes: Int? = nil
    ) {
        let alpha = 0.3
        let hour = Calendar.current.component(.hour, from: sessionDate)
        let duration = actualDurationMinutes ?? scheduledDurationMinutes

        let previousProductivity = profile.productivityByHour[hour] ?? 0.5
        profile.productivityByHour[hour] =
            alpha * (wasCompleted ? 1.0 : 0.2) +
            (1 - alpha) * previousProductivity

        let previousCompletionRate = profile.completionRateBySubject[subjectName] ?? 0.5
        profile.completionRateBySubject[subjectName] =
            alpha * (wasCompleted ? 1.0 : 0.0) +
            (1 - alpha) * previousCompletionRate

        let previousDuration = Double(
            profile.avgActualDurationBySubject[subjectName] ?? scheduledDurationMinutes
        )

        profile.avgActualDurationBySubject[subjectName] =
            Int(alpha * Double(duration) + (1 - alpha) * previousDuration)

        if wasCompleted {
            profile.lastStudiedBySubject[subjectName] = sessionDate
            profile.totalCompletedSessions += 1
        }

        profile.save()
    }

    func updateProfile(
        _ profile: inout UserLearningProfile,
        session: StudySession,
        wasCompleted: Bool,
        actualDurationMinutes: Int? = nil
    ) {
        updateProfile(
            &profile,
            subjectName: session.task.subjectName,
            sessionDate: session.startDate,
            scheduledDurationMinutes: session.durationMinutes,
            wasCompleted: wasCompleted,
            actualDurationMinutes: actualDurationMinutes
        )
    }
}

// MARK: - Extensió de test

#if DEBUG
extension IntelligentScheduler {
    func testBaseScore(
        task: SchedulerTask,
        allTasks: [SchedulerTask],
        exams: [SchedulerExam],
        profile: UserLearningProfile,
        referenceDate: Date
    ) -> Double {
        computeBaseScore(
            task: task,
            allTasks: allTasks,
            exams: exams,
            profile: profile,
            ref: referenceDate
        )
    }

    func testEnergyAdjustment(
        task: SchedulerTask,
        slot: BasicTimeSlot,
        profile: UserLearningProfile
    ) -> Double {
        let sessionStart = Calendar.current.date(
            byAdding: .minute,
            value: slot.usedMinutes,
            to: slot.startDate
        ) ?? slot.startDate

        return energyAdjustment(
            task: task,
            slot: slot,
            sessionStart: sessionStart,
            profile: profile
        )
    }

    func testVarietyAdjustment(
        task: SchedulerTask,
        currentPlan: [StudySession]
    ) -> Double {
        varietyAdjustment(task: task, currentPlan: currentPlan)
    }
}
#endif

// MARK: - Puntuació

private extension IntelligentScheduler {

    struct ScoredTask {
        let task: SchedulerTask
        let baseScore: Double
        var remainingMinutes: Int
    }

    func computeBaseScore(
        task: SchedulerTask,
        allTasks: [SchedulerTask],
        exams: [SchedulerExam],
        profile: UserLearningProfile,
        ref: Date
    ) -> Double {
        let urgency = computeUrgency(task: task, ref: ref)
        let difficulty = computeDifficulty(task: task)
        let remainingTime = computeRemainingTime(task: task, allTasks: allTasks)
        let historical = computeHistoricalAdjustment(task: task, profile: profile)
        let examProximity = computeExamProximity(task: task, exams: exams, ref: ref)

        return
            weightUrgency * urgency +
            weightDifficulty * difficulty +
            weightRemaining * remainingTime +
            weightHistorical * historical +
            weightExamProximity * examProximity
    }

    func computeUrgency(task: SchedulerTask, ref: Date) -> Double {
        let days = task.deadline.timeIntervalSince(ref) / 86400

        if days <= 0 { return 1.0 }
        if days < 1 { return 0.9 }
        if days <= 3 { return 0.8 }
        if days <= 7 { return 0.6 }
        if days <= 14 { return 0.4 }
        if days <= 21 { return 0.25 }
        if days <= 35 { return 0.15 }

        return 0.1
    }

    func computeDifficulty(task: SchedulerTask) -> Double {
        switch task.priority {
        case 3:
            return 0.9
        case 2:
            return 0.6
        default:
            return 0.3
        }
    }

    func computeRemainingTime(
        task: SchedulerTask,
        allTasks: [SchedulerTask]
    ) -> Double {
        let maximumMinutes = allTasks.map { $0.remainingMinutes }.max() ?? 1

        guard maximumMinutes > 0 else {
            return 0
        }

        return Double(task.remainingMinutes) / Double(maximumMinutes)
    }

    func computeHistoricalAdjustment(
        task: SchedulerTask,
        profile: UserLearningProfile
    ) -> Double {
        profile.completionRateBySubject[task.subjectName] ?? 0.5
    }

    func computeExamProximity(
        task: SchedulerTask,
        exams: [SchedulerExam],
        ref: Date
    ) -> Double {
        let closestExamDays = exams
            .filter { $0.subjectName == task.subjectName }
            .map { $0.examDate.timeIntervalSince(ref) / 86400 }
            .filter { $0 > 0 }
            .min()

        guard let days = closestExamDays else {
            return 0.0
        }

        if days <= 3 { return 1.0 }
        if days <= 7 { return 0.8 }
        if days <= 14 { return 0.5 }
        if days <= 21 { return 0.3 }
        if days <= 35 { return 0.15 }

        return 0.0
    }

    func contextualScore(
        _ scored: ScoredTask,
        slot: BasicTimeSlot,
        sessionStart: Date,
        sessions: [StudySession],
        profile: UserLearningProfile,
        dayUsed: Int
    ) -> Double {
        scored.baseScore
            + energyAdjustment(
                task: scored.task,
                slot: slot,
                sessionStart: sessionStart,
                profile: profile
            )
            + varietyAdjustment(
                task: scored.task,
                currentPlan: sessions
            )
            + fatigueAdjustment(dayUsed: dayUsed)
            + preferenceAdjustment(
                task: scored.task,
                slot: slot,
                sessionStart: sessionStart,
                profile: profile
            )
    }

    func energyAdjustment(
        task: SchedulerTask,
        slot: BasicTimeSlot,
        sessionStart: Date,
        profile: UserLearningProfile
    ) -> Double {
        let hour = Calendar.current.component(.hour, from: sessionStart)
        let productivity = profile.productivityByHour[hour] ?? 0.5

        let hardTask = task.priority == 3
        let easyTask = task.priority == 1

        if productivity >= 0.7 && hardTask {
            return 0.2
        }

        if productivity < 0.4 && hardTask {
            return -0.3
        }

        if productivity < 0.4 && easyTask {
            return 0.1
        }

        return 0.0
    }

    func varietyAdjustment(
        task: SchedulerTask,
        currentPlan: [StudySession]
    ) -> Double {
        let recentSubjects = currentPlan.suffix(2).map { $0.task.subjectName }

        if recentSubjects.count == 2 &&
            recentSubjects.allSatisfy({ $0 == task.subjectName }) {
            return -0.25
        }

        if recentSubjects.last == task.subjectName {
            return -0.10
        }

        return 0.0
    }

    func fatigueAdjustment(dayUsed: Int) -> Double {
        Double(dayUsed) >= Double(maxDailyLoad) * 0.8 ? -0.2 : 0.0
    }

    func preferenceAdjustment(
        task: SchedulerTask,
        slot: BasicTimeSlot,
        sessionStart: Date,
        profile: UserLearningProfile
    ) -> Double {
        let hour = Calendar.current.component(.hour, from: sessionStart)
        let productivity = profile.productivityByHour[hour] ?? 0.5

        return productivity >= 0.7 ? 0.05 : 0.0
    }
}
