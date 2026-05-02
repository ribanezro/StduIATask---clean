import Foundation
import CoreData

// MARK: - BlockedTimeRepository

final class BlockedTimeRepository {

    static let shared = BlockedTimeRepository()
    private let context = PersistenceController.shared.container.viewContext
    private init() {}

    // MARK: - Escriptura

    @discardableResult
    func createBlockedTime(name: String, date: Date, startTime: Date,
                           endTime: Date, notes: String? = nil) throws -> BlockedTimeEntity {
        let blocked       = BlockedTimeEntity(context: context)
        blocked.id        = UUID()
        blocked.name      = name
        blocked.date      = date
        blocked.startTime = startTime
        blocked.endTime   = endTime
        blocked.notes     = notes
        blocked.createdAt = Date()
        try context.save()
        NotificationCenter.default.post(name: .blockedTimesDidChange, object: nil)
        return blocked
    }

    // MARK: - Consultes

    func fetchAll() throws -> [BlockedTimeEntity] {
        let request: NSFetchRequest<BlockedTimeEntity> = BlockedTimeEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \BlockedTimeEntity.date, ascending: false),
            NSSortDescriptor(keyPath: \BlockedTimeEntity.startTime, ascending: true)
        ]
        return try context.fetch(request)
    }

    func fetchBlockedTimes(for date: Date) throws -> [BlockedTimeEntity] {
        let cal        = Calendar.current
        let startOfDay = cal.startOfDay(for: date)
        let endOfDay   = cal.date(byAdding: .day, value: 1, to: startOfDay)!
        let request: NSFetchRequest<BlockedTimeEntity> = BlockedTimeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@",
                                        startOfDay as NSDate, endOfDay as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \BlockedTimeEntity.startTime,
                                                     ascending: true)]
        return try context.fetch(request)
    }

    func fetchUpcoming(limit: Int = 10) throws -> [BlockedTimeEntity] {
        let request: NSFetchRequest<BlockedTimeEntity> = BlockedTimeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@", Date() as NSDate)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \BlockedTimeEntity.date, ascending: true),
            NSSortDescriptor(keyPath: \BlockedTimeEntity.startTime, ascending: true)
        ]
        request.fetchLimit = limit
        return try context.fetch(request)
    }

    // MARK: - Actualització

    func updateBlockedTime(_ blocked: BlockedTimeEntity, name: String? = nil, date: Date? = nil,
                           startTime: Date? = nil, endTime: Date? = nil,
                           notes: String? = nil) throws {
        if let name      = name      { blocked.name      = name }
        if let date      = date      { blocked.date      = date }
        if let startTime = startTime { blocked.startTime = startTime }
        if let endTime   = endTime   { blocked.endTime   = endTime }
        if let notes     = notes     { blocked.notes     = notes }
        try context.save()
        NotificationCenter.default.post(name: .blockedTimesDidChange, object: nil)
    }

    // MARK: - Eliminació

    func deleteBlockedTime(_ blocked: BlockedTimeEntity) throws {
        context.delete(blocked)
        try context.save()
        NotificationCenter.default.post(name: .blockedTimesDidChange, object: nil)
    }

    func deleteAll() throws {
        try fetchAll().forEach { context.delete($0) }
        try context.save()
        NotificationCenter.default.post(name: .blockedTimesDidChange, object: nil)
    }
}

extension Notification.Name {
    static let blockedTimesDidChange = Notification.Name("blockedTimesDidChange")
}
