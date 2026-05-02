import SwiftUI
import Combine
import CoreData

// MARK: - HomeView

struct HomeView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @EnvironmentObject private var sessionVM: StudySessionViewModel
    @EnvironmentObject private var scheduleGenerator: ScheduleGeneratorViewModel

    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var pomodoroVM   = PomodoroViewModel()
    @StateObject private var statsVM      = StatsViewModel()

    @State private var currentTime  = Date()
    @State private var showAddMenu  = false
    @State private var showGenerateMenu = false
    @State private var showPomodoro = false

    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    // MARK: - Helpers

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: currentTime)
        if hour < 14 { return languageStore.strings.greeting_morning }
        if hour < 20 { return languageStore.strings.greeting_afternoon }
        return languageStore.strings.greeting_evening
    }

    var userName: String {
        userViewModel.user?.name?.split(separator: " ").first.map(String.init) ?? languageStore.strings.student
    }

    var userInitials: String {
        guard let name = userViewModel.user?.name?.trimmingCharacters(in: .whitespacesAndNewlines),
              !name.isEmpty else { return "ST" }
        let parts = name.split(separator: " ").map { String($0) }
        if parts.count >= 2,
           let first = parts.first?.first,
           let last  = parts.dropFirst().first?.first {
            return String(first).uppercased() + String(last).uppercased()
        } else if let first = name.first {
            return (String(first) + (name.dropFirst().first.map { String($0) } ?? "")).uppercased()
        }
        return "ST"
    }

    private var activeSessionID: NSManagedObjectID? {
        guard pomodoroVM.phase != .idle, pomodoroVM.phase != .complete else { return nil }
        return pomodoroVM.studySession?.objectID
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                theme.palette.background.ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {

                        HeroHeader(greeting: greeting, userName: userName, initials: userInitials)
                            .environmentObject(theme)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)

                        Button { withAnimation { showAddMenu = true } } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(theme.palette.primaryOrange)
                                Text(languageStore.strings.add_item)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(theme.palette.textPrimary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.primaryOrange.opacity(0.25), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)

                        if pomodoroVM.phase != .idle && pomodoroVM.phase != .complete {
                            ActivePomodoroBar(vm: pomodoroVM) {
                                showPomodoro = true
                            }
                            .environmentObject(theme)
                            .padding(.horizontal, 20)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if let next = sessionVM.nextUpcomingSession {
                            NextSessionCard(session: next) {
                                let prefs = session.userViewModel.user?.studyPreferences ?? .defaults
                                pomodoroVM.start(session: next, prefs: prefs)
                                showPomodoro = true
                            }
                            .environmentObject(theme)
                            .padding(.horizontal, 20)
                        }

                        TodaySessionsSection(sessionVM: sessionVM,
                                             activeSessionObjectID: activeSessionID,
                                             showGenerateMenu: $showGenerateMenu)
                            .environmentObject(theme)
                            .padding(.horizontal, 20)

                        UpcomingDeadlinesSection(userViewModel: userViewModel)
                            .environmentObject(theme)
                            .padding(.horizontal, 20)

                        HomeTasksLinkSection()
                            .environmentObject(theme)
                            .padding(.horizontal, 20)

                        HomeStatsSection(vm: statsVM)
                            .environmentObject(theme)
                            .padding(.horizontal, 20)

                        Spacer(minLength: 100)
                    }
                    .padding(.vertical, 12)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: pomodoroVM.phase)
                }

                if sessionVM.isGenerating || scheduleGenerator.isGenerating {
                    Color.black.opacity(0.35).ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.4)
                            .tint(theme.palette.primaryOrange)
                        Text(languageStore.strings.generating_schedule)
                            .font(.headline)
                            .foregroundStyle(theme.palette.textPrimary)
                    }
                    .padding(32)
                    .background(RoundedRectangle(cornerRadius: 20).fill(theme.palette.cardBackground))
                }

                AddMenuOverlay(isPresented: $showAddMenu)
                    .environmentObject(theme)

            }
            .toolbar(.hidden, for: .navigationBar)
            .overlay {
                AlgorithmPickerMenu(isPresented: $showGenerateMenu) { algo in
                    Task {
                        await scheduleGenerator.generateSchedule(algorithm: algo)
                        sessionVM.loadSessions()
                        statsVM.load()
                    }
                }
                .environmentObject(theme)
                .zIndex(1000)
            }
            .overlay {
                ScheduleComparisonOverlay(comparison: $scheduleGenerator.lastComparison)
                    .environmentObject(theme)
                    .zIndex(1001)
            }
        }
        .onAppear {
            userViewModel.loadUser()
            sessionVM.loadSessions()
            statsVM.load()
        }
        .onReceive(timer) { _ in
            currentTime = Date()
            sessionVM.loadSessions()
        }
        .onReceive(NotificationCenter.default.publisher(for: .studySessionsDidChange)) { _ in
            sessionVM.loadSessions()
            statsVM.load()
        }
        .onReceive(NotificationCenter.default.publisher(for: .studiaDataDidChange)) { _ in
            sessionVM.loadSessions()
            statsVM.load()
        }
        .fullScreenCover(isPresented: $showPomodoro) {
            PomodoroView(vm: pomodoroVM)
                .environmentObject(theme)
                .environmentObject(languageStore)
        }
    }
}

// MARK: - Hero Header

struct HeroHeader: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    let greeting: String
    let userName: String
    let initials: String

    var dateString: String {
        let formatter = DateFormatter()
        let localeID: String
        switch languageStore.current {
        case .ca: localeID = "ca_ES"
        case .es: localeID = "es_ES"
        case .en: localeID = "en_US"
        }
        formatter.locale = Locale(identifier: localeID)
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: Date()).capitalized
    }

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(greeting), \(userName)")
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(dateString)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.palette.textSecondary)
            }

            Spacer()

            NavigationLink(destination: UserProfileView()) {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(LinearGradient(
                            colors: [theme.palette.primaryOrange, theme.palette.primaryOrange.opacity(0.7)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 52, height: 52)
                        .overlay(Circle().stroke(theme.palette.cardBackground, lineWidth: 3))
                        .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 8, y: 4)
                        .overlay(
                            Text(initials)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        )
                    Circle()
                        .fill(Color.green)
                        .frame(width: 16, height: 16)
                        .overlay(Circle().stroke(theme.palette.background, lineWidth: 3))
                        .offset(x: 2, y: -2)
                }
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Today's Sessions Section

struct TodaySessionsSection: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var sessionVM: StudySessionViewModel
    var activeSessionObjectID: NSManagedObjectID?
    @Binding var showGenerateMenu: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageStore.strings.today)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                Spacer()
                if !sessionVM.todaySessions.isEmpty {
                    let done  = sessionVM.completedTodayCount
                    let total = sessionVM.todaySessions.count
                    Text(languageStore.strings.completed_count(done, total))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }

            if sessionVM.todaySessions.isEmpty {
                if sessionVM.hasGeneratedSchedule {
                    TodayAllDoneView()
                        .environmentObject(theme)
                } else {
                    GenerateScheduleCTA {
                        withAnimation { showGenerateMenu = true }
                    }
                    .environmentObject(theme)
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(sessionVM.todaySessions, id: \.objectID) { s in
                        HomeTimelineItem(
                            session: s,
                            isActive: s.objectID == activeSessionObjectID
                        ) {
                            sessionVM.markCompleted(s)
                        }
                        .environmentObject(theme)
                    }
                }
            }
        }
    }
}

// MARK: - Upcoming Deadlines Section

struct UpcomingDeadlinesSection: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var userViewModel: UserViewModel

    private var nextExam: ExamEntity? { userViewModel.upcomingExams.first }
    private var nextTask: TaskEntity? { userViewModel.upcomingTasks.first }

    var body: some View {
        let hasContent = nextExam != nil || nextTask != nil
        if hasContent {
            VStack(alignment: .leading, spacing: 12) {
                Text(languageStore.strings.upcoming)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)

                HStack(spacing: 12) {
                    if let exam = nextExam {
                        DeadlineCard(
                            icon: "graduationcap.fill",
                            label: languageStore.strings.exam_label,
                            title: exam.name ?? languageStore.strings.exam_label,
                            date: exam.examDate,
                            color: .red
                        )
                        .environmentObject(theme)
                    }
                    if let task = nextTask {
                        DeadlineCard(
                            icon: "checkmark.circle.fill",
                            label: languageStore.strings.task_label,
                            title: task.name ?? languageStore.strings.task_label,
                            date: task.dueDate,
                            color: theme.palette.primaryOrange
                        )
                        .environmentObject(theme)
                    }
                }
            }
        }
    }
}

// MARK: - DeadlineCard

struct DeadlineCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    let icon: String
    let label: String
    let title: String
    let date: Date?
    let color: Color

    private var daysUntil: String {
        guard let date else { return "—" }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        if days == 0 { return languageStore.strings.today }
        if days == 1 { return languageStore.strings.tomorrow }
        return languageStore.strings.in_days(days)
    }

    private var dateFormatted: String {
        guard let date else { return "" }
        let df = DateFormatter()
        switch languageStore.current {
        case .ca: df.locale = Locale(identifier: "ca_ES")
        case .es: df.locale = Locale(identifier: "es_ES")
        case .en: df.locale = Locale(identifier: "en_US")
        }
        df.dateFormat = "d MMM"
        return df.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)

            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(2)

            HStack {
                Text(daysUntil)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                Spacer()
                Text(dateFormatted)
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(color.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: color.opacity(0.06), radius: 10, y: 4)
        )
    }
}

// MARK: - HomeTimelineItem

struct HomeTimelineItem: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    let session: StudySessionEntity
    let isActive: Bool
    let onComplete: () -> Void

    @State private var pulse = false

    private var accentColor: Color {
        Color(hex: session.subject?.colorHex ?? "#FF6B35")
    }

    private var startLabel: String {
        guard let t = session.startTime else { return "--:--" }
        let df = DateFormatter(); df.dateFormat = "HH:mm"
        return df.string(from: t)
    }

    var body: some View {
        HStack(spacing: 14) {
            Text(startLabel)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.palette.textSecondary)
                .frame(width: 50, alignment: .leading)

            ZStack {
                Circle()
                    .stroke(session.isCompleted ? Color.green : accentColor, lineWidth: 2.5)
                    .frame(width: 12, height: 12)
                if session.isCompleted {
                    Circle().fill(Color.green).frame(width: 6, height: 6)
                } else if isActive {
                    Circle()
                        .fill(accentColor)
                        .frame(width: 6, height: 6)
                        .opacity(pulse ? 1 : 0.3)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(session.subject?.name ?? languageStore.strings.add_subject)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(
                        session.sessionStatus == .skipped
                            ? theme.palette.textSecondary
                            : theme.palette.textPrimary
                    )
                    .strikethrough(session.sessionStatus == .skipped)

                if let task = session.task {
                    Text(task.name ?? "")
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            HStack(spacing: 8) {
                if isActive {
                    Text(languageStore.strings.in_progress)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(accentColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(accentColor.opacity(0.12), in: Capsule())
                } else {
                    if session.sourceEnum == .algorithm {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11))
                            .foregroundStyle(theme.palette.primaryOrange.opacity(0.8))
                    }
                    if session.sessionStatus == .scheduled {
                        Button {
                            withAnimation(.spring(response: 0.3)) { onComplete() }
                        } label: {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 22))
                                .foregroundStyle(accentColor.opacity(0.7))
                        }
                    } else if session.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.green)
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isActive
                      ? accentColor.opacity(0.06)
                      : theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isActive ? accentColor.opacity(0.35)
                            : session.isCompleted ? Color.green.opacity(0.25)
                            : theme.palette.fieldBorder,
                            lineWidth: isActive ? 1.5 : 1
                        )
                )
        )
        .opacity(session.sessionStatus == .skipped ? 0.45 : 1)
        .onAppear { if isActive { pulse = true } }
        .onChange(of: isActive) { _, active in pulse = active }
    }
}

// MARK: - Generate Schedule CTA

struct GenerateScheduleCTA: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(theme.palette.primaryOrange.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "sparkles")
                        .font(.system(size: 22))
                        .foregroundStyle(theme.palette.primaryOrange)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(languageStore.strings.generate_schedule_ai)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    Text(languageStore.strings.generate_schedule_ai_subtitle)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.palette.primaryOrange.opacity(0.35), lineWidth: 1.5)
                    )
                    .shadow(color: theme.palette.primaryOrange.opacity(0.08), radius: 12, y: 6)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - NextSessionCard

struct NextSessionCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    let session: StudySessionEntity
    let onStartPomodoro: () -> Void

    private var accentColor: Color {
        Color(hex: session.subject?.colorHex ?? "#FF6B35")
    }

    private var timeLabel: String {
        guard let start = session.startTime else { return "" }
        let df = DateFormatter()
        switch languageStore.current {
        case .ca: df.locale = Locale(identifier: "ca_ES")
        case .es: df.locale = Locale(identifier: "es_ES")
        case .en: df.locale = Locale(identifier: "en_US")
        }
        df.dateFormat = Calendar.current.isDateInToday(start)
            ? (languageStore.current == .en ? "'Today,' HH:mm" : (languageStore.current == .es ? "'Hoy,' HH:mm" : "'Avui,' HH:mm"))
            : "EEE d MMM, HH:mm"
        return df.string(from: start)
    }

    private var durationLabel: String { "\(session.durationMinutes) min" }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "timer.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(accentColor)
                Text(languageStore.strings.next_session)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.palette.textSecondary)
                Spacer()
                Text(durationLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.palette.textSecondary)
            }

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(session.subject?.name ?? languageStore.strings.study_session)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    Text(timeLabel)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                Spacer()
                Button(action: onStartPomodoro) {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text(languageStore.strings.start_session)
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(accentColor, in: Capsule())
                    .shadow(color: accentColor.opacity(0.3), radius: 6, y: 3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(accentColor.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: accentColor.opacity(0.06), radius: 10, y: 4)
        )
    }
}

// MARK: - Active Pomodoro Bar

struct ActivePomodoroBar: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var vm: PomodoroViewModel
    let onTap: () -> Void

    @State private var pulse = false

    private var accent: Color { vm.subjectColor }

    private var phaseIcon: String {
        switch vm.phase {
        case .working:    return "brain.head.profile"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak:  return "figure.walk"
        default:          return "timer"
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(accent)
                    .frame(width: 3)
                    .padding(.vertical, 4)

                Image(systemName: phaseIcon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.subjectName.isEmpty ? languageStore.strings.study_session : vm.subjectName)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                        .lineLimit(1)
                    Text(languageStore.strings.pomodoroPhaseLabel(for: vm.phase))
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }

                Spacer()

                Circle()
                    .fill(accent)
                    .frame(width: 7, height: 7)
                    .opacity(pulse ? 1 : 0.25)
                    .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)

                Text(vm.timeFormatted)
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(accent)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(theme.palette.textSecondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(accent.opacity(0.3), lineWidth: 1.5)
                    )
                    .shadow(color: accent.opacity(0.1), radius: 10, y: 4)
            )
        }
        .buttonStyle(.plain)
        .onAppear { pulse = true }
    }
}

// MARK: - Home Tasks Link Section

struct HomeTasksLinkSection: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var vm = TaskViewModel()

    private var activeTasks: [TaskEntity] { vm.tasks.filter { $0.isActive } }
    private var overdueCount: Int { activeTasks.filter { $0.isOverdue }.count }

    var body: some View {
        NavigationLink(destination: TasksView()
            .environmentObject(theme)
            .environmentObject(languageStore)
        ) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(theme.palette.primaryOrange.opacity(0.12))
                        .frame(width: 46, height: 46)
                    Image(systemName: "checklist")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(languageStore.strings.tab_tasks)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    if overdueCount > 0 {
                        Text(languageStore.strings.tasks_overdue_count(overdueCount))
                            .font(.caption)
                            .foregroundStyle(.red)
                    } else {
                        Text(languageStore.strings.tasks_active_count(activeTasks.count))
                            .font(.caption)
                            .foregroundStyle(theme.palette.textSecondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .onAppear { vm.loadTasks() }
    }
}

// MARK: - Home Stats Section

struct HomeStatsSection: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var vm: StatsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageStore.strings.tab_stats)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                Spacer()
                NavigationLink(destination: StatsView().environmentObject(theme)) {
                    Text(languageStore.strings.stats_total_hours)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatSummaryCard(
                    value: vm.totalHoursStudied.asHoursString(),
                    label: languageStore.strings.stats_total_hours,
                    icon: "clock.fill",
                    color: theme.palette.primaryOrange
                )
                .environmentObject(theme)
                StatSummaryCard(
                    value: "\(vm.currentStreak)",
                    label: languageStore.strings.days_in_a_row,
                    icon: "flame.fill",
                    color: .red
                )
                .environmentObject(theme)
                StatSummaryCard(
                    value: "\(vm.completedTasksCount)",
                    label: languageStore.strings.stats_tasks_done,
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                .environmentObject(theme)
                StatSummaryCard(
                    value: vm.averageGrade > 0 ? String(format: "%.1f", vm.averageGrade) : "—",
                    label: languageStore.strings.stats_avg_grade,
                    icon: "star.fill",
                    color: .yellow
                )
                .environmentObject(theme)
            }
        }
    }
}

// MARK: - Today All Done View

struct TodayAllDoneView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.12))
                    .frame(width: 52, height: 52)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.green)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(languageStore.strings.today_sessions_all_done)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(languageStore.strings.today_sessions_all_done_subtitle)
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1.5)
                )
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(SessionViewModel())
            .environmentObject(StudySessionViewModel())
            .environmentObject(ScheduleGeneratorViewModel())
            .environmentObject(LanguageStore())
    }
}
