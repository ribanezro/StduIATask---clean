import Foundation
import EventKit
import SwiftUI

// MARK: - CalendarService

@MainActor
final class CalendarService {
    static let shared = CalendarService()
    private let store = EKEventStore()
    @AppStorage("calendar_access_granted") var accessGranted = false
    private init() {}

    // MARK: - Permisos

    func requestAccess() async -> Bool {
        let granted = (try? await store.requestFullAccessToEvents()) ?? false
        accessGranted = granted
        return granted
    }

    // MARK: - Consultes

    func fetchEvents(for days: Int) -> [String] {
        guard accessGranted else { return [] }
        let now = Date()
        let end = Calendar.current.date(byAdding: .day, value: days, to: now) ?? now
        let predicate = store.predicateForEvents(withStart: now, end: end, calendars: nil)
        let events = store.events(matching: predicate)
        let df = DateFormatter()
        df.locale = Locale(identifier: "ca_ES")
        df.dateFormat = "EEEE d MMM HH:mm"
        let tf = DateFormatter()
        tf.dateFormat = "HH:mm"
        return events.map { "\(df.string(from: $0.startDate)) — \(tf.string(from: $0.endDate)): \($0.title ?? "")" }
    }

    // MARK: - Escriptura

    func createEvent(title: String, start: Date, end: Date, notes: String?) async -> Bool {
        guard accessGranted else { return false }
        let event = EKEvent(eventStore: store)
        event.title = title
        event.startDate = start
        event.endDate = end
        event.notes = notes
        event.calendar = store.defaultCalendarForNewEvents
        do {
            try store.save(event, span: .thisEvent)
            return true
        } catch {
            return false
        }
    }
}
