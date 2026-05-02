import Foundation
import SwiftUI
import Combine

// MARK: - StatsViewModel

@MainActor
final class StatsViewModel: ObservableObject {

    // MARK: - Propietats publicades

    @Published var totalHoursStudied:   Double = 0
    @Published var currentStreak:       Int    = 0
    @Published var completedTasksCount: Int    = 0
    @Published var averageGrade:        Double = 0

    @Published var hoursPerSubject: [SubjectHours] = []
    @Published var weeklyHours:     [WeekBar]      = []
    @Published var dailyActivity:   [DayActivity]  = []

    @Published var isLoading = true

    // MARK: - Models de dades

    struct SubjectHours: Identifiable {
        let id          = UUID()
        let subjectName: String
        let colorHex:    String
        let hours:       Double
    }

    struct WeekBar: Identifiable {
        let id        = UUID()
        let weekStart: Date
        let hours:     Double

        var shortLabel: String {
            let df = DateFormatter()
            df.dateFormat = "d MMM"
            df.locale = Locale(identifier: "ca_ES")
            return df.string(from: weekStart)
        }
    }

    struct DayActivity: Identifiable {
        let id      = UUID()
        let date:    Date
        let minutes: Int

        var intensity: Double {
            if minutes == 0  { return 0 }
            if minutes < 30  { return 0.25 }
            if minutes < 60  { return 0.5 }
            if minutes < 120 { return 0.75 }
            return 1.0
        }
    }

    // MARK: - Càrrega

    func load() {
        let stats = DailyStatRepository.shared.fetchAll()
        totalHoursStudied = stats.reduce(0) { $0 + Double($1.minutesStudied) / 60.0 }
        currentStreak     = computeStreak(from: stats)

        let allTasks = TaskRepository.shared.fetchAll()
        completedTasksCount = allTasks.filter { $0.status == "completed" }.count

        let allExams = ExamRepository.shared.fetchAll()
        let grades   = allExams.map { $0.grade }.filter { $0 > 0 }
        averageGrade = grades.isEmpty ? 0 : grades.reduce(0, +) / Double(grades.count)

        buildSubjectHours(from: stats)
        buildWeeklyHours(from: stats)
        buildDailyActivity(from: stats)
        isLoading = false
    }

    // MARK: - Construcció de sèries

    private func buildSubjectHours(from stats: [DailyStatEntity]) {
        var map: [String: (hex: String, hours: Double)] = [:]
        for s in stats {
            guard let name = s.subjectName else { continue }
            let hex  = s.subjectColorHex ?? "#FF6B35"
            let prev = map[name] ?? (hex: hex, hours: 0)
            map[name] = (hex: hex, hours: prev.hours + Double(s.minutesStudied) / 60.0)
        }
        hoursPerSubject = map
            .map { SubjectHours(subjectName: $0.key, colorHex: $0.value.hex, hours: $0.value.hours) }
            .sorted { $0.hours > $1.hours }
    }

    private func buildWeeklyHours(from stats: [DailyStatEntity]) {
        let cal = Calendar.current
        let now = Date()
        weeklyHours = (0..<8).reversed().map { offset in
            let anchor       = cal.date(byAdding: .weekOfYear, value: -offset, to: now)!
            let weekInterval = cal.dateInterval(of: .weekOfYear, for: anchor)!
            let hours = stats.filter {
                guard let d = $0.date else { return false }
                return weekInterval.contains(d)
            }.reduce(0) { $0 + Double($1.minutesStudied) / 60.0 }
            return WeekBar(weekStart: weekInterval.start, hours: hours)
        }
    }

    private func buildDailyActivity(from stats: [DailyStatEntity]) {
        let cal   = Calendar.current
        let today = cal.startOfDay(for: Date())
        var minutesByDay: [Date: Int] = [:]
        for s in stats {
            guard let d = s.date else { continue }
            minutesByDay[d, default: 0] += Int(s.minutesStudied)
        }
        dailyActivity = (0..<84).reversed().map { offset in
            let day = cal.date(byAdding: .day, value: -offset, to: today)!
            return DayActivity(date: day, minutes: minutesByDay[day] ?? 0)
        }
    }

    // Uses [DailyStatEntity] (different from the StudySessionEntity version)
    private func computeStreak(from stats: [DailyStatEntity]) -> Int {
        let cal   = Calendar.current
        let today = cal.startOfDay(for: Date())
        var activeDays = Set<Date>()
        for s in stats { if let d = s.date { activeDays.insert(d) } }

        var startDay = today
        if !activeDays.contains(today) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: today),
                  activeDays.contains(yesterday) else { return 0 }
            startDay = yesterday
        }

        var streak = 0
        var current = startDay
        while activeDays.contains(current) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: current) else { break }
            current = prev
        }
        return streak
    }
}
