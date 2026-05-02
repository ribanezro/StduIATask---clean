import Foundation
import CoreData
import Combine

// MARK: - ExamViewModel

final class ExamViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var exams:     [ExamEntity] = []
    @Published var isLoading  = false
    @Published var error:     String?

    private let repository   = ExamRepository.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() {
        NotificationCenter.default.publisher(for: .examsDidChange)
            .sink { [weak self] _ in self?.loadExams() }
            .store(in: &cancellables)
    }

    // MARK: - Consultes

    func loadExams(for subject: SubjectEntity? = nil) {
        isLoading = true
        DispatchQueue.main.async {
            self.exams = self.repository.fetchAll(for: subject)
            self.isLoading = false
        }
    }

    // MARK: - Escriptura

    func addExam(
        name: String,
        examDate: Date,
        startHour: Date?,
        endHour: Date?,
        type: String?,
        location: String?,
        grade: Double?,
        notes: String?,
        subject: SubjectEntity
    ) {
        repository.add(name: name, examDate: examDate, startHour: startHour, endHour: endHour,
                       type: type, location: location, grade: grade, notes: notes, subject: subject)
        loadExams(for: subject)
        NotificationCenter.default.post(name: .examsDidChange, object: nil)
        ScheduleChangeDetector.shared.reportChange(.examAdded(name))
    }

    func updateExam(
        _ exam: ExamEntity,
        name: String,
        examDate: Date,
        startHour: Date?,
        endHour: Date?,
        type: String?,
        location: String?,
        grade: Double?,
        notes: String?
    ) {
        repository.update(exam: exam, name: name, examDate: examDate, startHour: startHour,
                          endHour: endHour, type: type, location: location,
                          grade: grade, notes: notes)
        loadExams(for: exam.examSubject)
        NotificationCenter.default.post(name: .examsDidChange, object: nil)
    }

    // MARK: - Eliminació

    func deleteExam(_ exam: ExamEntity) {
        let name = exam.name ?? ""
        repository.delete(exam)
        loadExams(for: exam.examSubject)
        NotificationCenter.default.post(name: .examsDidChange, object: nil)
        ScheduleChangeDetector.shared.reportChange(.examDeleted(name))
    }
}
