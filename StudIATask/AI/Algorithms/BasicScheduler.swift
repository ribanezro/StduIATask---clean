import Foundation

// MARK: - SchedulerTask

struct SchedulerTask {
    let id: UUID
    let title: String
    let subjectName: String
    let deadline: Date
    let priority: Int
    var remainingMinutes: Int
    let notBefore: Date?

    init(
        id: UUID,
        title: String,
        subjectName: String,
        deadline: Date,
        priority: Int,
        remainingMinutes: Int,
        notBefore: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.subjectName = subjectName
        self.deadline = deadline
        self.priority = priority
        self.remainingMinutes = remainingMinutes
        self.notBefore = notBefore
    }
}

// MARK: - BasicTimeSlot

struct BasicTimeSlot {
    let id: UUID
    let startDate: Date
    var availableMinutes: Int
    var usedMinutes: Int

    init(
        id: UUID = UUID(),
        startDate: Date,
        availableMinutes: Int,
        usedMinutes: Int = 0
    ) {
        self.id = id
        self.startDate = startDate
        self.availableMinutes = availableMinutes
        self.usedMinutes = usedMinutes
    }
}

// MARK: - StudySession

struct StudySession {
    let task: SchedulerTask
    let slot: BasicTimeSlot
    let durationMinutes: Int
    let startDate: Date
}

// MARK: - BasicScheduler

struct BasicScheduler {

    private let minSession = 30
    private let maxSession = 120

    // MARK: - Generació de pla

    func generatePlan(tasks: [SchedulerTask], slots: [BasicTimeSlot]) -> [StudySession] {
        guard !tasks.isEmpty, !slots.isEmpty else { return [] }

        let sortedTasks = sortTasks(tasks)
        var workingSlots = slots.sorted { $0.startDate < $1.startDate }

        return assignSessions(sortedTasks: sortedTasks, slots: &workingSlots)
    }

    // MARK: - Privat

    private func sortTasks(_ tasks: [SchedulerTask]) -> [SchedulerTask] {
        tasks.sorted { a, b in
            if a.deadline != b.deadline {
                return a.deadline < b.deadline
            }

            if a.priority != b.priority {
                return a.priority > b.priority
            }

            if a.remainingMinutes != b.remainingMinutes {
                return a.remainingMinutes > b.remainingMinutes
            }

            let aNotBefore = a.notBefore ?? .distantPast
            let bNotBefore = b.notBefore ?? .distantPast

            return aNotBefore < bNotBefore
        }
    }

    private func assignSessions(
        sortedTasks: [SchedulerTask],
        slots: inout [BasicTimeSlot]
    ) -> [StudySession] {
        var sessions: [StudySession] = []
        let calendar = Calendar.current

        var subjectDailySessions: [String: [Int: Int]] = [:]

        for var task in sortedTasks {
            guard task.remainingMinutes > 0 else { continue }

            let cutoff = task.deadline.addingTimeInterval(-2 * 3600)
            var slotIndex = 0

            while task.remainingMinutes > 0 && slotIndex < slots.count {
                guard task.remainingMinutes >= minSession else { break }

                if slots[slotIndex].availableMinutes < minSession {
                    slotIndex += 1
                    continue
                }

                let sessionStart = calendar.date(
                    byAdding: .minute,
                    value: slots[slotIndex].usedMinutes,
                    to: slots[slotIndex].startDate
                ) ?? slots[slotIndex].startDate

                if let notBefore = task.notBefore, sessionStart < notBefore {
                    slotIndex += 1
                    continue
                }

                guard sessionStart < cutoff else {
                    break
                }

                let daysUntil = max(
                    0,
                    Int(task.deadline.timeIntervalSince(sessionStart) / 86400)
                )

                let budget = StudySchedulerAlgorithm.proximityBudget(
                    daysUntilDeadline: daysUntil
                )

                let dayOrdinal = calendar.ordinality(
                    of: .day,
                    in: .era,
                    for: sessionStart
                ) ?? 0

                let todayCount = subjectDailySessions[task.subjectName]?[dayOrdinal] ?? 0

                guard budget > 0 && todayCount < budget else {
                    slotIndex += 1
                    continue
                }

                let maxBeforeCutoff = max(
                    0,
                    Int(cutoff.timeIntervalSince(sessionStart) / 60)
                )

                let duration = min(
                    task.remainingMinutes,
                    slots[slotIndex].availableMinutes,
                    maxSession,
                    maxBeforeCutoff
                )

                guard duration >= minSession else {
                    slotIndex += 1
                    continue
                }

                sessions.append(
                    StudySession(
                        task: task,
                        slot: slots[slotIndex],
                        durationMinutes: duration,
                        startDate: sessionStart
                    )
                )

                subjectDailySessions[task.subjectName, default: [:]][dayOrdinal, default: 0] += 1

                task.remainingMinutes -= duration
                slots[slotIndex].availableMinutes -= duration
                slots[slotIndex].usedMinutes += duration

                if slots[slotIndex].availableMinutes < minSession {
                    slotIndex += 1
                }
            }
        }

        return sessions
    }
}
