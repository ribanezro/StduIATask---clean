import Foundation
import Combine
import CoreData

// MARK: - SubjectViewModel

@MainActor
final class SubjectViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var subjects: [SubjectEntity] = []
    @Published var isLoading = false
    @Published var error: String?

    private let repository = SubjectRepository.shared

    // MARK: - Consultes

    func loadSubjects() {
        isLoading = true
        error = nil
        do {
            subjects = try repository.fetchAll()
        } catch {
            self.error = "No s'han pogut carregar les assignatures"
        }
        isLoading = false
    }

    // MARK: - Escriptura

    func addSubject(
        name: String,
        colorHex: String,
        teacher: String?,
        semester: String?,
        courseYear: Int16,
        credits: Double = 6.0,
    ) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            error = "El nom de l'assignatura és obligatori"
            return
        }
        repository.add(name: name, colorHex: colorHex, teacher: teacher,
                       semester: semester, courseYear: courseYear)
        loadSubjects()
    }

    // MARK: - Eliminació

    func deleteSubject(_ subject: SubjectEntity) {
        do {
            try repository.delete(subject)
            subjects.removeAll { $0.objectID == subject.objectID }
        } catch {
            self.error = "No s'ha pogut eliminar l'assignatura"
        }
    }
}
