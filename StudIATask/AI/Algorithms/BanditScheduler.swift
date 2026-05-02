import Foundation

// MARK: - BanditState

struct BanditState: Codable {
    var Q: [String: Double] = [:]
    var n: [String: Int] = [:]
    var N: Int = 0

    private static let defaultsKey = "banditSchedulerState_v1"

    // MARK: - Persistència

    static func load() -> BanditState {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let state = try? JSONDecoder().decode(BanditState.self, from: data)
        else {
            return BanditState()
        }

        return state
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: BanditState.defaultsKey)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: defaultsKey)
    }
}

// MARK: - BanditScheduler

struct BanditScheduler {

    private let minSession: Int = 30
    private let maxSession: Int = 120
    private let explorationConstant: Double = 1.4
    private let rewardAlpha: Double = 0.3

    // MARK: - Generació de pla

    func generatePlan(
        tasks: [SchedulerTask],
        slots: [BasicTimeSlot],
        maxDailyLoadMinutes: Int = 180
    ) -> [StudySession] {
        guard !tasks.isEmpty, !slots.isEmpty else { return [] }

        var state = BanditState.load()
        var workingTasks = tasks
        var workingSlots = slots.sorted { $0.startDate < $1.startDate }

        var sessions: [StudySession] = []
        var dailyMinutes: [Int: Int] = [:]
        var subjectDaySessions: [String: Int] = [:]

        let calendar = Calendar.current

        for slotIndex in 0..<workingSlots.count {
            guard workingSlots[slotIndex].availableMinutes >= minSession else { continue }

            while workingSlots[slotIndex].availableMinutes >= minSession {
                let sessionStart = calendar.date(
                    byAdding: .minute,
                    value: workingSlots[slotIndex].usedMinutes,
                    to: workingSlots[slotIndex].startDate
                ) ?? workingSlots[slotIndex].startDate

                let dayKey = calendar.ordinality(
                    of: .day,
                    in: .era,
                    for: sessionStart
                ) ?? 0

                let dayUsed = dailyMinutes[dayKey] ?? 0
                guard dayUsed < maxDailyLoadMinutes else { break }

                let hour = calendar.component(.hour, from: sessionStart)
                let bucket = hour / 2

                let eligible = workingTasks.indices.filter { index in
                    let task = workingTasks[index]

                    guard task.remainingMinutes >= minSession else {
                        return false
                    }

                    if let notBefore = task.notBefore, sessionStart < notBefore {
                        return false
                    }

                    guard sessionStart < task.deadline.addingTimeInterval(-2 * 3600) else {
                        return false
                    }

                    let daysUntil = max(
                        0,
                        Int(task.deadline.timeIntervalSince(sessionStart) / 86400)
                    )

                    let budget = StudySchedulerAlgorithm.proximityBudget(
                        daysUntilDeadline: daysUntil
                    )

                    let subjectDayKey = "\(task.subjectName)-\(dayKey)"

                    return budget > 0 && (subjectDaySessions[subjectDayKey] ?? 0) < budget
                }

                guard !eligible.isEmpty else { break }

                let bestIndex = ucb1Select(
                    eligibleIndices: eligible,
                    tasks: workingTasks,
                    hourBucket: bucket,
                    state: state
                )

                let dailyRemaining = maxDailyLoadMinutes - dayUsed

                let duration = min(
                    workingTasks[bestIndex].remainingMinutes,
                    workingSlots[slotIndex].availableMinutes,
                    maxSession,
                    dailyRemaining
                )

                guard duration >= minSession else { break }

                sessions.append(
                    StudySession(
                        task: workingTasks[bestIndex],
                        slot: workingSlots[slotIndex],
                        durationMinutes: duration,
                        startDate: sessionStart
                    )
                )

                let arm = armKey(
                    subjectName: workingTasks[bestIndex].subjectName,
                    hourBucket: bucket
                )

                let subjectDayKey = "\(workingTasks[bestIndex].subjectName)-\(dayKey)"

                subjectDaySessions[subjectDayKey, default: 0] += 1
                dailyMinutes[dayKey, default: 0] += duration

                state.n[arm, default: 0] += 1
                state.N += 1

                workingTasks[bestIndex].remainingMinutes -= duration
                workingSlots[slotIndex].availableMinutes -= duration
                workingSlots[slotIndex].usedMinutes += duration
            }
        }

        state.save()
        return sessions
    }

    // MARK: - Actualització de recompensa

    func updateReward(subjectName: String, hour: Int, wasCompleted: Bool) {
        var state = BanditState.load()

        let key = armKey(subjectName: subjectName, hourBucket: hour / 2)
        let previous = state.Q[key] ?? 0.5

        state.Q[key] =
            rewardAlpha * (wasCompleted ? 1.0 : 0.0) +
            (1 - rewardAlpha) * previous

        state.save()
    }

    // MARK: - UCB1

    private func ucb1Select(
        eligibleIndices: [Int],
        tasks: [SchedulerTask],
        hourBucket: Int,
        state: BanditState
    ) -> Int {
        var bestIndex = eligibleIndices[0]

        var bestScore = ucb1Score(
            for: tasks[bestIndex].subjectName,
            hourBucket: hourBucket,
            state: state
        )

        for index in eligibleIndices.dropFirst() {
            let score = ucb1Score(
                for: tasks[index].subjectName,
                hourBucket: hourBucket,
                state: state
            )

            let betterScore = score > bestScore
            let sameScore = score == bestScore
            let earlierDeadline = tasks[index].deadline < tasks[bestIndex].deadline
            let sameDeadline = tasks[index].deadline == tasks[bestIndex].deadline
            let moreRemaining = tasks[index].remainingMinutes > tasks[bestIndex].remainingMinutes

            if betterScore ||
                (sameScore && earlierDeadline) ||
                (sameScore && sameDeadline && moreRemaining) {
                bestScore = score
                bestIndex = index
            }
        }

        return bestIndex
    }

    private func ucb1Score(
        for subjectName: String,
        hourBucket: Int,
        state: BanditState
    ) -> Double {
        let key = armKey(subjectName: subjectName, hourBucket: hourBucket)
        let visits = state.n[key] ?? 0

        guard visits > 0, state.N > 0 else {
            return .infinity
        }

        let averageReward = state.Q[key] ?? 0.5

        return averageReward +
            explorationConstant * sqrt(log(Double(state.N)) / Double(visits))
    }

    private func armKey(subjectName: String, hourBucket: Int) -> String {
        "\(subjectName)\u{0}\(hourBucket)"
    }
}
