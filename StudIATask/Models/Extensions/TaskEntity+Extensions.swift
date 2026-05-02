import Foundation
import CoreData

// MARK: - Extensions

extension TaskEntity {

    // MARK: - Prioritat

    enum Priority: Int16, CaseIterable {
        case low    = 0
        case medium = 1
        case high   = 2

        var displayName: String {
            switch self {
            case .high:   return "Alta"
            case .medium: return "Mitjana"
            case .low:    return "Baixa"
            }
        }

        var emoji: String {
            switch self {
            case .high:   return "🔴"
            case .medium: return "🟡"
            case .low:    return "🟢"
            }
        }

        var isHigh: Bool { self == .high }
    }

    // MARK: - Estat

    enum Status: String, CaseIterable {
        case pending    = "pending"
        case inProgress = "inProgress"
        case completed  = "completed"
        case cancelled  = "cancelled"

        var displayName: String {
            switch self {
            case .pending:    return "Pendent"
            case .inProgress: return "En curs"
            case .completed:  return "Completada"
            case .cancelled:  return "Cancelada"
            }
        }

        var emoji: String {
            switch self {
            case .pending:    return "⏳"
            case .inProgress: return "🔄"
            case .completed:  return "✅"
            case .cancelled:  return "❌"
            }
        }

        var isCompleted: Bool { self == .completed }
        var isActive: Bool    { self == .inProgress || self == .pending }
    }

    // MARK: - Tipus de tasca

    enum TaskType: String, CaseIterable {
        case study      = "study"
        case assignment = "assignment"
        case exam       = "exam"
        case personal   = "personal"
        case other      = "other"

        var displayName: String {
            switch self {
            case .study:      return "Estudi"
            case .assignment: return "Tasca"
            case .exam:       return "Examen"
            case .personal:   return "Personal"
            case .other:      return "Altres"
            }
        }

        var emoji: String {
            switch self {
            case .study:      return "📚"
            case .assignment: return "📝"
            case .exam:       return "📋"
            case .personal:   return "📌"
            case .other:      return "📍"
            }
        }
    }

    // MARK: - Propietats

    var priorityEnum: Priority { Priority(rawValue: priority) ?? .medium }
    var statusEnum:   Status   { Status(rawValue: status ?? "") ?? .pending }
    var typeEnum:     TaskType  { TaskType(rawValue: type ?? "") ?? .other }

    func setPriority(_ priority: Priority) { self.priority = priority.rawValue }
    func setStatus(_ status: Status)       { self.status = status.rawValue }
    func setType(_ type: TaskType)         { self.type = type.rawValue }

    

    var isOverdue: Bool {
        guard let dueDate else { return false }
        return statusEnum != .completed && dueDate < Date()
    }

    var isTaskCompleted: Bool { statusEnum == .completed }

    var isActive: Bool { statusEnum == .pending || statusEnum == .inProgress }

    var daysUntilDue: Int? {
        guard let dueDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day
    }

    private static let dueDateFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short; return f
    }()

    var dueDateFormatted: String {
        guard let dueDate else { return "—" }
        return Self.dueDateFormatter.string(from: dueDate)
    }

    var hoursUntilDue: Int? {
        guard let dueDate else { return nil }
        return Int(dueDate.timeIntervalSince(Date()) / 3600)
    }

    var estimatedHoursFormatted: String { String(format: "%.1f", estimatedHours) }

    var spentHoursFormatted: String { String(format: "%.1f", spentHours) }

    var remainingHours: Double { max(0, estimatedHours - spentHours) }

    var progressPercentage: Double {
        guard estimatedHours > 0 else { return 0 }
        return min(100, (spentHours / estimatedHours) * 100)
    }

    var hasNotes: Bool { !(notes?.isEmpty ?? true) }

    var isDueSoon: Bool {
        guard let dueDate else { return false }
        let interval = dueDate.timeIntervalSince(Date())
        return interval > 0 && interval < 86400
    }

    var timeRemaining: String {
        guard let dueDate, statusEnum != .completed else { return "" }
        let components = Calendar.current.dateComponents([.day, .hour, .minute],
                                                         from: Date(), to: dueDate)
        if let days = components.day,    days    > 0 { return "\(days)d remaining" }
        if let hours = components.hour,  hours   > 0 { return "\(hours)h remaining" }
        if let mins = components.minute, mins    > 0 { return "\(mins)m remaining" }
        return "Due now!"
    }

    // MARK: - Preview

    static func makePreview(
        name:           String   = "Estudiar Capítol 3",
        priority:       Priority = .medium,
        status:         Status   = .pending,
        type:           TaskType = .study,
        dueDate:        Date     = Date().addingTimeInterval(86400 * 3),
        estimatedHours: Double   = 2.0,
        spentHours:     Double   = 0.5
    ) -> TaskEntity {
        let entity = TaskEntity(
            entity: NSEntityDescription.entity(forEntityName: "TaskEntity",
                                               in: NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType))!,
            insertInto: nil
        )
        entity.id             = UUID()
        entity.name           = name
        entity.priority       = priority.rawValue
        entity.status         = status.rawValue
        entity.type           = type.rawValue
        entity.dueDate        = dueDate
        entity.dueStartHour   = Date()
        entity.dueEndHour     = dueDate
        entity.estimatedHours = estimatedHours
        entity.spentHours     = spentHours
        entity.createdAt      = Date()
        entity.updatedAt      = Date()
        entity.statusRaw      = 0
        entity.typeRaw        = 0
        return entity
    }
}
