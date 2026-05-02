import Foundation
import CoreData
import Combine

// MARK: - UserRepository

final class UserRepository: NSObject, ObservableObject {

    static let shared = UserRepository()

    @Published var user: UserEntity?
    @Published var isLoading = false
    @Published var error: RepositoryError?

    private let persistenceController = PersistenceController.shared
    private let context: NSManagedObjectContext

    override init() {
        self.context = persistenceController.container.viewContext
        super.init()
        setupNotifications()
        Task { [weak self] in
            await self?.persistenceController.awaitStoreLoaded()
            self?.loadUser()
        }
    }

    // MARK: - Configuració

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contextDidChange),
            name: NSManagedObjectContext.didChangeObjectsNotification,
            object: context
        )
    }

    @objc private func contextDidChange() {
        DispatchQueue.main.async { self.loadUser() }
    }

    // MARK: - Consultes

    func loadUser() {
        isLoading = true
        let request = UserEntity.fetchRequest()
        do {
            let results = try context.fetch(request)
            DispatchQueue.main.async {
                self.user = results.first
                self.isLoading = false
            }
        } catch {
            DispatchQueue.main.async {
                self.error = .fetchFailed(error.localizedDescription)
                self.isLoading = false
            }
        }
    }

    func fetchUser(by id: UUID) -> UserEntity? {
        let request = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try? context.fetch(request).first
    }

    // MARK: - Escriptura

    func save(
        name: String,
        email: String,
        university: String,
        degree: String,
        language: String = "ca",
        darkMode: Bool = false,
        notificationsEnabled: Bool = true
    ) {
        Task { [weak self] in
            guard let self else { return }
            await persistenceController.awaitStoreLoaded()
            if let existingUser = self.user {
                self.updateUser(existingUser, name: name, email: email, university: university,
                                degree: degree, language: language, darkMode: darkMode,
                                notificationsEnabled: notificationsEnabled)
            } else {
                let newUser = UserEntity(context: self.context)
                newUser.id = UUID()
                newUser.name = name
                newUser.email = email
                newUser.university = university
                newUser.degree = degree
                newUser.language = language
                newUser.darkMode = darkMode
                newUser.notificationsEnabled = notificationsEnabled
                newUser.createdAt = Date()
                newUser.updatedAt = Date()
                newUser.hoursStudiedTotal = 0.0
                newUser.avgGrade = 0.0
                self.persistSave()
                DispatchQueue.main.async { self.user = newUser }
            }
        }
    }

    func updateUser(
        _ user: UserEntity,
        name: String? = nil,
        email: String? = nil,
        university: String? = nil,
        degree: String? = nil,
        language: String? = nil,
        darkMode: Bool? = nil,
        notificationsEnabled: Bool? = nil,
        profileImageData: Data? = nil,
        hoursStudiedTotal: Double? = nil,
        avgGrade: Double? = nil,
        preferencesJSON: String? = nil,
        availabilityJSON: String? = nil
    ) {
        Task { [weak self] in
            guard let self else { return }
            await persistenceController.awaitStoreLoaded()
            if let name               = name               { user.name               = name }
            if let email              = email              { user.email              = email }
            if let university         = university         { user.university         = university }
            if let degree             = degree             { user.degree             = degree }
            if let language           = language           { user.language           = language }
            if let darkMode           = darkMode           { user.darkMode           = darkMode }
            if let notificationsEnabled = notificationsEnabled { user.notificationsEnabled = notificationsEnabled }
            if let profileImageData   = profileImageData   { user.profileImageData   = profileImageData }
            if let hoursStudiedTotal  = hoursStudiedTotal  { user.hoursStudiedTotal  = hoursStudiedTotal }
            if let avgGrade           = avgGrade           { user.avgGrade           = avgGrade }
            if let preferencesJSON    = preferencesJSON    { user.preferencesJSON    = preferencesJSON }
            if let availabilityJSON   = availabilityJSON   { user.availabilityJSON   = availabilityJSON }
            user.updatedAt = Date()
            self.persistSave()
        }
    }

    func updatePreferences(_ preferences: [String: Any]) {
        Task { [weak self] in
            guard let self, let user = self.user else { return }
            await persistenceController.awaitStoreLoaded()
            if let jsonData = try? JSONSerialization.data(withJSONObject: preferences) {
                user.preferencesJSON = String(data: jsonData, encoding: .utf8)
                user.updatedAt = Date()
                self.persistSave()
            }
        }
    }

    func updateAvailability(_ availability: [String: Any]) {
        Task { [weak self] in
            guard let self, let user = self.user else { return }
            await persistenceController.awaitStoreLoaded()
            if let jsonData = try? JSONSerialization.data(withJSONObject: availability) {
                user.availabilityJSON = String(data: jsonData, encoding: .utf8)
                user.updatedAt = Date()
                self.persistSave()
            }
        }
    }

    func addStudyHours(_ hours: Int16) {
        Task { [weak self] in
            guard let self, let user = self.user else { return }
            await persistenceController.awaitStoreLoaded()
            user.hoursStudiedTotal += Double(hours)
            user.updatedAt = Date()
            self.persistSave()
        }
    }

    func updateAverageGrade(_ grade: Double) {
        Task { [weak self] in
            guard let self, let user = self.user else { return }
            await persistenceController.awaitStoreLoaded()
            user.avgGrade = grade
            user.updatedAt = Date()
            self.persistSave()
        }
    }

    // MARK: - Eliminació

    func deleteUser() {
        Task { [weak self] in
            guard let self, let user = self.user else { return }
            await persistenceController.awaitStoreLoaded()
            for subject in user.subjectsArray { context.delete(subject) }
            context.delete(user)
            persistSave()
            DispatchQueue.main.async { self.user = nil }
        }
    }

    // MARK: - Persistència

    private func persistSave() { persistenceController.save() }

    deinit { NotificationCenter.default.removeObserver(self) }
}

// MARK: - RepositoryError

enum RepositoryError: Error, LocalizedError {
    case fetchFailed(String)
    case saveFailed(String)
    case deleteFailed(String)
    case notFound

    var errorDescription: String? {
        switch self {
        case .fetchFailed(let message):  return "Fetch failed: \(message)"
        case .saveFailed(let message):   return "Save failed: \(message)"
        case .deleteFailed(let message): return "Delete failed: \(message)"
        case .notFound:                  return "User not found"
        }
    }
}
