import Foundation
import Combine

// MARK: - StudySessionViewModel

@MainActor
final class StudySessionViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var allSessions:   [StudySessionEntity] = []
    @Published var todaySessions: [StudySessionEntity] = []
    @Published var weekSessions:  [StudySessionEntity] = []
    @Published var isGenerating   = false
    @Published var warnings:      [String] = []
    @Published var errorMessage:  String?

    private let sessionRepo = StudySessionRepository.shared
    private let taskRepo    = TaskRepository.shared
    private let examRepo    = ExamRepository.shared
    private let userRepo    = UserRepository.shared
    private let blockedRepo = BlockedTimeRepository.shared
    private let holidayRepo = HolidayRepository.shared

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() {
        NotificationCenter.default
            .publisher(for: .studySessionsDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.loadSessions() }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: .scheduleRegenerationRequested)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                Task { await self.generateSchedule() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Consultes

    func loadSessions() {
        allSessions   = (try? sessionRepo.fetchAll()) ?? []
        todaySessions = (try? sessionRepo.fetchForDay(Date())) ?? []
        weekSessions  = (try? sessionRepo.fetchForWeek(containing: Date())) ?? []
    }

    func sessionsForDay(_ date: Date) -> [StudySessionEntity] {
        (try? sessionRepo.fetchForDay(date)) ?? []
    }

    func sessionsForWeek(containing date: Date) -> [StudySessionEntity] {
        (try? sessionRepo.fetchForWeek(containing: date)) ?? []
    }

    // MARK: - Escriptura

    func addSession(subject: SubjectEntity,
                    task: TaskEntity? = nil,
                    exam: ExamEntity? = nil,
                    startTime: Date,
                    endTime: Date,
                    desc: String? = nil) {
        sessionRepo.add(subject: subject, task: task, exam: exam,
                        startTime: startTime, endTime: endTime, desc: desc, source: .manual)
        loadSessions()
    }

    func markCompleted(_ session: StudySessionEntity, actualDurationMinutes: Int? = nil) {
        sessionRepo.markCompleted(session, actualDurationMinutes: actualDurationMinutes)
        loadSessions()
    }

    func markSkipped(_ session: StudySessionEntity) {
        sessionRepo.markSkipped(session)
        loadSessions()
    }

    func delete(_ session: StudySessionEntity) {
        sessionRepo.delete(session)
        loadSessions()
    }

    func reschedule(_ session: StudySessionEntity, newStart: Date, newEnd: Date) {
        sessionRepo.update(session, startTime: newStart, endTime: newEnd)
        loadSessions()
    }

    // MARK: - Generació d'horari

    func generateSchedule(horizonDays: Int = 14) async {
        isGenerating = true
        warnings     = []
        errorMessage = nil

        let tasks    = (try? taskRepo.fetchAll()) ?? []
        let exams    = (try? examRepo.fetchAll()) ?? []
        let blocked  = (try? blockedRepo.fetchAll()) ?? []
        let holidays = (try? holidayRepo.fetchAll()) ?? []
        let subjects = (try? SubjectRepository.shared.fetchAll()) ?? []
        let user     = userRepo.user
        let prefs    = user?.studyPreferences ?? .defaults
        let avail    = user?.weeklyAvailability ?? .defaults

        let now = Date()
        let existing = ((try? sessionRepo.fetchAll()) ?? []).filter {
            !($0.sourceEnum == .algorithm && !$0.isCompleted &&
              ($0.startTime ?? .distantPast) > now)
        }

        let dynamicHorizon: Int = {
            var candidates: [Date] = []
            candidates += exams.compactMap { $0.examDate }.filter { $0 > now }
            candidates += tasks.compactMap { t in t.isActive ? t.dueDate : nil }
                               .compactMap { $0 }.filter { $0 > now }
            if let last = candidates.max() {
                let days = Calendar.current.dateComponents([.day], from: now, to: last).day ?? horizonDays
                return max(horizonDays, days + 1)
            }
            let allSubjects = (try? SubjectRepository.shared.fetchAll()) ?? []
            if let latestCreation = allSubjects.compactMap({ $0.createdAt }).max() {
                let expiry = Calendar.current.date(byAdding: .month, value: 4, to: latestCreation) ?? now
                if expiry > now {
                    let days = Calendar.current.dateComponents([.day], from: now, to: expiry).day ?? horizonDays
                    return max(horizonDays, days)
                }
            }
            return horizonDays
        }()

        let input = SchedulerInput(
            tasks:            tasks,
            exams:            exams,
            blockedTimes:     blocked,
            existingSessions: existing,
            preferences:      prefs,
            availability:     avail,
            holidays:         holidays,
            horizonDays:      dynamicHorizon,
            subjects:         subjects
        )

        let result = await Task.detached(priority: .userInitiated) {
            StudySchedulerAlgorithm.run(input)
        }.value

        sessionRepo.applyAlgorithmResult(result.proposals)
        warnings = result.warnings
        loadSessions()
        isGenerating = false
    }

    // MARK: - Propietats derivades

    var completedTodayCount: Int  { todaySessions.filter { $0.isCompleted }.count }
    var totalTodayHours:     Double { todaySessions.reduce(0) { $0 + $1.durationHours } }
    var completedTodayHours: Double { todaySessions.filter { $0.isCompleted }.reduce(0) { $0 + $1.durationHours } }

    var nextUpcomingSession: StudySessionEntity? {
        allSessions
            .filter { !$0.isCompleted && ($0.startTime ?? .distantPast) >= Date() }
            .min { ($0.startTime ?? .distantFuture) < ($1.startTime ?? .distantFuture) }
    }

    var hasGeneratedSchedule: Bool {
        allSessions.contains { $0.sourceEnum == .algorithm }
    }
}
