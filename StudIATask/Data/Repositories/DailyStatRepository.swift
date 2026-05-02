import Foundation
import CoreData

// MARK: - DailyStatRepository

final class DailyStatRepository {
    static let shared = DailyStatRepository()
    private init() {}

    private var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }

    // MARK: - Consultes

    func fetchAll() -> [DailyStatEntity] {
        let req = NSFetchRequest<DailyStatEntity>(entityName: "DailyStatEntity")
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        return (try? context.fetch(req)) ?? []
    }

    // MARK: - Escriptura

    func record(sessionDate: Date, subjectName: String, colorHex: String, minutes: Int) {
        guard minutes > 0 else { return }
        let dayStart = Calendar.current.startOfDay(for: sessionDate)

        let req = NSFetchRequest<DailyStatEntity>(entityName: "DailyStatEntity")
        req.predicate = NSPredicate(
            format: "date == %@ AND subjectName == %@",
            dayStart as NSDate, subjectName
        )

        let stat: DailyStatEntity
        if let existing = (try? context.fetch(req))?.first {
            stat = existing
        } else {
            stat = DailyStatEntity(context: context)
            stat.id              = UUID()
            stat.date            = dayStart
            stat.subjectName     = subjectName
            stat.subjectColorHex = colorHex
            stat.minutesStudied  = 0
        }
        stat.minutesStudied += Int32(minutes)

        guard context.hasChanges else { return }
        try? context.save()
    }
}
