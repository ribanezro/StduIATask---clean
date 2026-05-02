import Foundation
import CoreData

// MARK: - SubjectRepository

final class SubjectRepository {
    static let shared = SubjectRepository()
    private let context = PersistenceController.shared.container.viewContext

    enum RepositoryError: Error {
        case fetchFailed(Error)
        case saveFailed(Error)
        case deleteFailed(Error)
    }

    // MARK: - Consultes

    func fetchAll() throws -> [SubjectEntity] {
        let request: NSFetchRequest<SubjectEntity> = SubjectEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SubjectEntity.name, ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            throw RepositoryError.fetchFailed(error)
        }
    }

    func fetchById(_ objectID: NSManagedObjectID) -> SubjectEntity? {
        try? context.existingObject(with: objectID) as? SubjectEntity
    }

    // MARK: - Escriptura

    func add(
        name: String,
        colorHex: String,
        teacher: String?,
        semester: String?,
        courseYear: Int16,
        credits: Double = 6
    ) {
        let subject = SubjectEntity(context: context)
        subject.id = UUID()
        subject.name = name
        subject.colorHex = colorHex
        subject.teacher = teacher
        subject.semester = semester
        subject.courseYear = courseYear
        subject.createdAt = Date()
        subject.hoursStudied = 0
        save()
    }

    func update(subject: SubjectEntity, name: String, colorHex: String,
                teacher: String?, semester: String?, courseYear: Int16) {
        subject.name = name
        subject.colorHex = colorHex
        subject.teacher = teacher
        subject.semester = semester
        subject.courseYear = courseYear
        if subject.createdAt == nil { subject.createdAt = Date() }
        save()
    }

    func updateHoursStudied(for subject: SubjectEntity, hours: Double) {
        subject.hoursStudied += hours
        save()
    }

    // MARK: - Eliminació

    func delete(_ subject: SubjectEntity) throws {
        context.delete(subject)
        save()
    }

    func batchDelete(_ subjects: [SubjectEntity]) {
        subjects.forEach { context.delete($0) }
        save()
    }

    // MARK: - Persistència

    private func save() {
        try? context.save()
    }
}
