import Foundation
import CoreData

// MARK: - SessionProposal

struct SessionProposal {
    let subject:   SubjectEntity
    let task:      TaskEntity?
    let exam:      ExamEntity?
    let startTime: Date
    let endTime:   Date
    let desc:      String?
}

// MARK: - StudySessionRepository

final class StudySessionRepository {
    static let shared = StudySessionRepository()
    private init() {}

    private var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }

    // MARK: - Consultes

    func fetchAll() throws -> [StudySessionEntity] {
        let req = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        req.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: true)]
        return try context.fetch(req)
    }

    func fetchForDay(_ date: Date) throws -> [StudySessionEntity] {
        try context.fetch(StudySessionEntity.dayFetchRequest(for: date))
    }

    func fetchForWeek(containing date: Date) throws -> [StudySessionEntity] {
        try context.fetch(StudySessionEntity.weekFetchRequest(containing: date))
    }

    // MARK: - Escriptura

    @discardableResult
    func add(
        subject:   SubjectEntity,
        task:      TaskEntity? = nil,
        exam:      ExamEntity? = nil,
        startTime: Date,
        endTime:   Date,
        desc:      String? = nil,
        source:    StudySessionEntity.SessionSource = .manual
    ) -> StudySessionEntity {
        let s         = StudySessionEntity(context: context)
        s.id          = UUID()
        s.subject     = subject
        s.task        = task
        s.exam        = exam
        s.startTime   = startTime
        s.endTime     = endTime
        s.desc        = desc
        s.source      = source.rawValue
        s.isActive    = true
        s.isCompleted = false
        s.createdAt   = Date()
        save()
        postChange()
        return s
    }

    // MARK: - Aplicació d'algorisme

    func applyAlgorithmResult(_ proposals: [SessionProposal]) {
        let now = Date()

        let deleteReq = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        deleteReq.predicate = NSPredicate(
            format: "source == %@ AND isCompleted == NO AND startTime > %@",
            StudySessionEntity.SessionSource.algorithm.rawValue,
            now as NSDate
        )
        if let toDelete = try? context.fetch(deleteReq) {
            toDelete.forEach { context.delete($0) }
        }

        let schedReq = NSFetchRequest<ScheduleEntity>(entityName: "ScheduleEntity")
        let schedule: ScheduleEntity
        if let existing = (try? context.fetch(schedReq))?.first {
            schedule = existing
        } else {
            schedule           = ScheduleEntity(context: context)
            schedule.id        = UUID()
            schedule.createdAt = now
        }
        schedule.algorithmType = "greedy-priority"
        schedule.generatedAt   = now
        schedule.isActive      = true

        for p in proposals {
            let s         = StudySessionEntity(context: context)
            s.id          = UUID()
            s.subject     = p.subject
            s.task        = p.task
            s.exam        = p.exam
            s.startTime   = p.startTime
            s.endTime     = p.endTime
            s.desc        = p.desc
            s.source      = StudySessionEntity.SessionSource.algorithm.rawValue
            s.isActive    = true
            s.isCompleted = false
            s.createdAt   = now
            s.schedule    = schedule
        }

        save()
        postChange()
    }

    // MARK: - Eliminació

    func deleteAllSessions() {
        let sessReq = NSFetchRequest<StudySessionEntity>(entityName: "StudySessionEntity")
        if let all = try? context.fetch(sessReq) { all.forEach { context.delete($0) } }
        let schedReq = NSFetchRequest<ScheduleEntity>(entityName: "ScheduleEntity")
        if let all = try? context.fetch(schedReq) { all.forEach { context.delete($0) } }
        save()
        postChange()
    }

    func delete(_ session: StudySessionEntity) {
        context.delete(session)
        save()
        postChange()
    }

    // MARK: - Canvi d'estat

    func markCompleted(_ session: StudySessionEntity, actualDurationMinutes: Int? = nil) {
        session.markCompleted()
        updateLearningProfile(for: session, wasCompleted: true,
                              actualDurationMinutes: actualDurationMinutes)
        if let startTime = session.startTime, let subjectName = session.subject?.name {
            DailyStatRepository.shared.record(
                sessionDate: startTime,
                subjectName: subjectName,
                colorHex:    session.subject?.colorHex ?? "#FF6B35",
                minutes:     actualDurationMinutes ?? session.durationMinutes
            )
        }
        save()
        postChange()
    }

    func markSkipped(_ session: StudySessionEntity) {
        session.markSkipped()
        updateLearningProfile(for: session, wasCompleted: false)
        save()
        postChange()
    }

    func update(_ session: StudySessionEntity,
                startTime: Date? = nil, endTime: Date? = nil, desc: String? = nil) {
        if let s = startTime { session.startTime = s }
        if let e = endTime   { session.endTime   = e }
        if let d = desc      { session.desc      = d }
        save()
        postChange()
    }

    // MARK: - Privat

    private func updateLearningProfile(
        for session: StudySessionEntity,
        wasCompleted: Bool,
        actualDurationMinutes: Int? = nil
    ) {
        guard let startTime   = session.startTime,
              let subjectName = session.subject?.name else { return }
        var profile = UserLearningProfile.load()
        IntelligentScheduler().updateProfile(
            &profile,
            subjectName:              subjectName,
            sessionDate:              startTime,
            scheduledDurationMinutes: session.durationMinutes,
            wasCompleted:             wasCompleted,
            actualDurationMinutes:    actualDurationMinutes
        )
        let hour = Calendar.current.component(.hour, from: startTime)
        BanditScheduler().updateReward(subjectName: subjectName, hour: hour,
                                       wasCompleted: wasCompleted)
    }

    private func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }

    private func postChange() {
        NotificationCenter.default.post(name: .studySessionsDidChange, object: nil)
        NotificationManager.shared.rescheduleAll()
    }
}

extension Notification.Name {
    static let studySessionsDidChange        = Notification.Name("studySessionsDidChange")
    static let scheduleRegenerationRequested = Notification.Name("scheduleRegenerationRequested")
}
