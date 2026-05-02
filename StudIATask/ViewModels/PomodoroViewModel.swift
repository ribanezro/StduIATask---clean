import Foundation
import Combine
import SwiftUI
import AudioToolbox
import ActivityKit

// MARK: - PomodoroViewModel

@MainActor
final class PomodoroViewModel: ObservableObject {

    // MARK: - Phase

    enum Phase: Equatable {
        case idle
        case working
        case shortBreak
        case longBreak
        case complete
    }

    // MARK: - Propietats

    @Published var phase: Phase = .idle
    @Published var timeRemaining: Int = 0
    @Published var totalTime: Int = 1
    @Published var pomodorosCompleted: Int = 0
    @Published var isRunning: Bool = false
    @Published var taskCompletionPrompt: TaskEntity? = nil

    private var endDate: Date?
    private var timerCancellable: AnyCancellable?
    private var backgroundObserver: AnyCancellable?
    private var foregroundObserver: AnyCancellable?

    @available(iOS 16.2, *)
    private var liveActivity: Activity<PomodoroActivityAttributes>? {
        get { _liveActivity as? Activity<PomodoroActivityAttributes> }
        set { _liveActivity = newValue }
    }
    private var _liveActivity: Any?

    private(set) var studySession: StudySessionEntity?
    private var prefs: StudyPreferences = .defaults

    // MARK: - Propietats derivades

    var progress: Double {
        guard totalTime > 0 else { return 0 }
        return 1.0 - Double(timeRemaining) / Double(totalTime)
    }

    var timeFormatted: String {
        let m = timeRemaining / 60
        let s = timeRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    var subjectName: String { studySession?.subject?.name ?? "" }

    var subjectColor: Color {
        Color(hex: studySession?.subject?.colorHex ?? "#FF6B35")
    }

    var phaseLabel: String {
        switch phase {
        case .idle:       return ""
        case .working:    return "Treballant"
        case .shortBreak: return "Descans curt"
        case .longBreak:  return "Descans llarg"
        case .complete:   return "Sessió completada"
        }
    }

    var phaseColor: Color {
        switch phase {
        case .working:    return subjectColor
        case .shortBreak: return .green
        case .longBreak:  return .blue
        default:          return .gray
        }
    }

    var totalPomodoros: Int { prefs.pomodoroSessionsBeforeLongBreak }

    // MARK: - Cicle de vida

    func start(session: StudySessionEntity, prefs: StudyPreferences) {
        self.studySession = session
        self.prefs = prefs
        pomodorosCompleted = 0
        setupBackgroundHandling()
        beginWorkPhase()
        if #available(iOS 16.2, *) {
            startLiveActivity()
        }
    }

    func pauseResume() {
        if isRunning {
            timerCancellable?.cancel()
            isRunning = false
            endDate = nil
        } else {
            resumeTimer()
        }
    }

    func skip() {
        timerCancellable?.cancel()
        if phase == .working {
            beginBreakPhase()
        } else if phase == .longBreak {
            markComplete()
        } else {
            beginWorkPhase()
        }
    }

    func markComplete() {
        timerCancellable?.cancel()
        isRunning = false
        phase = .complete
        if let session = studySession {
            let actualMinutes: Int? = pomodorosCompleted > 0
                ? pomodorosCompleted * prefs.pomodoroWorkMinutes
                : nil
            StudySessionRepository.shared.markCompleted(session, actualDurationMinutes: actualMinutes)
            NotificationCenter.default.post(name: .studySessionsDidChange, object: nil)
            if let task = session.task {
                if task.statusEnum == .pending {
                    TaskRepository.shared.update(task: task, status: .inProgress)
                }
                if isLastSessionForTask(task) {
                    taskCompletionPrompt = task
                }
            }
        }
        playAlarm()
        if #available(iOS 16.2, *) {
            endLiveActivity(dismiss: false)
        }
    }

    func markTaskCompleted() {
        guard let task = taskCompletionPrompt else { return }
        TaskRepository.shared.update(task: task, status: .completed)
        taskCompletionPrompt = nil
    }

    func addHoursToTask(_ hours: Double) {
        guard let task = taskCompletionPrompt else { return }
        let current = task.estimatedHours
        TaskRepository.shared.update(task: task, estimatedHours: current + hours)
        taskCompletionPrompt = nil
        NotificationCenter.default.post(name: .scheduleRegenerationRequested, object: nil)
    }

    func stop() {
        timerCancellable?.cancel()
        backgroundObserver = nil
        foregroundObserver = nil
        isRunning = false
        phase = .idle
        if #available(iOS 16.2, *) {
            endLiveActivity(dismiss: true)
        }
        studySession = nil
    }

    // MARK: - Control de fase

    private func beginWorkPhase() {
        phase = .working
        let seconds = prefs.pomodoroWorkMinutes * 60
        totalTime = seconds
        timeRemaining = seconds
        startTimer()
        if #available(iOS 16.2, *) { updateLiveActivity() }
    }

    private func beginBreakPhase() {
        pomodorosCompleted += 1
        let isLong = (pomodorosCompleted % prefs.pomodoroSessionsBeforeLongBreak) == 0
        if isLong {
            phase = .longBreak
            let seconds = prefs.pomodoroLongBreakMinutes * 60
            totalTime = seconds
            timeRemaining = seconds
        } else {
            phase = .shortBreak
            let seconds = prefs.pomodoroShortBreakMinutes * 60
            totalTime = seconds
            timeRemaining = seconds
        }
        playAlarm()
        startTimer()
        if #available(iOS 16.2, *) { updateLiveActivity() }
    }

    private func startTimer() {
        endDate = Date().addingTimeInterval(TimeInterval(timeRemaining))
        isRunning = true
        timerCancellable = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    private func resumeTimer() {
        endDate = Date().addingTimeInterval(TimeInterval(timeRemaining))
        isRunning = true
        timerCancellable = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    private func tick() {
        guard let end = endDate else { return }
        let remaining = max(0, Int(end.timeIntervalSince(Date())))
        timeRemaining = remaining
        if remaining == 0 {
            timerCancellable?.cancel()
            isRunning = false
            handlePhaseComplete()
        }
    }

    private func handlePhaseComplete() {
        if phase == .working {
            beginBreakPhase()
        } else if phase == .longBreak {
            markComplete()
        } else {
            playAlarm()
            beginWorkPhase()
        }
    }

    private func isLastSessionForTask(_ task: TaskEntity) -> Bool {
        let allSessions = (try? StudySessionRepository.shared.fetchAll()) ?? []
        let remaining = allSessions.filter {
            $0.task?.id == task.id && !$0.isCompleted
        }
        return remaining.isEmpty
    }

    // MARK: - Àudio

    private func playAlarm() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        AudioServicesPlaySystemSound(SystemSoundID(1322))
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }

    // MARK: - Live Activity

    @available(iOS 16.2, *)
    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled,
              let session = studySession else { return }
        let attributes = PomodoroActivityAttributes(
            subjectName: session.subject?.name ?? "",
            subjectColorHex: session.subject?.colorHex ?? "#FF6B35"
        )
        let state = PomodoroActivityAttributes.ContentState(
            phase: .working,
            pomodorosCompleted: pomodorosCompleted,
            totalPomodoros: totalPomodoros,
            phaseEndDate: endDate ?? Date().addingTimeInterval(TimeInterval(prefs.pomodoroWorkMinutes * 60))
        )
        let content = ActivityContent(state: state, staleDate: nil)
        liveActivity = try? Activity.request(
            attributes: attributes,
            content: content,
            pushType: nil
        )
    }

    @available(iOS 16.2, *)
    private func updateLiveActivity() {
        guard let activity = liveActivity else { return }
        let laPhase: PomodoroActivityAttributes.PomodoroPhase
        switch phase {
        case .working:    laPhase = .working
        case .shortBreak: laPhase = .shortBreak
        case .longBreak:  laPhase = .longBreak
        case .complete:   laPhase = .complete
        case .idle:       return
        }
        let state = PomodoroActivityAttributes.ContentState(
            phase: laPhase,
            pomodorosCompleted: pomodorosCompleted,
            totalPomodoros: totalPomodoros,
            phaseEndDate: endDate ?? Date()
        )
        let content = ActivityContent(state: state, staleDate: nil)
        Task { await activity.update(content) }
    }

    @available(iOS 16.2, *)
    private func endLiveActivity(dismiss: Bool) {
        guard let activity = liveActivity else { return }
        let finalState = PomodoroActivityAttributes.ContentState(
            phase: .complete,
            pomodorosCompleted: pomodorosCompleted,
            totalPomodoros: totalPomodoros,
            phaseEndDate: Date()
        )
        let content = ActivityContent(state: finalState, staleDate: nil)
        let policy: ActivityUIDismissalPolicy = dismiss ? .immediate : .default
        Task { await activity.end(content, dismissalPolicy: policy) }
        liveActivity = nil
    }

    // MARK: - Background

    private func setupBackgroundHandling() {
        backgroundObserver = NotificationCenter.default
            .publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in self?.handleBackground() }

        foregroundObserver = NotificationCenter.default
            .publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in self?.handleForeground() }
    }

    private func handleBackground() {}

    private func handleForeground() {
        guard isRunning, let end = endDate else { return }
        let remaining = max(0, Int(end.timeIntervalSince(Date())))
        timeRemaining = remaining
        if remaining == 0 {
            timerCancellable?.cancel()
            isRunning = false
            handlePhaseComplete()
        } else {
            timerCancellable?.cancel()
            timerCancellable = Timer.publish(every: 0.5, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in self?.tick() }
        }
    }
}
