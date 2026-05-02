import Foundation
import NaturalLanguage
import Observation
import WidgetKit

// MARK: - ChatService

@MainActor
@Observable
final class ChatService {
    var messages: [ChatMessage] = []
    var isProcessing = false
    var errorMessage: String?
    private var conversationHistory: [[String: Any]] = []
    private var systemPrompt: String = ""
    private static let historyFileURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("chat_history.json")
    }()
    private static let summaryKey             = "chat_summary"
    private static let summaryMessageCountKey = "chat_summary_message_count"
    init() {
        messages = Self.loadHistory()
        Task { await NotificationService.shared.requestPermission() }
        setupSession()
        Task { SharedDataService.shared.updateWidgetData() }
    }
    func setupSession() {
        let prefsText    = UserPreferencesMemory.shared.getAllPreferences()
        let prefsSection = prefsText.isEmpty ? "" : "LEARNED USER PREFERENCES:\n\(prefsText)\n\n"
        let historyText  = buildHistoryBlock()
        systemPrompt = """
You are StudIA, an intelligent and friendly personal study assistant inside the StudIATask iOS app.

PERSONALITY:
- Warm, encouraging, and supportive — like a smart study buddy
- Concise but thorough: answer fully but avoid unnecessary padding
- Use markdown formatting: **bold** for key items, bullet lists for multiple items
- Use occasional relevant emojis

LANGUAGE RULE: You MUST detect the language of each user message and respond in that exact same language. If the user writes in Catalan, respond in Catalan. If the user writes in Spanish, respond in Spanish. If the user writes in English, respond in English. Never switch languages unless the user switches first. Never default to Catalan or any other language. This rule overrides everything else.

YOUR TOOLS:
1. subjectTool — create or list subjects/courses
2. taskTool — create, list, complete, or delete study tasks
3. examTool — create or list exams
4. holidayTool — create or list holiday periods
5. blockedTimeTool — create or list blocked time slots
6. studySessionTool — query today's schedule, weekly plan, upcoming sessions, or study stats
7. scheduleGeneratorTool — generate an AI study plan (call this when the user asks to generate/create/rebuild their schedule)

KEY RULES:
- Tasks and exams REQUIRE a subject. If it doesn't exist, create it first.
- When asked about schedule/sessions/progress, ALWAYS use studySessionTool first.
- When the user wants to generate a schedule, call scheduleGeneratorTool — don't just describe it.
- When creating items, confirm what you created using the tool result.
- Convert relative dates ("tomorrow", "next Monday", "in 3 days") to actual dates.
- Today is \(Self.todayFormatted). Current time: \(Self.currentTimeFormatted).

SCHEDULING ALGORITHM RULES:
- Sessions are scheduled as 1-hour blocks
- Priority weight is inversely proportional to days remaining: fewer days until exam or deadline = higher weight
- Blocked times and holidays are never filled, regardless of workload
- The maximum daily study hours cap comes from the user's preferences and is always respected
- When two tasks have equal priority, the one with less accumulated study time scheduled so far is preferred (to balance coverage)

\(prefsSection)\(historyText)CONVERSATION STYLE:
- Start responses naturally, never say "Certainly!" or "Of course!"
- For lists, use bullet points
- For confirmations, lead with the checkmark result
- If the user seems stressed about exams, be extra encouraging
"""
        Task { await CalendarService.shared.requestAccess() }
    }
    private func buildContextSnapshot() -> String {
        var lines: [String] = []
        let subjects = (try? SubjectRepository.shared.fetchAll()) ?? []
        if subjects.isEmpty {
            lines.append("• No subjects created yet.")
        } else {
            let names = subjects.compactMap { $0.name }.joined(separator: ", ")
            lines.append("• Subjects (\(subjects.count)): \(names)")
        }
        let allTasks = TaskRepository.shared.fetchAll()
        let active   = allTasks.filter { $0.isActive }
        let overdue  = active.filter { ($0.dueDate ?? .distantFuture) < Date() }
        if active.isEmpty {
            lines.append("• No active tasks.")
        } else {
            lines.append("• Active tasks: \(active.count)\(overdue.isEmpty ? "" : " (\(overdue.count) overdue 🔴)")")
        }
        let upcomingExams = ExamRepository.shared.fetchAll().filter {
            guard let d = $0.examDate else { return false }
            let days = Calendar.current.dateComponents([.day], from: Date(), to: d).day ?? 999
            return d > Date() && days <= 14
        }
        if upcomingExams.isEmpty {
            lines.append("• No exams in the next 14 days.")
        } else {
            let df        = DateFormatter(); df.dateStyle = .short; df.locale = Locale.current
            let examDescs = upcomingExams.prefix(4).map {
                "\($0.name ?? "Exam") (\($0.examDate.map { df.string(from: $0) } ?? "?"))"
            }.joined(separator: ", ")
            lines.append("• Upcoming exams: \(examDescs)")
        }
        let todaySessions = (try? StudySessionRepository.shared.fetchForDay(Date())) ?? []
        if todaySessions.isEmpty {
            lines.append("• No study sessions scheduled for today.")
        } else {
            let done = todaySessions.filter { $0.isCompleted }.count
            lines.append("• Today's sessions: \(todaySessions.count) total, \(done) completed.")
        }
        let completedSessions = (try? StudySessionRepository.shared.fetchAll())?.filter { $0.isCompleted } ?? []
        let streak = StudySessionEntity.computeStreak(from: completedSessions)
        if streak > 0 { lines.append("• Study streak: \(streak) days 🔥") }
        let calEvents = CalendarService.shared.fetchEvents(for: 7)
        if !calEvents.isEmpty {
            lines.append("APPLE CALENDAR EVENTS:")
            calEvents.prefix(10).forEach { lines.append("• \($0)") }
        }
        let pattern = buildPatternAnalysis()
        if !pattern.isEmpty { lines.append(pattern) }
        return lines.joined(separator: "\n")
    }
    private func buildHistoryBlock() -> String {
        var parts: [String] = []
        if let summary = UserDefaults.standard.string(forKey: Self.summaryKey), !summary.isEmpty {
            parts.append("[CONVERSATION SUMMARY]\n\(summary)")
        }
        if !messages.isEmpty {
            let lines = messages.suffix(30).map { msg -> String in
                let role = msg.role == .user ? "User" : "Assistant"
                return "[\(role)]: \(msg.content.prefix(300))"
            }.joined(separator: "\n")
            parts.append("[CONVERSATION HISTORY]\n\(lines)")
        }
        return parts.isEmpty ? "" : parts.joined(separator: "\n\n")
    }
    private func buildPatternAnalysis() -> String {
        let all = (try? StudySessionRepository.shared.fetchAll()) ?? []
        guard !all.isEmpty else { return "" }
        let cal = Calendar.current
        var dayScheduled = [Int: Int]()
        var dayCompleted = [Int: Int]()
        for s in all {
            guard let st = s.startTime else { continue }
            let wd = cal.component(.weekday, from: st)
            dayScheduled[wd, default: 0] += 1
            if s.isCompleted { dayCompleted[wd, default: 0] += 1 }
        }
        let dayNames = ["", "Diumenge", "Dilluns", "Dimarts", "Dimecres", "Dijous", "Divendres", "Dissabte"]
        var bullets: [String] = []
        if let worst = dayScheduled.max(by: {
            (1.0 - Double(dayCompleted[$0.key, default: 0]) / Double($0.value)) <
            (1.0 - Double(dayCompleted[$1.key, default: 0]) / Double($1.value))
        }) {
            let rate = 1.0 - Double(dayCompleted[worst.key, default: 0]) / Double(worst.value)
            if rate > 0 { bullets.append("• Dia amb més cancel·lacions: \(dayNames[worst.key]) (\(Int(rate * 100))%)") }
        }
        var subjectScheduled = [String: Int]()
        var subjectCompleted = [String: Int]()
        var subjectDates     = [String: [Date]]()
        for s in all {
            guard let name = s.subject?.name else { continue }
            subjectScheduled[name, default: 0] += 1
            if s.isCompleted {
                subjectCompleted[name, default: 0] += 1
                if let st = s.startTime { subjectDates[name, default: []].append(st) }
            }
        }
        let lowCompletion = subjectScheduled.filter {
            Double(subjectCompleted[$0.key, default: 0]) / Double($0.value) < 0.5
        }.keys.sorted()
        if !lowCompletion.isEmpty { bullets.append("• Assignatures amb < 50% completitud: \(lowCompletion.joined(separator: ", "))") }
        var gapParts: [String] = []
        for (subj, dates) in subjectDates where dates.count > 1 {
            let sorted = dates.sorted()
            let gaps   = zip(sorted, sorted.dropFirst()).map { $1.timeIntervalSince($0) / 86400.0 }
            let avg    = gaps.reduce(0, +) / Double(gaps.count)
            gapParts.append("\(subj): \(String(format: "%.1f", avg))d")
        }
        if !gapParts.isEmpty { bullets.append("• Interval mitjà entre sessions: \(gapParts.sorted().joined(separator: ", "))") }
        let cutoff     = Date().addingTimeInterval(-14 * 86400)
        let notStudied = subjectDates.filter { ($0.value.max() ?? .distantPast) < cutoff }.keys.sorted()
        if !notStudied.isEmpty { bullets.append("• No estudiades en 14 dies: \(notStudied.joined(separator: ", "))") }
        guard !bullets.isEmpty else { return "" }
        return "PATTERN ANALYSIS:\n" + bullets.joined(separator: "\n")
    }
    private func saveHistory() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(messages) else { return }
        try? data.write(to: Self.historyFileURL, options: .atomic)
    }
    private static func loadHistory() -> [ChatMessage] {
        guard let data = try? Data(contentsOf: historyFileURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([ChatMessage].self, from: data)) ?? []
    }
    private static var todayFormatted: String {
        let df = DateFormatter()
        df.dateFormat = "EEEE, d MMMM yyyy"
        df.locale     = Locale.current
        return df.string(from: Date())
    }
    private static var currentTimeFormatted: String {
        let df = DateFormatter(); df.timeStyle = .short
        return df.string(from: Date())
    }
    private func detectedLanguageName(for text: String) -> String {
        let recognizer = NLLanguageRecognizer()
        recognizer.languageConstraints = [.catalan, .spanish, .english]
        recognizer.languageHints = [.catalan: 0.4, .spanish: 0.3, .english: 0.3]
        recognizer.processString(text)
        let hypotheses = recognizer.languageHypotheses(withMaximum: 1)
        guard let (language, confidence) = hypotheses.max(by: { $0.value < $1.value }),
              confidence > 0.25 else { return "the same language as the user" }
        return Locale(identifier: "en").localizedString(forLanguageCode: language.rawValue) ?? "the same language as the user"
    }
    func sendMessage(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        errorMessage = nil
        if !AnthropicService.shared.hasAPIKey {
            let lang = detectedLanguageName(for: text)
            let noKeyMsg: String
            switch lang {
            case "Catalan":
                noKeyMsg = "⚠️ Cal configurar la clau API d'Anthropic per usar l'assistent. Ves a Configuració per afegir-la."
            case "Spanish":
                noKeyMsg = "⚠️ Es necesario configurar la clave API de Anthropic. Ve a Configuración para añadirla."
            default:
                noKeyMsg = "⚠️ The Anthropic API key needs to be configured. Go to Settings to add it."
            }
            messages.append(ChatMessage(role: .assistant, content: noKeyMsg))
            isProcessing = false
            return
        }
        messages.append(ChatMessage(role: .user, content: text))
        isProcessing = true
        defer { isProcessing = false }
        let snapshot     = buildContextSnapshot()
        let prefsText    = UserPreferencesMemory.shared.getAllPreferences()
        let prefsSection = prefsText.isEmpty ? "" : "LEARNED USER PREFERENCES:\n\(prefsText)\n\n"
        let currentSystemPrompt = """
You are StudIA, an intelligent and friendly personal study assistant inside the StudIATask iOS app.

PERSONALITY:
- Warm, encouraging, and supportive — like a smart study buddy
- Concise but thorough: answer fully but avoid unnecessary padding
- Use markdown formatting: **bold** for key items, bullet lists for multiple items
- Use occasional relevant emojis

LANGUAGE RULE: You MUST detect the language of each user message and respond in that exact same language. If the user writes in Catalan, respond in Catalan. If the user writes in Spanish, respond in Spanish. If the user writes in English, respond in English. Never switch languages unless the user switches first. Never default to Catalan or any other language. This rule overrides everything else.

YOUR TOOLS:
1. subjectTool — create or list subjects/courses
2. taskTool — create, list, complete, or delete study tasks
3. examTool — create or list exams
4. holidayTool — create or list holiday periods
5. blockedTimeTool — create or list blocked time slots
6. studySessionTool — query today's schedule, weekly plan, upcoming sessions, or study stats
7. scheduleGeneratorTool — generate an AI study plan (call this when the user asks to generate/create/rebuild their schedule)

KEY RULES:
- Tasks and exams REQUIRE a subject. If it doesn't exist, create it first.
- When asked about schedule/sessions/progress, ALWAYS use studySessionTool first.
- When the user wants to generate a schedule, call scheduleGeneratorTool — don't just describe it.
- When creating items, confirm what you created using the tool result.
- Convert relative dates ("tomorrow", "next Monday", "in 3 days") to actual dates.
- Today is \(Self.todayFormatted). Current time: \(Self.currentTimeFormatted).

SCHEDULING ALGORITHM RULES:
- Sessions are scheduled as 1-hour blocks
- Priority weight is inversely proportional to days remaining: fewer days until exam or deadline = higher weight
- Blocked times and holidays are never filled, regardless of workload
- The maximum daily study hours cap comes from the user's preferences and is always respected
- When two tasks have equal priority, the one with less accumulated study time scheduled so far is preferred (to balance coverage)

\(prefsSection)CURRENT USER CONTEXT:
\(snapshot)

CONVERSATION STYLE:
- Start responses naturally, never say "Certainly!" or "Of course!"
- For lists, use bullet points
- For confirmations, lead with the checkmark result
- If the user seems stressed about exams, be extra encouraging
"""
        conversationHistory.append(["role": "user", "content": text])
        messages.append(ChatMessage(role: .assistant, content: ""))
        let placeholderIndex = messages.count - 1
        do {
            let stream = try await AnthropicService.shared.sendMessage(
                system: currentSystemPrompt,
                messages: conversationHistory,
                tools: ToolDefinitions.allTools
            )
            streamLoop: for try await chunk in stream {
                switch chunk {
                case .text(let delta):
                    messages[placeholderIndex].content += delta
                case .toolUse(let toolBlock):
                    let toolResult: String
                    if toolBlock.name == "scheduleGeneratorTool" {
                        toolResult = await handleScheduleGeneration()
                    } else {
                        toolResult = await ToolExecutor.shared.execute(toolName: toolBlock.name, input: toolBlock.input)
                    }
                    conversationHistory.append([
                        "role": "assistant",
                        "content": [["type": "tool_use", "id": toolBlock.id, "name": toolBlock.name, "input": toolBlock.input] as [String: Any]]
                    ])
                    conversationHistory.append([
                        "role": "user",
                        "content": [["type": "tool_result", "tool_use_id": toolBlock.id, "content": toolResult] as [String: Any]]
                    ])
                    let followUp = try await AnthropicService.shared.sendMessage(
                        system: currentSystemPrompt,
                        messages: conversationHistory,
                        tools: ToolDefinitions.allTools
                    )
                    for try await followChunk in followUp {
                        if case .text(let delta) = followChunk {
                            messages[placeholderIndex].content += delta
                        }
                    }
                case .done:
                    break streamLoop
                }
            }
            conversationHistory.append(["role": "assistant", "content": messages[placeholderIndex].content])
            saveHistory()
            UserPreferencesMemory.shared.detectAndSave(from: text, response: messages[placeholderIndex].content)
            SharedDataService.shared.updateWidgetData()
            WidgetCenter.shared.reloadAllTimelines()
            Task { await NotificationService.shared.scheduleStudySessionReminders() }
        } catch {
            messages[placeholderIndex].content = "❌ Error: \(error.localizedDescription)"
            errorMessage = error.localizedDescription
        }
    }
    private func handleScheduleGeneration() async -> String {
        let now    = Date()
        let exams  = ExamRepository.shared.fetchAll()
        let tasks  = TaskRepository.shared.fetchAll()
        var targets: [Date] = []
        targets += exams.compactMap { $0.examDate }.filter { $0 > now }
        targets += tasks.compactMap { t in t.isActive ? t.dueDate : nil }.compactMap { $0 }.filter { $0 > now }
        let horizon: Int
        if let last = targets.max() {
            let days = Calendar.current.dateComponents([.day], from: now, to: last).day ?? 14
            horizon  = max(14, days + 1)
        } else {
            horizon = 14
        }
        return await ScheduleGenerationService.shared.generateBest(daysAhead: horizon)
    }
    func clearConversation() {
        messages.removeAll()
        conversationHistory.removeAll()
        errorMessage = nil
        try? FileManager.default.removeItem(at: Self.historyFileURL)
        UserDefaults.standard.removeObject(forKey: Self.summaryKey)
        UserDefaults.standard.removeObject(forKey: Self.summaryMessageCountKey)
        setupSession()
    }
}
