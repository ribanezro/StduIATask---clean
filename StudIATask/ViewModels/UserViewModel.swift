import Foundation
import Combine
import SwiftUI

// MARK: - UserViewModel

final class UserViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var user: UserEntity?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var dashboardSummary: UserEntity.DashboardSummary?
    @Published var nextExam: ExamEntity?

    @ObservedObject private var repository = UserRepository.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() { setupBindings() }

    // MARK: - Configuració

    private func setupBindings() {
        repository.$user
            .receive(on: DispatchQueue.main)
            .assign(to: &$user)

        repository.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)

        repository.$error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                }
            }
            .store(in: &cancellables)

        $user
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                if let user {
                    self?.dashboardSummary = user.dashboardSummary
                    self?.nextExam = user.nextExam
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Consultes

    func loadUser() { repository.loadUser() }

    // MARK: - Actualització

    func createOrUpdateUser(
        name: String,
        email: String,
        university: String,
        degree: String,
        language: String = "ca",
        darkMode: Bool = false,
        notificationsEnabled: Bool = true
    ) {
        repository.save(name: name, email: email, university: university, degree: degree,
                        language: language, darkMode: darkMode,
                        notificationsEnabled: notificationsEnabled)
    }

    func updateUserInfo(name: String? = nil, email: String? = nil,
                        university: String? = nil, degree: String? = nil) {
        guard let user else { return }
        repository.updateUser(user, name: name, email: email,
                              university: university, degree: degree)
    }

    func updateLanguage(_ language: UserEntity.Language) {
        guard let user else { return }
        repository.updateUser(user, language: language.rawValue)
    }

    func updateTheme(_ theme: UserEntity.Theme) {
        guard let user else { return }
        repository.updateUser(user, darkMode: theme == .dark)
        var merged: [String: Any] = [:]
        if let prefsJSON = user.preferencesJSON,
           let data = prefsJSON.data(using: .utf8),
           let decoded = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            merged = decoded
        }
        merged["appTheme"] = theme.rawValue
        repository.updatePreferences(merged)
    }

    func updateNotifications(_ enabled: Bool) {
        guard let user else { return }
        repository.updateUser(user, notificationsEnabled: enabled)
    }

    func updateProfileImage(_ imageData: Data) {
        guard let user else { return }
        repository.updateUser(user, profileImageData: imageData)
    }

    func updatePreferences(_ preferences: [String: Any]) {
        repository.updatePreferences(preferences)
    }

    func updateStudyPreferences(_ prefs: StudyPreferences) {
        var merged: [String: Any] = [:]
        if let json = user?.preferencesJSON,
           let data = json.data(using: .utf8),
           let decoded = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            merged = decoded
        }
        merged["maxDailyStudyHours"]              = prefs.maxDailyStudyHours
        merged["studyStartHour"]                  = prefs.studyStartHour
        merged["studyEndHour"]                    = prefs.studyEndHour
        merged["sessionDurationMinutes"]          = prefs.sessionDurationMinutes
        merged["minSessionMinutes"]               = prefs.minSessionMinutes
        merged["weeklyStudyHoursPerSubject"]      = prefs.weeklyStudyHoursPerSubject
        merged["pomodoroWorkMinutes"]             = prefs.pomodoroWorkMinutes
        merged["pomodoroShortBreakMinutes"]       = prefs.pomodoroShortBreakMinutes
        merged["pomodoroLongBreakMinutes"]        = prefs.pomodoroLongBreakMinutes
        merged["pomodoroSessionsBeforeLongBreak"] = prefs.pomodoroSessionsBeforeLongBreak
        repository.updatePreferences(merged)
    }

    func updateAvailability(_ availability: [String: Any]) {
        repository.updateAvailability(availability)
        ScheduleChangeDetector.shared.reportChange(.availabilityChanged)
    }

    func addStudyHours(_ hours: Int16) { repository.addStudyHours(hours) }

    func updateAverageGrade(_ grade: Double) { repository.updateAverageGrade(grade) }

    // MARK: - Eliminació

    func deleteUserAccount() { repository.deleteUser() }

    // MARK: - Propietats derivades

    var isLoggedIn:               Bool                  { user != nil }
    var userLanguage:             UserEntity.Language   { user?.languageEnum ?? .catalan }
    var userDegree:               UserEntity.DegreeType { user?.degreeEnum ?? .bachelor }
    var currentTheme:             UserEntity.Theme      { user?.currentTheme ?? .auto }
    var userSubjects:             [SubjectEntity]       { user?.subjectsArray ?? [] }
    var upcomingTasks:            [TaskEntity]          { user?.upcomingTasks ?? [] }
    var overdueTasks:             [TaskEntity]          { user?.overdueTasks ?? [] }
    var upcomingExams:            [ExamEntity]          { user?.upcomingExams ?? [] }
    var completedTasksCount:      Int                   { user?.completedTasksCount ?? 0 }
    var taskCompletionPercentage: Double                { user?.taskCompletionPercentage ?? 0 }
    var averageGrade:             Double                { user?.averageGradeAllExams ?? 0 }
    var userInfoFormatted:        String                { user?.userInfoFormatted ?? "—" }
}
