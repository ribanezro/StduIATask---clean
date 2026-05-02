import Foundation
import CoreData

// MARK: - TaskRepository

final class TaskRepository {
    static let shared = TaskRepository()
    private init() {}

    private var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }

    // MARK: - Escriptura

    @discardableResult
    func create(
        name: String,
        subject: SubjectEntity,
        dueDate: Date? = nil,
        dueStartHour: Date? = nil,
        dueEndHour: Date? = nil,
        estimatedHours: Double = 0,
        notes: String? = nil,
        priority: Int16 = 1,
        status: TaskEntity.Status = .pending
    ) -> TaskEntity {
        let task            = TaskEntity(context: context)
        task.id             = UUID()
        task.createdAt      = Date()
        task.updatedAt      = Date()
        task.name           = name
        task.subject        = subject
        task.dueDate        = dueDate
        task.dueStartHour   = dueStartHour
        task.dueEndHour     = dueEndHour
        task.estimatedHours = estimatedHours
        task.spentHours     = 0
        task.notes          = notes
        task.priority       = priority
        task.status         = status.rawValue
        save()
        return task
    }

    // MARK: - Actualització

    func update(
        task: TaskEntity,
        name: String? = nil,
        subject: SubjectEntity? = nil,
        dueDate: Date? = nil,
        dueStartHour: Date? = nil,
        dueEndHour: Date? = nil,
        estimatedHours: Double? = nil,
        notes: String? = nil,
        priority: Int16? = nil,
        status: TaskEntity.Status? = nil,
        spentHours: Double? = nil
    ) {
        if let name           { task.name           = name }
        if let subject        { task.subject        = subject }
        if let dueDate        { task.dueDate        = dueDate }
        if let dueStartHour   { task.dueStartHour   = dueStartHour }
        if let dueEndHour     { task.dueEndHour     = dueEndHour }
        if let estimatedHours { task.estimatedHours = estimatedHours }
        if let notes          { task.notes          = notes }
        if let priority       { task.priority       = priority }
        if let status         { task.status         = status.rawValue }
        if let spentHours     { task.spentHours     = spentHours }
        task.updatedAt = Date()
        save()
    }

    // MARK: - Eliminació

    func delete(_ task: TaskEntity) {
        context.delete(task)
        save()
    }

    // MARK: - Consultes

    func fetchAll(for subject: SubjectEntity? = nil) -> [TaskEntity] {
        let request = TaskEntity.fetchRequest()
        if let subject { request.predicate = NSPredicate(format: "subject == %@", subject) }
        request.sortDescriptors = [
            NSSortDescriptor(key: "dueDate",  ascending: true),
            NSSortDescriptor(key: "priority", ascending: false)
        ]
        return (try? context.fetch(request)) ?? []
    }

    func fetchById(_ id: UUID) -> TaskEntity? {
        let request = TaskEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try? context.fetch(request).first
    }

    func fetchForDay(_ day: Date, subject: SubjectEntity? = nil) -> [TaskEntity] {
        let calendar  = Calendar.current
        let startOfDay = calendar.startOfDay(for: day)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return [] }

        let request = TaskEntity.fetchRequest()
        var predicates: [NSPredicate] = [
            NSPredicate(format: "dueDate >= %@ AND dueDate < %@",
                        startOfDay as NSDate, endOfDay as NSDate)
        ]
        if let subject { predicates.append(NSPredicate(format: "subject == %@", subject)) }
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [
            NSSortDescriptor(key: "dueStartHour", ascending: true),
            NSSortDescriptor(key: "priority",     ascending: false)
        ]
        return (try? context.fetch(request)) ?? []
    }

    func fetchBetween(startDate: Date, endDate: Date) -> [TaskEntity] {
        let request = TaskEntity.fetchRequest()
        request.predicate = NSPredicate(format: "dueDate >= %@ AND dueDate < %@",
                                        startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "dueDate", ascending: true)]
        return (try? context.fetch(request)) ?? []
    }

    // MARK: - Persistència

    private func save() {
        PersistenceController.shared.save()
        NotificationManager.shared.rescheduleAll()
    }
}
