import Foundation
import CoreData

// MARK: - Extensions

extension ExamEntity {

    // MARK: - Tipus d'examen

    enum ExamType: String, CaseIterable {
        case partial   = "partial"
        case final     = "final"
        case practical = "practical"
        case oral      = "oral"
        case written   = "written"
        case other     = "other"

        var displayName: String {
            switch self {
            case .partial:   return "Parcial"
            case .final:     return "Final"
            case .practical: return "Pràctic"
            case .oral:      return "Oral"
            case .written:   return "Escrit"
            case .other:     return "Altres"
            }
        }

        var emoji: String {
            switch self {
            case .partial:   return "📋"
            case .final:     return "🏁"
            case .practical: return "🔬"
            case .oral:      return "🎤"
            case .written:   return "✏️"
            case .other:     return "📌"
            }
        }

        var isStandard:  Bool { self == .written || self == .partial || self == .final }
        var isPractical: Bool { self == .practical || self == .oral }
    }

    // MARK: - Estat de nota

    enum GradeStatus: String, CaseIterable {
        case notGraded = "notGraded"
        case passed    = "passed"
        case failed    = "failed"
        case excellent = "excellent"

        var displayName: String {
            switch self {
            case .notGraded: return "Sense calificar"
            case .passed:    return "Aprovat"
            case .failed:    return "Suspès"
            case .excellent: return "Excel·lent"
            }
        }

        var emoji: String {
            switch self {
            case .notGraded: return "❓"
            case .passed:    return "✅"
            case .failed:    return "❌"
            case .excellent: return "⭐"
            }
        }

        var isPassed: Bool { self == .passed || self == .excellent }
        var isFailed: Bool { self == .failed }
    }

    // MARK: - Propietats

    var examTypeEnum: ExamType { ExamType(rawValue: type ?? "") ?? .other }

    func setExamType(_ type: ExamType) { self.type = type.rawValue }
    static func suggestedStudyHours(examType: ExamType, subjectWeeklyHours: Double) -> Double {
        switch examType {
        case .final:   return max(15.0, subjectWeeklyHours * 3.0)
        case .partial: return max(8.0,  subjectWeeklyHours * 1.5)
        default:       return max(4.0,  subjectWeeklyHours * 1.0)
        }
    }
    var isUpcoming: Bool { (examDate ?? .distantPast) > Date() }
    var isPast:     Bool { (examDate ?? .distantFuture) < Date() }

    var isToday: Bool {
        guard let examDate else { return false }
        return Calendar.current.isDateInToday(examDate)
    }

    var daysUntilExam: Int? {
        guard let examDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: examDate).day
    }

    private static let examDateFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short; return f
    }()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter(); f.timeStyle = .short; return f
    }()

    var examDateFormatted: String {
        guard let examDate else { return "—" }
        return Self.examDateFormatter.string(from: examDate)
    }

    var daysSinceExam: Int? {
        guard let examDate, isPast else { return nil }
        return Calendar.current.dateComponents([.day], from: examDate, to: Date()).day
    }

    

    var durationMinutes: Int? {
        guard let startHour, let endHour else { return nil }
        return Int(endHour.timeIntervalSince(startHour) / 60)
    }

    var durationFormatted: String {
        guard let minutes = durationMinutes else { return "N/A" }
        let hours = minutes / 60
        let mins  = minutes % 60
        return hours > 0 ? "\(hours)h \(mins)m" : "\(mins)m"
    }

    var startHourFormatted: String {
        guard let startHour else { return "N/A" }
        return Self.timeFormatter.string(from: startHour)
    }

    var endHourFormatted: String {
        guard let endHour else { return "N/A" }
        return Self.timeFormatter.string(from: endHour)
    }

    // MARK: - Qualificació

    var gradeStatus: GradeStatus {
        if grade <= 0  { return .notGraded }
        if grade >= 9  { return .excellent }
        if grade >= 5  { return .passed }
        return .failed
    }

    var gradeFormatted: String { grade > 0 ? String(format: "%.2f", grade) : "N/A" }

    var hasGrade:    Bool { grade > 0 }
    var hasLocation: Bool { !(location?.isEmpty ?? true) }
    var hasNotes:    Bool { !(notes?.isEmpty ?? true) }

    // MARK: - Preview

    static func makePreview(
        name:     String   = "Matemàtiques Parcial",
        type:     ExamType = .partial,
        grade:    Double   = 8.5,
        examDate: Date     = Date().addingTimeInterval(86400 * 7),
        location: String   = "Aula 101"
    ) -> ExamEntity {
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        let desc    = NSEntityDescription.entity(forEntityName: "ExamEntity", in: context)!
        let entity  = ExamEntity(entity: desc, insertInto: nil)
        entity.id        = UUID()
        entity.name      = name
        entity.type      = type.rawValue
        entity.examDate  = examDate
        entity.startHour = examDate
        entity.endHour   = examDate.addingTimeInterval(3600)
        entity.grade     = grade
        entity.location  = location
        entity.createdAt = Date()
        return entity
    }
}
