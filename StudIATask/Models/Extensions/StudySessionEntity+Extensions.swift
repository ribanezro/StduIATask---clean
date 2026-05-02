import Foundation
import CoreData

// MARK: - Extensions

extension Double {
    // Format hores amb un decimal fins a 100h, sense decimal per sobre.
    func asHoursString() -> String {
        self >= 100 ? String(format: "%.0fh", self) : String(format: "%.1fh", self)
    }
}

extension StudySessionEntity {
    // MARK: - Font de sessió

    enum SessionSource: String, CaseIterable {
        case manual    = "manual"
        case algorithm = "algorithm"
        case chat      = "chat"
    }

    var sourceEnum: SessionSource {
        SessionSource(rawValue: source ?? "") ?? .manual
    }

    
    enum SessionStatus {
        case scheduled  
        case completed  
        case skipped    

        var displayName: String {
            switch self {
            case .scheduled: return "Planificada"
            case .completed: return "Completada"
            case .skipped:   return "Omesa"
            }
        }

        var emoji: String {
            switch self {
            case .scheduled: return "📅"
            case .completed: return "✅"
            case .skipped:   return "⏭️"
            }
        }
    }

    var sessionStatus: SessionStatus {
        if isCompleted { return .completed }
        if isActive { return .scheduled }
        return .skipped
    }

    // MARK: - Mutació d'estat

    func markCompleted() {
        isCompleted = true
        isActive    = false
    }

    func markSkipped() {
        isActive    = false
        isCompleted = false
    }

    func resetToScheduled() {
        isActive    = true
        isCompleted = false
    }

    
    var durationMinutes: Int {
        guard let s = startTime, let e = endTime else { return 0 }
        return max(0, Int(e.timeIntervalSince(s) / 60))
    }

    var durationHours: Double { Double(durationMinutes) / 60.0 }

    
    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f
    }()

    var timeRangeFormatted: String {
        let s = startTime.map { Self.timeFormatter.string(from: $0) } ?? "--:--"
        let e = endTime.map   { Self.timeFormatter.string(from: $0) } ?? "--:--"
        return "\(s) – \(e)"
    }

    
    var isPast:  Bool { (endTime ?? .distantPast) < Date() }
    var isToday: Bool { startTime.map { Calendar.current.isDateInToday($0) } ?? false }

    

    static func dayFetchRequest(for date: Date) -> NSFetchRequest<StudySessionEntity> {
        let cal   = Calendar.current
        let start = cal.startOfDay(for: date)
        let end   = cal.date(byAdding: .day, value: 1, to: start)!
        let req   = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        req.predicate     = NSPredicate(format: "startTime >= %@ AND startTime < %@",
                                        start as NSDate, end as NSDate)
        req.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: true)]
        return req
    }

    static func weekFetchRequest(containing date: Date) -> NSFetchRequest<StudySessionEntity> {
        let cal  = Calendar.current
        let week = cal.dateInterval(of: .weekOfYear, for: date)!
        let req  = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        req.predicate     = NSPredicate(format: "startTime >= %@ AND startTime < %@",
                                        week.start as NSDate, week.end as NSDate)
        req.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: true)]
        return req
    }

    static func algorithmFetchRequest() -> NSFetchRequest<StudySessionEntity> {
        let req = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        req.predicate = NSPredicate(format: "source == %@ AND isActive == YES AND isCompleted == NO",
                                    SessionSource.algorithm.rawValue)
        return req
    }

    // Nombre de dies consecutius amb sessions completades fins avui.
    // Font única per a ChatService, ToolExecutor i SharedDataService.
    static func computeStreak(from sessions: [StudySessionEntity]) -> Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var activeDays = Set<Date>()
        for s in sessions {
            if let st = s.startTime { activeDays.insert(cal.startOfDay(for: st)) }
        }
        var streak = 0
        var current = activeDays.contains(today)
            ? today
            : (cal.date(byAdding: .day, value: -1, to: today) ?? today)
        while activeDays.contains(current) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: current) else { break }
            current = prev
        }
        return streak
    }
}
