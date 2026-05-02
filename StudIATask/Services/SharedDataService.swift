import Foundation
import WidgetKit

// MARK: - SharedDataService

@MainActor
final class SharedDataService {
    static let shared = SharedDataService()
    private let defaults: UserDefaults
    private init() {
        defaults = UserDefaults(suiteName: "group.studiatask.shared") ?? .standard
    }
    func updateWidgetData() {
        let all = (try? StudySessionRepository.shared.fetchAll()) ?? []
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today) ?? today
        let todaySessions = all.filter { s in
            guard let st = s.startTime else { return false }
            return st >= today && st < tomorrow
        }
        defaults.set(todaySessions.count, forKey: "widget_sessions_today")
        defaults.set(todaySessions.filter { $0.isCompleted }.count, forKey: "widget_sessions_done")
        defaults.set(StudySessionEntity.computeStreak(from: all.filter { $0.isCompleted }), forKey: "widget_streak")
        let upcoming = ExamRepository.shared.fetchAll().filter { exam in
            guard let d = exam.examDate else { return false }
            let days = cal.dateComponents([.day], from: Date(), to: d).day ?? 999
            return d > Date() && days <= 7
        }.sorted { ($0.examDate ?? .distantFuture) < ($1.examDate ?? .distantFuture) }
        if let next = upcoming.first, let examDate = next.examDate {
            defaults.set(next.name ?? "", forKey: "widget_next_exam_name")
            defaults.set(cal.dateComponents([.day], from: Date(), to: examDate).day ?? 0, forKey: "widget_next_exam_days")
        } else {
            defaults.removeObject(forKey: "widget_next_exam_name")
            defaults.removeObject(forKey: "widget_next_exam_days")
        }
        defaults.set((try? SubjectRepository.shared.fetchAll())?.count ?? 0, forKey: "widget_subject_count")
        WidgetCenter.shared.reloadAllTimelines()
    }
}
