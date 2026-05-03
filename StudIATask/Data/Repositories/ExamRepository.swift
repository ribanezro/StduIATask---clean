import Foundation
import CoreData


final class ExamRepository {
    static let shared = ExamRepository()
    private init() {}

    private var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }


    @discardableResult
    func add(
        name: String,
        examDate: Date,
        startHour: Date?,
        endHour: Date?,
        type: String?,
        location: String?,
        grade: Double?,
        notes: String?,
        subject: SubjectEntity
    ) -> ExamEntity {
        let exam         = ExamEntity(context: context)
        exam.id          = UUID()
        exam.name        = name
        exam.examDate    = examDate
        exam.startHour   = startHour
        exam.endHour     = endHour
        exam.type        = type
        exam.location    = location
        exam.grade       = grade ?? 0
        exam.notes       = notes
        exam.examSubject = subject
        exam.createdAt   = Date()
        save()
        return exam
    }


    func update(
        exam: ExamEntity,
        name: String? = nil,
        examDate: Date? = nil,
        startHour: Date? = nil,
        endHour: Date? = nil,
        type: String? = nil,
        location: String? = nil,
        grade: Double? = nil,
        notes: String? = nil
    ) {
        if let name     = name     { exam.name     = name }
        if let examDate = examDate { exam.examDate = examDate }
        if let startHour = startHour { exam.startHour = startHour }
        if let endHour  = endHour  { exam.endHour  = endHour }
        if let type     = type     { exam.type     = type }
        if let location = location { exam.location = location }
        if let grade    = grade    { exam.grade    = grade }
        if let notes    = notes    { exam.notes    = notes }
        save()
    }


    func delete(_ exam: ExamEntity) {
        context.delete(exam)
        save()
    }


    func fetchAll(for subject: SubjectEntity? = nil) -> [ExamEntity] {
        let request = ExamEntity.fetchRequest()
        if let subject { request.predicate = NSPredicate(format: "examSubject == %@", subject) }
        request.sortDescriptors = [NSSortDescriptor(key: "examDate", ascending: true)]
        return (try? context.fetch(request)) ?? []
    }

    func fetchById(_ id: UUID) -> ExamEntity? {
        let request = ExamEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try? context.fetch(request).first
    }


    private func save() {
        PersistenceController.shared.save()
        NotificationManager.shared.rescheduleAll()
    }
}
