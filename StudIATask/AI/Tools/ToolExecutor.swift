import Foundation
import CoreData

// MARK: - ToolExecutor

@MainActor
final class ToolExecutor {
    static let shared = ToolExecutor()
    private init() {}

    func execute(toolName: String, input: [String: Any]) async -> String {
        switch toolName {
        case "taskTool":              return handleTask(input: input)
        case "subjectTool":           return handleSubject(input: input)
        case "examTool":              return handleExam(input: input)
        case "holidayTool":           return handleHoliday(input: input)
        case "blockedTimeTool":       return handleBlockedTime(input: input)
        case "studySessionTool":      return handleStudySession(input: input)
        case "scheduleGeneratorTool": return handleScheduleGenerator(input: input)
        default:                      return "Unknown tool: \(toolName)"
        }
    }

    // MARK: - taskTool

    private func handleTask(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "create":
            guard let title = input["title"] as? String, !title.isEmpty else {
                return "El títol de la tasca és obligatori."
            }
            guard let subjectName = input["subjectName"] as? String,
                  let subjects = try? SubjectRepository.shared.fetchAll(),
                  let subject = subjects.first(where: { $0.name?.lowercased() == subjectName.lowercased() }) else {
                let available = (try? SubjectRepository.shared.fetchAll())?.compactMap { $0.name }.joined(separator: ", ") ?? ""
                return "Assignatura no trobada. Disponibles: \(available.isEmpty ? "cap" : available)"
            }
            var dueDate: Date?
            if let s = input["dueDate"] as? String {
                let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"
                dueDate = df.date(from: s)
            }
            let priority: Int16
            switch (input["priority"] as? String)?.lowercased() {
            case "low":  priority = 0
            case "high": priority = 2
            default:     priority = 1
            }
            TaskRepository.shared.create(name: title, subject: subject, dueDate: dueDate, priority: priority)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "taskTool"])
            let df = DateFormatter(); df.dateStyle = .medium; df.locale = Locale(identifier: "ca_ES")
            var msg = "✅ Tasca '\(title)' creada per a \(subject.name ?? subjectName)"
            if let d = dueDate { msg += ", venciment: \(df.string(from: d))" }
            return msg
        case "list":
            let tasks = TaskRepository.shared.fetchAll().filter { $0.isActive }
            guard !tasks.isEmpty else { return "Cap tasca activa." }
            let df = DateFormatter(); df.dateStyle = .short; df.locale = Locale(identifier: "ca_ES")
            return tasks.prefix(15).map { t -> String in
                var line = "• \(t.name ?? "?")"
                if let s = t.subject?.name { line += " [\(s)]" }
                if let d = t.dueDate { line += " · \(df.string(from: d))" }
                return line
            }.joined(separator: "\n")
        case "complete":
            guard let idStr = input["taskId"] as? String,
                  let uuid = UUID(uuidString: idStr),
                  let task = TaskRepository.shared.fetchById(uuid) else {
                return "Tasca no trobada. Proporciona un taskId vàlid."
            }
            TaskRepository.shared.update(task: task, status: .completed)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "taskTool"])
            return "✅ Tasca '\(task.name ?? idStr)' marcada com a completada."
        case "delete":
            guard let idStr = input["taskId"] as? String,
                  let uuid = UUID(uuidString: idStr),
                  let task = TaskRepository.shared.fetchById(uuid) else {
                return "Tasca no trobada. Proporciona un taskId vàlid."
            }
            let name = task.name ?? idStr
            TaskRepository.shared.delete(task)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "taskTool"])
            return "🗑️ Tasca '\(name)' eliminada."
        default:
            return "Acció desconeguda: \(action). Opcions: create, list, complete, delete."
        }
    }

    // MARK: - subjectTool

    private func handleSubject(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "create":
            guard let name = input["name"] as? String, !name.isEmpty else {
                return "El nom de l'assignatura és obligatori."
            }
            let colorHex = (input["colorHex"] as? String) ?? "#FC9939"
            SubjectRepository.shared.add(name: name, colorHex: colorHex, teacher: nil, semester: nil, courseYear: 1)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "subjectTool"])
            return "✅ Assignatura '\(name)' creada."
        case "list":
            guard let subjects = try? SubjectRepository.shared.fetchAll() else {
                return "Error en obtenir les assignatures."
            }
            guard !subjects.isEmpty else { return "Cap assignatura creada encara." }
            return subjects.compactMap { $0.name }.joined(separator: "\n")
        default:
            return "Acció desconeguda: \(action). Opcions: create, list."
        }
    }

    // MARK: - examTool

    private func handleExam(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "create":
            guard let title = input["title"] as? String, !title.isEmpty else {
                return "El títol de l'examen és obligatori."
            }
            guard let subjectName = input["subjectName"] as? String,
                  let subjects = try? SubjectRepository.shared.fetchAll(),
                  let subject = subjects.first(where: { $0.name?.lowercased() == subjectName.lowercased() }) else {
                return "Assignatura no trobada."
            }
            guard let examDateStr = input["examDate"] as? String else {
                return "La data de l'examen és obligatòria (yyyy-MM-dd)."
            }
            let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"
            guard let examDate = df.date(from: examDateStr) else {
                return "Format de data invàlid. Usa yyyy-MM-dd."
            }
            let notes: String? = (input["weight"] as? Double).map { "Pes: \(Int($0))%" }
            ExamRepository.shared.add(name: title, examDate: examDate, startHour: nil, endHour: nil,
                                      type: nil, location: nil, grade: nil, notes: notes, subject: subject)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "examTool"])
            df.dateStyle = .medium; df.locale = Locale(identifier: "ca_ES")
            return "✅ Examen '\(title)' per a \(subject.name ?? subjectName) el \(df.string(from: examDate))."
        case "list":
            let exams = ExamRepository.shared.fetchAll().filter { ($0.examDate ?? .distantPast) >= Date() }
            guard !exams.isEmpty else { return "Cap examen pròxim." }
            let df = DateFormatter(); df.dateStyle = .medium; df.locale = Locale(identifier: "ca_ES")
            return exams.prefix(10).map { e -> String in
                var line = "• \(e.name ?? "?")"
                if let d = e.examDate { line += " – \(df.string(from: d))" }
                if let s = e.examSubject?.name { line += " (\(s))" }
                return line
            }.joined(separator: "\n")
        default:
            return "Acció desconeguda: \(action). Opcions: create, list."
        }
    }

    // MARK: - holidayTool

    private func handleHoliday(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "create":
            guard let name = input["name"] as? String, !name.isEmpty else {
                return "El nom del període festiu és obligatori."
            }
            guard let startStr = input["startDate"] as? String,
                  let endStr   = input["endDate"]   as? String else {
                return "startDate i endDate són obligatoris (yyyy-MM-dd)."
            }
            let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"
            guard let startDate = df.date(from: startStr),
                  let endDate   = df.date(from: endStr) else {
                return "Format de data invàlid. Usa yyyy-MM-dd."
            }
            do {
                let holiday = try HolidayRepository.shared.createHoliday(name: name, startDate: startDate, endDate: endDate)
                df.dateStyle = .medium; df.locale = Locale(identifier: "ca_ES")
                return "✅ Festiu '\(holiday.name ?? name)' del \(df.string(from: startDate)) al \(df.string(from: endDate))."
            } catch {
                return "Error en crear el període festiu."
            }
        case "list":
            guard let holidays = try? HolidayRepository.shared.fetchUpcoming(limit: 10) else {
                return "Error en obtenir els festius."
            }
            guard !holidays.isEmpty else { return "Cap festiu programat." }
            let df = DateFormatter(); df.dateStyle = .medium; df.locale = Locale(identifier: "ca_ES")
            return holidays.map { h -> String in
                var line = "• \(h.name ?? "?")"
                if let s = h.startDate, let e = h.endDate {
                    line += ": \(df.string(from: s)) → \(df.string(from: e))"
                }
                return line
            }.joined(separator: "\n")
        default:
            return "Acció desconeguda: \(action). Opcions: create, list."
        }
    }

    // MARK: - blockedTimeTool

    private func handleBlockedTime(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "create":
            guard let dayOfWeek = input["dayOfWeek"] as? Int,
                  let startHour = input["startHour"] as? Int,
                  let endHour   = input["endHour"]   as? Int else {
                return "dayOfWeek, startHour i endHour són obligatoris."
            }
            let reason = (input["reason"] as? String) ?? "Bloc de temps"
            let cal = Calendar.current
            var matchComps = DateComponents(); matchComps.weekday = dayOfWeek + 1
            let baseDate = cal.nextDate(after: Date().addingTimeInterval(-1),
                                        matching: matchComps,
                                        matchingPolicy: .nextTime) ?? Date()
            var sComps = cal.dateComponents([.year, .month, .day], from: baseDate)
            sComps.hour = startHour; sComps.minute = 0; sComps.second = 0
            var eComps = sComps; eComps.hour = endHour
            guard let startTime = cal.date(from: sComps),
                  let endTime   = cal.date(from: eComps) else {
                return "Error en construir l'horari."
            }
            do {
                let blocked = try BlockedTimeRepository.shared.createBlockedTime(
                    name: reason, date: baseDate, startTime: startTime, endTime: endTime)
                let dayNames = ["diumenge","dilluns","dimarts","dimecres","dijous","divendres","dissabte"]
                let dayLabel = dayOfWeek < dayNames.count ? dayNames[dayOfWeek] : "\(dayOfWeek)"
                return "✅ Bloc '\(blocked.name ?? reason)' creat: cada \(dayLabel) de \(startHour):00 a \(endHour):00."
            } catch {
                return "Error en crear el bloc de temps."
            }
        case "list":
            guard let all = try? BlockedTimeRepository.shared.fetchAll() else {
                return "Error en obtenir els blocs de temps."
            }
            guard !all.isEmpty else { return "Cap bloc de temps definit." }
            let tf = DateFormatter(); tf.dateFormat = "HH:mm"
            let dayNames = ["Diumenge","Dilluns","Dimarts","Dimecres","Dijous","Divendres","Dissabte"]
            let cal = Calendar.current
            return all.prefix(15).map { b -> String in
                var line = "• \(b.name ?? "?")"
                if let date = b.date {
                    let wd = cal.component(.weekday, from: date) - 1
                    if wd < dayNames.count { line += " (\(dayNames[wd]))" }
                }
                if let s = b.startTime, let e = b.endTime {
                    line += " \(tf.string(from: s))–\(tf.string(from: e))"
                }
                return line
            }.joined(separator: "\n")
        case "delete":
            let dayOfWeek = input["dayOfWeek"] as? Int
            let startHour = input["startHour"] as? Int
            guard let all = try? BlockedTimeRepository.shared.fetchAll() else {
                return "Error en obtenir els blocs de temps."
            }
            let cal = Calendar.current
            guard let match = all.first(where: { b in
                guard let date = b.date, let start = b.startTime else { return false }
                let wd = cal.component(.weekday, from: date) - 1
                let sh = cal.component(.hour, from: start)
                let dayMatch  = dayOfWeek.map { wd == $0 } ?? true
                let hourMatch = startHour.map  { sh == $0 } ?? true
                return dayMatch && hourMatch
            }) else {
                return "No s'ha trobat cap bloc coincident."
            }
            let name = match.name ?? "bloc"
            do {
                try BlockedTimeRepository.shared.deleteBlockedTime(match)
                return "🗑️ Bloc '\(name)' eliminat."
            } catch {
                return "Error en eliminar el bloc."
            }
        default:
            return "Acció desconeguda: \(action). Opcions: create, list, delete."
        }
    }

    // MARK: - studySessionTool

    private func handleStudySession(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "today":
            let sessions = (try? StudySessionRepository.shared.fetchForDay(Date())) ?? []
            guard !sessions.isEmpty else { return "Cap sessió programada per avui." }
            let done = sessions.filter { $0.isCompleted }.count
            var out = "📅 Sessions d'avui (\(done)/\(sessions.count) completades):\n"
            for s in sessions {
                let icon = s.isCompleted ? "✅" : (s.isActive ? "📚" : "⏭️")
                out += "\(icon) \(s.subject?.name ?? "?") \(s.timeRangeFormatted)\n"
            }
            return out.trimmingCharacters(in: .newlines)
        case "weekly":
            let sessions = (try? StudySessionRepository.shared.fetchForWeek(containing: Date())) ?? []
            guard !sessions.isEmpty else { return "Cap sessió programada aquesta setmana." }
            let done   = sessions.filter { $0.isCompleted }.count
            let totalH = sessions.reduce(0.0) { $0 + $1.durationHours }
            return "📅 Setmana: \(sessions.count) sessions · \(String(format: "%.1f", totalH))h · \(done) completades."
        case "upcoming":
            let all      = (try? StudySessionRepository.shared.fetchAll()) ?? []
            let upcoming = all.filter { ($0.startTime ?? .distantPast) > Date() }.prefix(10)
            guard !upcoming.isEmpty else { return "Cap sessió pròxima programada." }
            let df = DateFormatter(); df.dateFormat = "E d MMM, HH:mm"; df.locale = Locale(identifier: "ca_ES")
            return "📅 Properes sessions:\n" + upcoming.map { s -> String in
                var line = "• \(s.subject?.name ?? "?")"
                if let st = s.startTime { line += " – \(df.string(from: st))" }
                return line
            }.joined(separator: "\n")
        case "stats":
            let all       = (try? StudySessionRepository.shared.fetchAll()) ?? []
            let completed = all.filter { $0.isCompleted }
            let weekSessions = (try? StudySessionRepository.shared.fetchForWeek(containing: Date())) ?? []
            let weekDone  = weekSessions.filter { $0.isCompleted }.count
            let streak    = StudySessionEntity.computeStreak(from: completed)
            return "📊 \(weekDone) sessions completades aquesta setmana · Ratxa: \(streak) dies 🔥"
        case "complete":
            guard let idStr = input["sessionId"] as? String,
                  let uuid  = UUID(uuidString: idStr),
                  let all   = try? StudySessionRepository.shared.fetchAll(),
                  let session = all.first(where: { $0.id == uuid }) else {
                return "Sessió no trobada. Proporciona un sessionId vàlid."
            }
            StudySessionRepository.shared.markCompleted(session)
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "studySessionTool"])
            return "✅ Sessió de \(session.subject?.name ?? "estudi") marcada com a completada."
        default:
            return "Acció desconeguda: \(action). Opcions: today, weekly, upcoming, stats, complete."
        }
    }

    // MARK: - scheduleGeneratorTool

    private func handleScheduleGenerator(input: [String: Any]) -> String {
        guard let action = input["action"] as? String else { return "Falta el camp action." }
        switch action.lowercased() {
        case "generate":
            return "GENERATE_SCHEDULE_REQUESTED"
        case "clear":
            StudySessionRepository.shared.deleteAllSessions()
            NotificationCenter.default.post(name: .studiaDataDidChange, object: nil, userInfo: ["entity": "scheduleGeneratorTool"])
            return "✅ Horari eliminat. Pots generar-ne un de nou quan vulguis."
        default:
            return "Acció desconeguda: \(action). Opcions: generate, clear."
        }
    }
}
