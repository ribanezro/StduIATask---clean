import Foundation
import CoreData
import SwiftUI


extension UserEntity {


    enum Language: String, CaseIterable {
        case catalan = "ca"
        case spanish = "es"
        case english = "en"

        var displayName: String {
            switch self {
            case .catalan: return "Català"
            case .spanish: return "Español"
            case .english: return "English"
            }
        }

        var flag: String {
            switch self {
            case .catalan: return "🇪🇸"
            case .spanish: return "🇪🇸"
            case .english: return "🇬🇧"
            }
        }

        var isDefault: Bool { self == .catalan }
    }


    enum DegreeType: String, CaseIterable {
        case bachelor  = "bachelor"
        case master    = "master"
        case doctorate = "doctorate"

        var displayName: String {
            switch self {
            case .bachelor:  return "Grau"
            case .master:    return "Màster"
            case .doctorate: return "Doctorat"
            }
        }

        var level: Int {
            switch self {
            case .bachelor:  return 1
            case .master:    return 2
            case .doctorate: return 3
            }
        }
    }


    enum Theme: String, CaseIterable {
        case light = "light"
        case dark  = "dark"
        case auto  = "auto"

        var displayName: String {
            switch self {
            case .light: return "Clar"
            case .dark:  return "Fosc"
            case .auto:  return "Automàtic"
            }
        }

        var emoji: String {
            switch self {
            case .light: return "☀️"
            case .dark:  return "🌙"
            case .auto:  return "⚙️"
            }
        }
    }


    var languageEnum: Language { Language(rawValue: language ?? "ca") ?? .catalan }
    var degreeEnum:   DegreeType { DegreeType(rawValue: degree ?? "") ?? .bachelor }

    func setLanguage(_ lang: Language) { language = lang.rawValue }
    func setDegree(_ deg: DegreeType)  { degree   = deg.rawValue }


    var subjectsArray: [SubjectEntity] {
        guard let context = managedObjectContext else { return [] }
        let request = SubjectEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SubjectEntity.name, ascending: true)]
        return (try? context.fetch(request)) ?? []
    }

    var allExams: [ExamEntity] {
        guard let context = managedObjectContext else { return [] }
        return (try? context.fetch(ExamEntity.fetchRequest())) ?? []
    }

    var allTasks: [TaskEntity] {
        guard let context = managedObjectContext else { return [] }
        return (try? context.fetch(TaskEntity.fetchRequest())) ?? []
    }


    var completedTasks: [TaskEntity] { allTasks.filter { $0.status == "completed" } }

    var overdueTasks: [TaskEntity] {
        let now = Date()
        return allTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < now && task.status != "completed"
        }
    }

    var upcomingTasks: [TaskEntity] {
        let now = Date()
        return allTasks
            .filter { task in
                guard task.status != "completed" else { return false }
                guard let dueDate = task.dueDate else { return true }
                return dueDate >= now
            }
            .sorted {
                guard let d1 = $0.dueDate, let d2 = $1.dueDate else { return false }
                return d1 < d2
            }
    }

    var highPriorityTasks: [TaskEntity] { allTasks.filter { $0.priority == TaskEntity.Priority.high.rawValue } }

    var completedTasksCount: Int { completedTasks.count }

    var taskCompletionPercentage: Double {
        let total = allTasks.count
        guard total > 0 else { return 0 }
        return (Double(completedTasksCount) / Double(total)) * 100
    }


    var upcomingExams: [ExamEntity] {
        let now = Date()
        return allExams
            .filter { ($0.examDate ?? .distantPast) > now }
            .sorted { ($0.examDate ?? .distantFuture) < ($1.examDate ?? .distantFuture) }
    }

    var nextExam: ExamEntity? { upcomingExams.first }

    var gradedExams: [ExamEntity] { allExams.filter { $0.grade > 0 } }

    var averageGradeAllExams: Double {
        let grades = gradedExams.map { $0.grade }.filter { $0 > 0 }
        guard !grades.isEmpty else { return 0 }
        return grades.reduce(0, +) / Double(grades.count)
    }

    var averageGradeFormatted: String { String(format: "%.2f", averageGradeAllExams) }


    var hoursStudiedFormatted: String { String(format: "%.0fh", hoursStudiedTotal) }

    var studyDaysApprox: Int { Int(hoursStudiedTotal) / 24 }

    var hasProfileImage: Bool { !(profileImageData?.isEmpty ?? true) }

    var profileImage: UIImage? {
        guard let data = profileImageData else { return nil }
        return UIImage(data: data)
    }

    var userInfoFormatted: String {
        [
            "🎓 \(degreeEnum.displayName)",
            "🏫 \(university ?? "Sense universitat")",
            "📧 \(email ?? "Sense email")"
        ].joined(separator: " · ")
    }


    var currentTheme: Theme {
        if let preferencesJSON,
           let data  = preferencesJSON.data(using: .utf8),
           let prefs = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let raw   = prefs["appTheme"] as? String,
           let theme = Theme(rawValue: raw) { return theme }
        return darkMode ? .dark : .light
    }

    var hasPreferences:  Bool { !(preferencesJSON?.isEmpty ?? true) }
    var hasAvailability: Bool { !(availabilityJSON?.isEmpty ?? true) }


    var dashboardSummary: DashboardSummary {
        DashboardSummary(
            subjectsCount:        subjectsArray.count,
            tasksRemaining:       upcomingTasks.count,
            overdueTasks:         overdueTasks.count,
            nextExam:             nextExam,
            completionPercentage: taskCompletionPercentage,
            averageGrade:         averageGradeAllExams,
            hoursStudied:         hoursStudiedTotal
        )
    }

    struct DashboardSummary {
        let subjectsCount:        Int
        let tasksRemaining:       Int
        let overdueTasks:         Int
        let nextExam:             ExamEntity?
        let completionPercentage: Double
        let averageGrade:         Double
        let hoursStudied:         Double
    }


    static func makePreview(
        name:       String = "Joan Garcia",
        email:      String = "joan@example.com",
        university: String = "UPC",
        degree:     String = "bachelor"
    ) -> UserEntity {
        let context = PersistenceController.preview.container.viewContext
        let entity  = UserEntity(context: context)
        entity.id                  = UUID()
        entity.name                = name
        entity.email               = email
        entity.university          = university
        entity.degree              = degree
        entity.language            = Language.catalan.rawValue
        entity.darkMode            = false
        entity.notificationsEnabled = true
        entity.hoursStudiedTotal   = 150.0
        entity.avgGrade            = 7.5
        entity.createdAt           = Date()
        entity.updatedAt           = Date()
        return entity
    }
}
