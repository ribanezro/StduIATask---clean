import SwiftUI

// MARK: - CalendarView

struct CalendarView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var mode: CalendarMode = .month
    @State private var selectedDate: Date = Date()
    @State private var visibleMonthAnchor: Date = Date()

    @StateObject private var taskVM    = TaskViewModel()
    @StateObject private var examVM    = ExamViewModel()
    @StateObject private var sessionVM = StudySessionViewModel()

    @State private var dayEvents: [UnifiedEvent] = []
    @State private var showAddMenu = false
    @State private var sessionToShow: StudySessionEntity? = nil

    @State private var selectedTask: TaskEntity? = nil
    @State private var selectedExam: ExamEntity? = nil
    @State private var navigateToTaskDetail = false
    @State private var navigateToExamDetail = false

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            // NavigationLinks fora del ScrollView per evitar espai fantasma al pill picker
            Group {
                NavigationLink(
                    destination: selectedTask.map { task in
                        TaskDetailView(task: task).environmentObject(theme)
                    },
                    isActive: $navigateToTaskDetail,
                    label: { EmptyView() }
                )
                NavigationLink(
                    destination: selectedExam.map { exam in
                        ExamDetailView(exam: exam).environmentObject(theme)
                    },
                    isActive: $navigateToExamDetail,
                    label: { EmptyView() }
                )
            }
            .frame(width: 0, height: 0)
            .hidden()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ThemedPillPicker(
                        options: CalendarMode.allCases,
                        selection: $mode,
                        label: { calendarModeTitle($0) }
                    )
                    .padding(.horizontal, DesignConstants.paddingHorizontal)
                    .padding(.top, 4)

                    VStack(spacing: 10) {
                        switch mode {
                        case .month:
                            MonthCalendarCard(
                                monthAnchor: $visibleMonthAnchor,
                                selectedDate: $selectedDate
                            )
                            .environmentObject(theme)
                        case .week:
                            WeekStripCard(selectedDate: $selectedDate)
                                .environmentObject(theme)
                        case .day:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, DesignConstants.paddingHorizontal)

                    Text(formattedFullDate(selectedDate))
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(theme.palette.textPrimary)
                        .padding(.horizontal, DesignConstants.paddingHorizontal)
                        .padding(.top, 4)

                    VStack(spacing: 12) {
                        if dayEvents.isEmpty {
                            EmptyAgendaCard()
                                .environmentObject(theme)
                        } else {
                            ForEach(dayEvents) { event in
                                EventCard(event: event, onTap: { handleEventTap(event) })
                                    .environmentObject(theme)
                            }
                        }
                    }
                    .padding(.horizontal, DesignConstants.paddingHorizontal)
                    .padding(.bottom, 24)
                }
            }

            // Sobre tot el contingut del calendari
            AddMenuOverlay(isPresented: $showAddMenu)
                .environmentObject(theme)
                .zIndex(1000)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(languageStore.strings.tab_calendar)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
            }
            ToolbarItem(placement: .topBarTrailing) {
                AddMenuButton { withAnimation { showAddMenu = true } }
            }
        }
        .toolbarBackground(theme.palette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            visibleMonthAnchor = selectedDate
            taskVM.loadTasks()
            examVM.loadExams()
            sessionVM.loadSessions()
            fetchDayEvents(for: selectedDate)
        }
        .sheet(item: $sessionToShow) { s in
            SessionDetailSheet(session: s, sessionVM: sessionVM)
                .environmentObject(theme)
        }
        .onReceive(NotificationCenter.default.publisher(for: .studySessionsDidChange)) { _ in
            sessionVM.loadSessions()
            fetchDayEvents(for: selectedDate)
        }
        .onChange(of: selectedDate) { _, newValue in
            if mode == .month {
                visibleMonthAnchor = newValue
            }
            fetchDayEvents(for: newValue)
        }
        .onReceive(NotificationCenter.default.publisher(for: .subjectsDidChange)) { _ in
            // Les tasques poden haver canviat per actualitzacions de l'assignatura
            taskVM.loadTasks()
            fetchDayEvents(for: selectedDate)
        }
        .onReceive(NotificationCenter.default.publisher(for: .examsDidChange)) { _ in
            examVM.loadExams()
            fetchDayEvents(for: selectedDate)
        }
        .onReceive(NotificationCenter.default.publisher(for: .tasksDidChange)) { _ in
            taskVM.loadTasks()
            fetchDayEvents(for: selectedDate)
        }
        .onReceive(NotificationCenter.default.publisher(for: .studiaDataDidChange)) { _ in
            sessionVM.loadSessions()
            examVM.loadExams()
            taskVM.loadTasks()
            fetchDayEvents(for: selectedDate)
        }
    }

    // MARK: - Selecció d'events

    private func handleEventTap(_ event: UnifiedEvent) {
        switch event.type {
        case .task:
            if let task = taskVM.tasks.first(where: { $0.id == event.id }) {
                selectedTask = task
                navigateToTaskDetail = true
            }
        case .exam:
            if let exam = examVM.exams.first(where: { $0.id == event.id }) {
                selectedExam = exam
                navigateToExamDetail = true
            }
        case .studySession:
            if let s = sessionVM.allSessions.first(where: { $0.id == event.id }) {
                sessionToShow = s
            }
        case .holiday:
            break
        }
    }

    // MARK: - Càrrega d'events

    private func fetchDayEvents(for date: Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        let taskEvents: [UnifiedEvent] = taskVM.tasks.compactMap { task in
            guard let due = task.dueDate, due >= startOfDay && due < endOfDay else { return nil }
            let startTime = task.dueStartHour ?? due
            return UnifiedEvent(
                id: task.id ?? UUID(),
                title: task.name ?? "Tasca",
                time: startTime,
                endTime: task.dueEndHour,
                type: .task,
                color: theme.palette.primaryOrange
            )
        }

        let examEvents: [UnifiedEvent] = examVM.exams.compactMap { exam in
            guard let dateOnly = exam.examDate, dateOnly >= startOfDay && dateOnly < endOfDay else { return nil }
            return UnifiedEvent(
                id: exam.id ?? UUID(),
                title: exam.name ?? "Examen",
                time: exam.startHour ?? dateOnly,
                endTime: exam.endHour,
                type: .exam,
                color: .red
            )
        }

        let sessionEvents: [UnifiedEvent] = sessionVM.sessionsForDay(date).compactMap { s in
            guard let start = s.startTime else { return nil }
            let color = Color(hex: s.subject?.colorHex ?? "#FF6B35") ?? .orange
            return UnifiedEvent(
                id: s.id ?? UUID(),
                title: s.subject?.name ?? "Sessió d'estudi",
                time: start,
                endTime: s.endTime,
                type: .studySession,
                color: color
            )
        }

        dayEvents = (taskEvents + examEvents + sessionEvents).sorted { $0.time < $1.time }
    }

    // MARK: - Format de data

    private func formattedFullDate(_ date: Date) -> String {
        let df = DateFormatter()
        let localeID: String
        switch languageStore.current {
        case .ca: localeID = "ca_ES"
        case .es: localeID = "es_ES"
        case .en: localeID = "en_US"
        }
        df.locale = Locale(identifier: localeID)
        df.calendar = Calendar.current
        switch languageStore.current {
        case .ca, .es: df.dateFormat = "d 'de' LLLL 'de' yyyy"
        case .en:      df.dateFormat = "MMMM d, yyyy"
        }
        return df.string(from: date).capitalized
    }

    private func calendarModeTitle(_ mode: CalendarMode) -> String {
        switch (languageStore.current, mode) {
        case (.ca, .day): return "Dia"
        case (.ca, .week): return "Setmana"
        case (.ca, .month): return "Mes"
        case (.es, .day): return "Día"
        case (.es, .week): return "Semana"
        case (.es, .month): return "Mes"
        case (.en, .day): return "Day"
        case (.en, .week): return "Week"
        case (.en, .month): return "Month"
        }
    }
}

// MARK: - CalendarMode

private enum CalendarMode: CaseIterable {
    case day, week, month
}

// MARK: - MonthCalendarCard

private struct MonthCalendarCard: View {
    @Binding var monthAnchor: Date
    @Binding var selectedDate: Date

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    monthAnchor = calendar.date(byAdding: .month, value: -1, to: monthAnchor) ?? monthAnchor
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(theme.palette.textPrimary.opacity(0.9))
                }
                .buttonStyle(.plain)

                Spacer()

                Text(monthTitle(for: monthAnchor))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)

                Spacer()

                Button {
                    monthAnchor = calendar.date(byAdding: .month, value: 1, to: monthAnchor) ?? monthAnchor
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(theme.palette.textPrimary.opacity(0.9))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)

            let symbols = weekdaySymbols()
            HStack {
                ForEach(symbols, id: \.self) { s in
                    Text(s)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(theme.palette.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 12)

            let days = monthGridDays(for: monthAnchor)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 12) {
                ForEach(days, id: \.self) { day in
                    DayCell(date: day, monthAnchor: monthAnchor, selectedDate: $selectedDate)
                        .environmentObject(theme)
                        .frame(height: 34)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.palette.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(theme.palette.fieldBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)
    }

    private func monthTitle(for date: Date) -> String {
        let df = DateFormatter()
        df.locale = locale
        df.calendar = calendar
        df.dateFormat = "LLLL yyyy"
        return df.string(from: date).capitalized
    }

    private func weekdaySymbols() -> [String] {
        var symbols = calendar.veryShortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        if first > 0 {
            symbols = Array(symbols[first...] + symbols[..<first])
        }
        return symbols
    }

    private func monthGridDays(for anchor: Date) -> [Date] {
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: anchor))!
        var firstWeekday = calendar.component(.weekday, from: firstOfMonth) - calendar.firstWeekday
        if firstWeekday < 0 { firstWeekday += 7 }
        let startDate = calendar.date(byAdding: .day, value: -firstWeekday, to: firstOfMonth)!
        return (0..<42).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: startDate)
        }
    }
}

// MARK: - DayCell

private struct DayCell: View {
    let date: Date
    let monthAnchor: Date
    @Binding var selectedDate: Date

    @EnvironmentObject private var theme: StudIATaskTheme
    @Environment(\.calendar) private var calendar

    var body: some View {
        let isInMonth = calendar.isDate(date, equalTo: monthAnchor, toGranularity: .month)
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)

        Button {
            selectedDate = date
        } label: {
            ZStack {
                if isSelected {
                    Circle().fill(theme.palette.primaryOrange)
                }
                Text("\(calendar.component(.day, from: date))")
                    .font(.subheadline.weight(isSelected ? .bold : .medium))
                    .foregroundStyle(
                        isSelected ? Color.white :
                        (isInMonth ? theme.palette.textPrimary : theme.palette.textSecondary.opacity(0.4))
                    )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - WeekStripCard

private struct WeekStripCard: View {
    @Binding var selectedDate: Date

    @EnvironmentObject private var theme: StudIATaskTheme
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: 12) {
            Text(weekTitle(for: selectedDate))
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)

            HStack(spacing: 8) {
                ForEach(daysInWeek(containing: selectedDate), id: \.self) { day in
                    WeekDayPill(date: day, selectedDate: $selectedDate)
                        .environmentObject(theme)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
        .padding(.top, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.palette.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(theme.palette.fieldBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)
    }

    private func daysInWeek(containing date: Date) -> [Date] {
        let week = calendar.dateInterval(of: .weekOfYear, for: date)!
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: week.start)
        }
    }

    private func weekTitle(for date: Date) -> String {
        let week = calendar.dateInterval(of: .weekOfYear, for: date)!
        let df = DateFormatter()
        df.locale = locale
        df.calendar = calendar
        df.dateFormat = "d"
        let start = df.string(from: week.start)
        let end = df.string(from: calendar.date(byAdding: .day, value: 6, to: week.start)!)
        df.dateFormat = "LLLL yyyy"
        let monthYear = df.string(from: date).capitalized
        return "\(start)–\(end) de \(monthYear)"
    }
}

// MARK: - WeekDayPill

private struct WeekDayPill: View {
    let date: Date
    @Binding var selectedDate: Date

    @EnvironmentObject private var theme: StudIATaskTheme
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    var body: some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        VStack(spacing: 6) {
            Text(weekdaySymbol(for: date))
                .font(.caption2.weight(.semibold))
                .foregroundStyle(theme.palette.textSecondary)
            Button {
                selectedDate = date
            } label: {
                Text("\(calendar.component(.day, from: date))")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isSelected ? Color.white : theme.palette.textPrimary)
                    .frame(width: 34, height: 34)
                    .background(
                        Circle().fill(isSelected ? theme.palette.primaryOrange : Color.clear)
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    private func weekdaySymbol(for date: Date) -> String {
        let df = DateFormatter()
        df.locale = locale
        df.calendar = calendar
        df.dateFormat = "EE"
        return String(df.string(from: date).prefix(2)).capitalized
    }
}

// MARK: - UnifiedEvent

enum EventType {
    case task
    case exam
    case studySession
    case holiday
}

struct UnifiedEvent: Identifiable {
    let id: UUID
    let title: String
    let time: Date
    let endTime: Date?
    let type: EventType
    let color: Color

    var timeRange: String {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        if let end = endTime {
            return "\(df.string(from: time)) - \(df.string(from: end))"
        } else {
            return df.string(from: time)
        }
    }

    var symbol: String {
        switch type {
        case .task:         return "checkmark.circle"
        case .exam:         return "graduationcap"
        case .studySession: return "book.fill"
        case .holiday:      return "sparkles"
        }
    }
}

// MARK: - EventCard

private struct EventCard: View {
    let event: UnifiedEvent
    let onTap: () -> Void

    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)

                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(event.color.opacity(0.18))
                            .frame(width: 44, height: 44)
                        Image(systemName: event.symbol)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(event.color)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(theme.palette.textPrimary)
                            .lineLimit(2)

                        Text(event.timeRange)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(theme.palette.textSecondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - EmptyAgendaCard

private struct EmptyAgendaCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.palette.primaryOrange.opacity(0.18))
                        .frame(width: 44, height: 44)
                    Image(systemName: "calendar")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }

                Text(emptyEventsText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary.opacity(0.85))

                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
    }

    private var emptyEventsText: String {
        switch languageStore.current {
        case .ca: return "Cap esdeveniment per avui"
        case .es: return "No hay eventos para hoy"
        case .en: return "No events for today"
        }
    }
}

#Preview {
    NavigationStack { CalendarView() }
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
