import Foundation
import CoreData
import SwiftUI

// MARK: - Extensions

extension SubjectEntity {

    // MARK: - Dificultat

    enum Difficulty: String, CaseIterable {
        case easy     = "easy"
        case medium   = "medium"
        case hard     = "hard"
        case veryHard = "veryHard"

        var displayName: String {
            switch self {
            case .easy:     return "Fàcil"
            case .medium:   return "Mitjana"
            case .hard:     return "Difícil"
            case .veryHard: return "Molt difícil"
            }
        }

        var emoji: String {
            switch self {
            case .easy:     return "🟢"
            case .medium:   return "🟡"
            case .hard:     return "🔴"
            case .veryHard: return "⚫"
            }
        }
    }

    // MARK: - Curs

    enum Year: Int, CaseIterable {
        case first  = 1
        case second = 2
        case third  = 3
        case fourth = 4

        var displayName: String {
            switch self {
            case .first:  return "1er Curs"
            case .second: return "2on Curs"
            case .third:  return "3er Curs"
            case .fourth: return "4rt Curs"
            }
        }

        var isValid: Bool { rawValue > 0 && rawValue <= 4 }
    }

    // MARK: - Color

    var color:    Color { Color(hex: colorHex ?? "#6645D6") }
    var hasColor: Bool  { !(colorHex?.isEmpty ?? true) }

    // MARK: - Col·leccions

    var examsArray: [ExamEntity] {
        (exams as? Set<ExamEntity> ?? []).sorted {
            ($0.examDate ?? .distantFuture) < ($1.examDate ?? .distantFuture)
        }
    }

    var tasksArray: [TaskEntity] {
        (tasks as? Set<TaskEntity> ?? []).sorted {
            ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture)
        }
    }

    // MARK: - Estadístiques

    var averageGrade: Double? {
        let grades = examsArray.map { $0.grade }.filter { $0 > 0 }
        guard !grades.isEmpty else { return nil }
        return grades.reduce(0, +) / Double(grades.count)
    }

    var averageGradeFormatted: String {
        guard let avg = averageGrade else { return "N/A" }
        return String(format: "%.2f", avg)
    }

    var examCount:    Int { examsArray.count }
    var taskCount:    Int { tasksArray.count }

    var upcomingExams:   [ExamEntity]  { examsArray.filter { $0.isUpcoming } }
    var upcomingTasks:   [TaskEntity]  { tasksArray.filter { $0.isActive } }
    var overdueTasks:    [TaskEntity]  { tasksArray.filter { $0.isOverdue } }
    var completedTasks:  [TaskEntity]  { tasksArray.filter { $0.isTaskCompleted } }

    var taskProgressPercentage: Double {
        guard taskCount > 0 else { return 0 }
        return (Double(completedTasks.count) / Double(taskCount)) * 100
    }

    var hasExams:        Bool { !examsArray.isEmpty }
    var hasTasks:        Bool { !tasksArray.isEmpty }
    var hasOverdueTasks: Bool { !overdueTasks.isEmpty }
    var hasTeacher:      Bool { !(teacher?.isEmpty ?? true) }

    // MARK: - Finalització

    // isFinished persisted in UserDefaults because CoreData schema would require migration
    private static let finishedSubjectsKey = "com.studiatask.finishedSubjects"

    var isFinished: Bool {
        get {
            guard let id = id?.uuidString else { return false }
            let list = UserDefaults.standard.stringArray(forKey: Self.finishedSubjectsKey) ?? []
            return list.contains(id)
        }
        set {
            guard let id = id?.uuidString else { return }
            var set = Set(UserDefaults.standard.stringArray(forKey: Self.finishedSubjectsKey) ?? [])
            if newValue { set.insert(id) } else { set.remove(id) }
            UserDefaults.standard.set(Array(set), forKey: Self.finishedSubjectsKey)
        }
    }

    var hasFinalExam: Bool {
        examsArray.contains { ExamEntity.ExamType(rawValue: $0.type ?? "") == .final }
    }

    // MARK: - Descripció

    // Used only in AI chat context (no languageStore access at model level)
    var infoFormatted: String {
        var info: [String] = []
        if hasTeacher          { info.append("👨‍🏫 \(teacher ?? "")") }
        if !examsArray.isEmpty { info.append("📋 \(examCount) exams") }
        if !tasksArray.isEmpty { info.append("✓ \(taskCount) tasks") }
        return info.joined(separator: " · ")
    }

    // MARK: - Preview

    static func makePreview(
        name:      String = "Programació",
        teacher:   String = "Dr. Josep Sanahuja",
        colorHex:  String = "#6645D6",
        credits:   Double = 6.0
    ) -> SubjectEntity {
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        let desc    = NSEntityDescription.entity(forEntityName: "SubjectEntity", in: context)!
        let entity  = SubjectEntity(entity: desc, insertInto: nil)
        entity.id        = UUID()
        entity.name      = name
        entity.teacher   = teacher
        entity.colorHex  = colorHex
        entity.createdAt = Date()
        entity.credits   = credits
        return entity
    }
}
