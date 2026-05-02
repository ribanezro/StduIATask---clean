import Foundation
import CoreData

// MARK: - HolidayRepository

final class HolidayRepository {

    static let shared = HolidayRepository()
    private let context = PersistenceController.shared.container.viewContext
    private init() {}

    // MARK: - Escriptura

    @discardableResult
    func createHoliday(name: String, startDate: Date, endDate: Date,
                       notes: String? = nil) throws -> HolidayEntity {
        let holiday       = HolidayEntity(context: context)
        holiday.id        = UUID()
        holiday.name      = name
        holiday.startDate = startDate
        holiday.endDate   = endDate
        holiday.notes     = notes
        holiday.createdAt = Date()
        try context.save()
        NotificationCenter.default.post(name: .holidaysDidChange, object: nil)
        return holiday
    }

    // MARK: - Consultes

    func fetchAll() throws -> [HolidayEntity] {
        let request: NSFetchRequest<HolidayEntity> = HolidayEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HolidayEntity.startDate, ascending: false)]
        return try context.fetch(request)
    }

    func fetchHolidays(containing date: Date) throws -> [HolidayEntity] {
        let cal        = Calendar.current
        let startOfDay = cal.startOfDay(for: date)
        let endOfDay   = cal.date(byAdding: .day, value: 1, to: startOfDay)!
        let request: NSFetchRequest<HolidayEntity> = HolidayEntity.fetchRequest()
        request.predicate = NSPredicate(format: "startDate <= %@ AND endDate >= %@",
                                        endOfDay as NSDate, startOfDay as NSDate)
        return try context.fetch(request)
    }

    func fetchUpcoming(limit: Int = 5) throws -> [HolidayEntity] {
        let request: NSFetchRequest<HolidayEntity> = HolidayEntity.fetchRequest()
        request.predicate = NSPredicate(format: "endDate >= %@", Date() as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HolidayEntity.startDate, ascending: true)]
        request.fetchLimit = limit
        return try context.fetch(request)
    }

    // MARK: - Actualització

    func updateHoliday(_ holiday: HolidayEntity, name: String? = nil,
                       startDate: Date? = nil, endDate: Date? = nil,
                       notes: String? = nil) throws {
        if let name      = name      { holiday.name      = name }
        if let startDate = startDate { holiday.startDate = startDate }
        if let endDate   = endDate   { holiday.endDate   = endDate }
        if let notes     = notes     { holiday.notes     = notes }
        try context.save()
        NotificationCenter.default.post(name: .holidaysDidChange, object: nil)
    }

    // MARK: - Eliminació

    func deleteHoliday(_ holiday: HolidayEntity) throws {
        context.delete(holiday)
        try context.save()
        NotificationCenter.default.post(name: .holidaysDidChange, object: nil)
    }

    func deleteAll() throws {
        try fetchAll().forEach { context.delete($0) }
        try context.save()
        NotificationCenter.default.post(name: .holidaysDidChange, object: nil)
    }
}

extension Notification.Name {
    static let holidaysDidChange = Notification.Name("holidaysDidChange")
}
