import Foundation
import CoreData
import Network

// MARK: - Models de resposta

struct ClaudeScheduleSession: Codable {
    let subjectName: String
    let taskName: String?
    let date: String
    let startTime: String
    let endTime: String
    let priorityScore: Double
    let reasoning: String
    let alternativesConsidered: [String]
}

struct ClaudeScheduleResponse: Codable {
    let sessions: [ClaudeScheduleSession]
    let summary: String
    let warnings: [String]
}

// MARK: - ScheduleGenerationService

@MainActor
final class ScheduleGenerationService {
    static let shared = ScheduleGenerationService()
    private init() {}

    // MARK: - Generació via IA

    func generate(daysAhead: Int) async throws -> String {
        let subjects = (try? SubjectRepository.shared.fetchAll()) ?? []
        let allTasks = TaskRepository.shared.fetchAll()
        let activeTasks = allTasks.filter { $0.isActive }
        let allExams = ExamRepository.shared.fetchAll()
        let upcomingExams = allExams.filter { ($0.examDate ?? .distantPast) > Date() }
        let blockedTimes = (try? BlockedTimeRepository.shared.fetchAll()) ?? []
        let holidays = (try? HolidayRepository.shared.fetchAll()) ?? []
        let allSessions = (try? StudySessionRepository.shared.fetchAll()) ?? []
        let user = UserRepository.shared.user
        let prefs = user?.studyPreferences ?? .defaults
        let avail = user?.weeklyAvailability ?? .defaults
        let maxDailyHours = prefs.maxDailyStudyHours
        let sessionDurationMinutes = prefs.sessionDurationMinutes
        let minSessionMinutes = prefs.minSessionMinutes
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let dateDF = DateFormatter()
        dateDF.dateFormat = "yyyy-MM-dd"
        dateDF.locale = Locale(identifier: "en_US_POSIX")
        var availableSlots: [[String: Any]] = []
        for dayOffset in 0..<daysAhead {
            guard let day = cal.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            let calWeekday = cal.component(.weekday, from: day)
            let dayAvailSlots = avail.slots(for: calWeekday)
            guard !dayAvailSlots.isEmpty else { continue }
            let isHoliday = holidays.contains { h in
                guard let s = h.startDate, let e = h.endDate else { return false }
                let ds = cal.startOfDay(for: day)
                return ds >= cal.startOfDay(for: s) && ds <= cal.startOfDay(for: e)
            }
            guard !isHoliday else { continue }
            let dayBlockedRanges: [(Int, Int)] = blockedTimes.compactMap { bt in
                guard let btDate = bt.date, cal.isDate(btDate, inSameDayAs: day) else { return nil }
                guard let s = bt.startTime, let e = bt.endTime else { return nil }
                return (cal.component(.hour, from: s), cal.component(.hour, from: e))
            }
            let dateStr = dateDF.string(from: day)
            var dayMinutes = 0
            let maxDayMinutes = Int(maxDailyHours * 60)
            for slotPair in dayAvailSlots {
                guard slotPair.count == 2, slotPair[0] < slotPair[1] else { continue }
                var freeRanges = [(slotPair[0], slotPair[1])]
                for (bS, bE) in dayBlockedRanges.sorted(by: { $0.0 < $1.0 }) {
                    var next = [(Int, Int)]()
                    for (rS, rE) in freeRanges {
                        if bE <= rS || bS >= rE { next.append((rS, rE)) }
                        else {
                            if rS < bS { next.append((rS, bS)) }
                            if bE < rE { next.append((bE, rE)) }
                        }
                    }
                    freeRanges = next
                }
                for (rS, rE) in freeRanges {
                    let available = min((rE - rS) * 60, maxDayMinutes - dayMinutes)
                    guard available >= minSessionMinutes else { continue }
                    availableSlots.append(["date": dateStr, "startTime": String(format: "%02d:00", rS), "availableMinutes": available] as [String: Any])
                    dayMinutes += available
                    if dayMinutes >= maxDayMinutes { break }
                }
                if dayMinutes >= maxDayMinutes { break }
            }
        }
        let subjectsPayload: [[String: Any]] = subjects.map {
            ["name": $0.name ?? "", "weeklyHours": $0.credits] as [String: Any]
        }
        let now = Date()
        let tasksPayload: [[String: Any]] = activeTasks.prefix(20).map { task in
            let dueStr = task.dueDate.map { dateDF.string(from: $0) } ?? ""
            let daysUntil = task.daysUntilDue ?? 0
            let priority: String
            switch task.priorityEnum {
            case .high:   priority = "high"
            case .medium: priority = "medium"
            case .low:    priority = "low"
            }
            let completedCount = allSessions.filter { $0.task?.id == task.id && $0.isCompleted }.count
            return [
                "title": task.name ?? "",
                "subjectName": task.subject?.name ?? "",
                "dueDate": dueStr,
                "daysUntilDue": daysUntil,
                "estimatedHours": task.estimatedHours,
                "priority": priority,
                "completedSessionsCount": completedCount
            ] as [String: Any]
        }
        let examsPayload: [[String: Any]] = upcomingExams.prefix(10).map { exam in
            let examDateStr = exam.examDate.map { dateDF.string(from: $0) } ?? ""
            let daysUntil = exam.examDate.flatMap { cal.dateComponents([.day], from: now, to: $0).day } ?? 0
            let weight: Double
            if let notes = exam.notes, notes.hasPrefix("Pes:"),
               let pctStr = notes.components(separatedBy: ":").last?
                   .trimmingCharacters(in: .whitespaces)
                   .replacingOccurrences(of: "%", with: ""),
               let pct = Double(pctStr) {
                weight = pct
            } else {
                weight = 0
            }
            return [
                "subjectName": exam.examSubject?.name ?? "",
                "examDate": examDateStr,
                "examType": exam.type ?? "other",
                "daysUntilExam": daysUntil,
                "weight": weight
            ] as [String: Any]
        }
        let prefsPayload: [String: Any] = [
            "maxDailyHours": maxDailyHours,
            "sessionDurationMinutes": sessionDurationMinutes,
            "minSessionMinutes": minSessionMinutes,
            "weeklyStudyHoursPerSubject": prefs.weeklyStudyHoursPerSubject
        ]
        let sessionsPerWeek = max(1, Int(ceil(prefs.weeklyStudyHoursPerSubject * 60.0 / Double(sessionDurationMinutes))))
        let generalStudyPayload: [[String: Any]] = subjects.compactMap { subject in
            guard let name = subject.name, !name.isEmpty else { return nil }
            let sessionsTarget = max(1, Int(ceil(Double(sessionsPerWeek) * Double(daysAhead) / 7.0)))
            return ["subjectName": name, "sessionsTarget": sessionsTarget] as [String: Any]
        }
        let availabilityPayload: [String: Any] = [
            "monday":    avail.monday,
            "tuesday":   avail.tuesday,
            "wednesday": avail.wednesday,
            "thursday":  avail.thursday,
            "friday":    avail.friday,
            "saturday":  avail.saturday,
            "sunday":    avail.sunday
        ]
        let payload: [String: Any] = [
            "subjects": subjectsPayload,
            "tasks": tasksPayload,
            "exams": examsPayload,
            "generalStudyItems": generalStudyPayload,
            "availableSlots": availableSlots,
            "weeklyAvailability": availabilityPayload,
            "preferences": prefsPayload,
            "generationPeriodDays": daysAhead
        ]
        guard let payloadData = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
              let jsonPayloadString = String(data: payloadData, encoding: .utf8) else {
            throw NSError(domain: "ScheduleGenerationService", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Error en serialitzar les dades"])
        }
        let localeId = Locale.current.identifier
        let responseLang = localeId.hasPrefix("ca") ? "Catalan" : (localeId.hasPrefix("es") ? "Spanish" : "English")
        let systemPrompt = """
You are an expert academic schedule optimizer for university students.
SCHEDULING RULES:
Apply a proximity-based load curve for both tasks and exams. For tasks: use estimatedHours as the total time budget for that task — never assign more sessions than estimatedHours allows. Distribute task sessions using this daily cap per subject: more than 14 days to deadline allows 1 session per day, 8 to 14 days allows 2 per day, 3 to 7 days allows 3 per day, 1 to 2 days allows 4 per day, deadline day gets 0 sessions. If deadline is today assign one urgent session immediately with reasoning "Entrega avui — sessió urgent".

For exams: start preparation based on examType. Final exams (type contains "final") start 21 days before with total preparation of subjectWeeklyHours multiplied by 3 hours minimum 15 hours. Parcial exams (type contains "parcial", "midterm", or "partial") start 14 days before with total preparation of subjectWeeklyHours multiplied by 1.5 hours minimum 8 hours. Other exams start 10 days before with subjectWeeklyHours multiplied by 1.0 hours minimum 4 hours. Apply the same proximity daily cap within the preparation window. Progressively increase the number of sessions per day as the exam approaches within that window. Never schedule on the exam day itself. Add a lighter review session the day before each exam.

For estimated hours: the estimatedHours field is the most important input for task scheduling. Always respect it as the absolute maximum. If estimatedHours is not provided assume 2 hours for low priority, 4 hours for medium priority, 6 hours for high priority.

Respect maxDailyHours from preferences. If not set assume 6 hours maximum per day. Never artificially limit sessions below what preferences allow.

For EVERY item in generalStudyItems you MUST schedule exactly sessionsTarget sessions spread evenly across the period with taskName set to null. These are mandatory and cannot be omitted.

After all priority sessions are assigned fill any remaining available slots with general review sessions for the subject with the least accumulated study time. Set taskName to null and reasoning to "General review — filling available slot" for these filler sessions.

Never schedule any session after its task deadline or on its exam date. Never exceed the daily subject budget. Never exceed estimatedHours for any task. If two items have equal priority prefer the one with fewer completedSessionsCount.

CRITICAL RULE: The user has provided their exact weekly availability in the weeklyAvailability field of the payload. Each day has an array of time windows as [startHour, endHour] in 24h format. You MUST only schedule sessions within these exact windows. Monday availability [[9,13],[15,21]] means you can only schedule on Mondays between 09:00-13:00 or 15:00-21:00. An empty array means the user is completely unavailable that day. Never schedule outside these windows under any circumstances. The availableSlots array already respects these windows but the weeklyAvailability field is the ground truth — if there is any conflict between the two always use weeklyAvailability as the authority. Any session scheduled outside weeklyAvailability is invalid and must not appear in your response.

- Respond ONLY with valid JSON matching this exact structure, with absolutely no other text before or after the JSON:
{
  "sessions": [
    {
      "subjectName": "string",
      "taskName": "string or null",
      "date": "yyyy-MM-dd",
      "startTime": "HH:mm",
      "endTime": "HH:mm",
      "priorityScore": 0.0,
      "reasoning": "string",
      "alternativesConsidered": ["string"]
    }
  ],
  "summary": "string",
  "warnings": ["string"]
}
- All reasoning, summary, and warnings fields must be written in \(responseLang).
"""
        let userMessage: [String: Any] = [
            "role": "user",
            "content": "Generate the optimal study schedule for the next \(daysAhead) days using this data:\n\(jsonPayloadString)"
        ]
        let stream = try await AnthropicService.shared.sendMessage(
            system: systemPrompt,
            messages: [userMessage],
            tools: []
        )
        var responseString = ""
        for try await chunk in stream {
            if case .text(let delta) = chunk {
                responseString += delta
            }
        }
        let decoder = JSONDecoder()
        var claudeResponse: ClaudeScheduleResponse?
        if let data = responseString.data(using: .utf8),
           let parsed = try? decoder.decode(ClaudeScheduleResponse.self, from: data) {
            claudeResponse = parsed
        } else if let firstBrace = responseString.firstIndex(of: "{"),
                  let lastBrace = responseString.lastIndex(of: "}") {
            let jsonSubstring = String(responseString[firstBrace...lastBrace])
            if let data = jsonSubstring.data(using: .utf8),
               let parsed = try? decoder.decode(ClaudeScheduleResponse.self, from: data) {
                claudeResponse = parsed
            }
        }
        guard let response = claudeResponse else {
            let preview = String(responseString.prefix(200))
            throw NSError(domain: "ScheduleGenerationService", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "No s'ha pogut processar la resposta de la IA: \(preview)"])
        }
        let context = PersistenceController.shared.container.viewContext
        let deleteFuture = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        deleteFuture.predicate = NSPredicate(format: "isCompleted == NO AND startTime > %@", Date() as NSDate)
        let toDelete = (try? context.fetch(deleteFuture)) ?? []
        toDelete.forEach { context.delete($0) }
        try? context.save()
        let timeDF = DateFormatter()
        timeDF.dateFormat = "HH:mm"
        timeDF.locale = Locale(identifier: "en_US_POSIX")
        var createdCount = 0
        for session in response.sessions {
            guard let parsedDate = dateDF.date(from: session.date) else { continue }
            guard let parsedStart = timeDF.date(from: session.startTime) else { continue }
            let startComps = cal.dateComponents([.hour, .minute], from: parsedStart)
            guard let startDate = cal.date(bySettingHour: startComps.hour ?? 0,
                                           minute: startComps.minute ?? 0,
                                           second: 0, of: parsedDate) else { continue }
            let sessionWeekday = cal.component(.weekday, from: parsedDate)
            let dayAvailWindows = avail.slots(for: sessionWeekday)
            let sessionStartHour = startComps.hour ?? 0
            guard dayAvailWindows.contains(where: { w in
                w.count == 2 && sessionStartHour >= w[0] && sessionStartHour < w[1]
            }) else { continue }
            let endDate: Date
            if let parsedEnd = timeDF.date(from: session.endTime) {
                let endComps = cal.dateComponents([.hour, .minute], from: parsedEnd)
                endDate = cal.date(bySettingHour: endComps.hour ?? 0,
                                   minute: endComps.minute ?? 0,
                                   second: 0, of: parsedDate) ?? cal.date(byAdding: .minute, value: sessionDurationMinutes, to: startDate)!
            } else {
                endDate = cal.date(byAdding: .minute, value: sessionDurationMinutes, to: startDate)!
            }
            guard let subject = subjects.first(where: {
                $0.name?.lowercased() == session.subjectName.lowercased()
            }) else { continue }
            let linkedTask: TaskEntity? = session.taskName.flatMap { tName in
                activeTasks.first { $0.subject?.objectID == subject.objectID && ($0.name?.lowercased() == tName.lowercased()) }
            }
            StudySessionRepository.shared.add(
                subject: subject,
                task: linkedTask,
                startTime: startDate,
                endTime: endDate,
                desc: session.reasoning,
                source: .algorithm
            )
            createdCount += 1
        }
        NotificationCenter.default.post(name: .studiaDataDidChange, object: nil,
                                        userInfo: ["entity": "scheduleGeneratorTool"])
        var result = response.summary + "\n"
        if localeId.hasPrefix("ca") {
            result += "\(createdCount) sessions creades."
        } else if localeId.hasPrefix("es") {
            result += "\(createdCount) sesiones creadas."
        } else {
            result += "\(createdCount) sessions created."
        }
        if !response.warnings.isEmpty {
            result += "\n" + response.warnings.joined(separator: "\n")
        }
        return result
    }

    // MARK: - Fallback local

    func generateFallback(daysAhead: Int) -> String {
        let tasks = TaskRepository.shared.fetchAll()
        let exams = ExamRepository.shared.fetchAll()
        let blocked = (try? BlockedTimeRepository.shared.fetchAll()) ?? []
        let existing = (try? StudySessionRepository.shared.fetchAll()) ?? []
        let holidays = (try? HolidayRepository.shared.fetchAll()) ?? []
        let user = UserRepository.shared.user
        let prefs = user?.studyPreferences ?? .defaults
        let avail = user?.weeklyAvailability ?? .defaults
        let input = SchedulerInput(
            tasks: tasks, exams: exams, blockedTimes: blocked,
            existingSessions: existing, preferences: prefs,
            availability: avail, holidays: holidays,
            horizonDays: daysAhead
        )
        let result = StudySchedulerAlgorithm.run(input)
        StudySessionRepository.shared.applyAlgorithmResult(result.proposals)
        NotificationCenter.default.post(name: .studiaDataDidChange, object: nil,
                                        userInfo: ["entity": "scheduleGeneratorTool"])
        let uniqueDays = Set(result.proposals.map { Calendar.current.startOfDay(for: $0.startTime) }).count
        var summary = "✅ Horari generat amb l'algoritme local: \(result.proposals.count) sessions en \(uniqueDays) dies."
        if !result.warnings.isEmpty {
            summary += "\n⚠️ " + result.warnings.prefix(3).joined(separator: "\n⚠️ ")
        }
        return summary
    }

    // MARK: - Punt d'entrada

    func generateBest(daysAhead: Int) async -> String {
        guard AnthropicService.shared.hasAPIKey else {
            return generateFallback(daysAhead: daysAhead)
        }
        let isConnected = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            let monitor = NWPathMonitor()
            monitor.pathUpdateHandler = { path in
                continuation.resume(returning: path.status == .satisfied)
                monitor.cancel()
            }
            monitor.start(queue: DispatchQueue.global())
        }
        guard isConnected else {
            return generateFallback(daysAhead: daysAhead)
        }
        do {
            return try await generate(daysAhead: daysAhead)
        } catch {
            let fallback = generateFallback(daysAhead: daysAhead)
            let localeId = Locale.current.identifier
            let note: String
            if localeId.hasPrefix("ca") {
                note = "\n\n⚠️ La IA no estava disponible. S'ha utilitzat l'algoritme local."
            } else if localeId.hasPrefix("es") {
                note = "\n\n⚠️ La IA no estaba disponible. Se ha utilizado el algoritmo local."
            } else {
                note = "\n\n⚠️ AI was unavailable. The local algorithm was used instead."
            }
            return fallback + note
        }
    }
}
