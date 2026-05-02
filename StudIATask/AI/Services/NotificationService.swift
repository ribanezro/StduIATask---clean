import Foundation
import UserNotifications
import CoreData

// MARK: - NotificationService

@MainActor
final class NotificationService {
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()
    private init() {}

    // MARK: - Permisos

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    // MARK: - Programació

    func scheduleNotification(title: String, body: String, date: Date, identifier: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        try? await center.add(request)
    }

    func cancelNotification(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func scheduleStudySessionReminders() async {
        let all = (try? StudySessionRepository.shared.fetchAll()) ?? []
        let now = Date()
        let future = all.filter { !$0.isCompleted && ($0.startTime ?? .distantPast) > now }
        for session in future {
            guard let start = session.startTime, let subjectName = session.subject?.name else { continue }
            let idBase = session.objectID.uriRepresentation().absoluteString
            await scheduleNotification(
                title: "Sessió d'estudi en 30 minuts",
                body: "\(subjectName) — prepara't!",
                date: start.addingTimeInterval(-1800),
                identifier: "\(idBase)_30"
            )
            await scheduleNotification(
                title: "Hora d'estudiar 🎯",
                body: subjectName,
                date: start,
                identifier: "\(idBase)_0"
            )
        }
    }
}
