import Foundation
import UserNotifications

// MARK: - NotificationManager

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    // MARK: - Permisos

    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    // MARK: - Reprogramació

    func rescheduleAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let now = Date()

        let sessions = (try? StudySessionRepository.shared.fetchAll()) ?? []
        for s in sessions {
            guard let start = s.startTime,
                  !s.isCompleted,
                  start > now,
                  let id = s.id?.uuidString else { continue }
            let fire = start.addingTimeInterval(-5 * 60)
            guard fire > now else { continue }
            let subjectName = s.subject?.name ?? "Sessió d'estudi"
            schedule(id: "session-\(id)",
                     title: "Propera sessió en 5 min",
                     body: subjectName,
                     at: fire,
                     sound: .default)
        }

        let tasks = TaskRepository.shared.fetchAll()
        for t in tasks {
            guard t.isActive,
                  let due = t.dueDate,
                  due > now,
                  let id = t.id?.uuidString else { continue }
            let fire = due.addingTimeInterval(-24 * 3600)
            guard fire > now else { continue }
            let name = t.name ?? "Tasca"
            schedule(id: "task-\(id)",
                     title: "Tasca pendent demà",
                     body: name,
                     at: fire,
                     sound: .default)
        }

        let exams = ExamRepository.shared.fetchAll()
        for e in exams {
            guard e.isUpcoming,
                  let date = e.examDate,
                  date > now,
                  let id = e.id?.uuidString else { continue }
            let fire = date.addingTimeInterval(-15 * 60)
            guard fire > now else { continue }
            let name = e.name ?? "Examen"
            let subject = e.examSubject?.name.map { " de \($0)" } ?? ""
            schedule(id: "exam-\(id)",
                     title: "Examen\(subject) en 15 min",
                     body: name,
                     at: fire,
                     sound: UNNotificationSound(named: UNNotificationSoundName("ExamAlert")))
        }
    }

    // MARK: - Privat

    private func schedule(id: String, title: String, body: String, at date: Date, sound: UNNotificationSound?) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body  = body
        content.sound = sound ?? .default

        let comps   = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second], from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
}
