import SwiftUI
import CoreData

// MARK: - WeekScheduleView

struct WeekScheduleView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var sessionVM = StudySessionViewModel()
    @EnvironmentObject private var scheduleGenerator: ScheduleGeneratorViewModel

    @State private var selectedDate    = Date()
    @State private var viewMode: ScheduleViewMode = .agenda
    @State private var showAddSession  = false
    @State private var sessionToEdit: StudySessionEntity?
    @State private var showGenerateMenu = false

    enum ScheduleViewMode { case agenda, timetable }

    private var weekDays: [Date] {
        let cal = Calendar.current
        guard let week = cal.dateInterval(of: .weekOfYear, for: selectedDate) else { return [] }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: week.start) }
    }

    private var isCurrentWeek: Bool {
        weekDays.contains { Calendar.current.isDateInToday($0) }
    }

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()
            VStack(spacing: 0) {
                headerBar
                weekDayStrip
                viewToggleBar
                Divider().overlay(theme.palette.fieldBorder)

                if viewMode == .agenda {
                    dayAgenda
                } else {
                    WeekTimetableView(
                        weekDays: weekDays,
                        sessionVM: sessionVM,
                        onTapSession: { sessionToEdit = $0 },
                        onReschedule: { session, newStart, newEnd in
                            sessionVM.reschedule(session, newStart: newStart, newEnd: newEnd)
                        }
                    )
                    .environmentObject(theme)
                }
            }
        }
        .onAppear { sessionVM.loadSessions() }
        .onReceive(NotificationCenter.default.publisher(for: .studySessionsDidChange)) { _ in
            sessionVM.loadSessions()
        }
        .onReceive(NotificationCenter.default.publisher(for: .studiaDataDidChange)) { _ in
            sessionVM.loadSessions()
        }
        .sheet(isPresented: $showAddSession) {
            AddStudySessionSheet(sessionVM: sessionVM, date: selectedDate)
                .environmentObject(theme)
        }
        .sheet(item: $sessionToEdit) { s in
            SessionDetailSheet(session: s, sessionVM: sessionVM)
                .environmentObject(theme)
        }
        .overlay {
            if sessionVM.isGenerating || scheduleGenerator.isGenerating {
                GeneratingOverlay().environmentObject(theme)
            }
        }
        .overlay {
            AlgorithmPickerMenu(isPresented: $showGenerateMenu) { algo in
                Task {
                    await scheduleGenerator.generateSchedule(algorithm: algo)
                    sessionVM.loadSessions()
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

    // MARK: - Header bar

    private var headerBar: some View {
        HStack(spacing: 0) {
            Button { shift(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .frame(width: 44, height: 44)
            }

            VStack(spacing: 2) {
                Text(weekRangeLabel)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                if !isCurrentWeek {
                    Button { withAnimation(.spring(response: 0.35)) { selectedDate = Date() } } label: {
                        Text(languageStore.strings.today)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(theme.palette.primaryOrange)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity)

            Button { shift(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .frame(width: 44, height: 44)
            }

            Button { showGenerateMenu = true } label: {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
                    .frame(width: 44, height: 44)
            }

            Button { showAddSession = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    // MARK: - View toggle bar (below day strip)

    private var viewToggleBar: some View {
        HStack {
            Spacer()
            HStack(spacing: 0) {
                modeButton(languageStore.strings.agenda_mode, mode: .agenda)
                modeButton(languageStore.strings.timetable_mode, mode: .timetable)
            }
            .background(Capsule().fill(theme.palette.fieldBorder.opacity(0.8)))
            .padding(.trailing, 16)
        }
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private func modeButton(_ label: String, mode: ScheduleViewMode) -> some View {
        Button { withAnimation(.easeInOut(duration: 0.2)) { viewMode = mode } } label: {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(viewMode == mode ? .white : theme.palette.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(viewMode == mode ? theme.palette.primaryOrange : Color.clear))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Week Day Strip

    private var weekDayStrip: some View {
        HStack(spacing: 4) {
            ForEach(weekDays, id: \.self) { day in
                let isSelected = Calendar.current.isDate(day, inSameDayAs: selectedDate)
                let isToday    = Calendar.current.isDateInToday(day)
                let count      = sessionVM.sessionsForDay(day).count

                VStack(spacing: 4) {
                    Text(dayLetter(day))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? theme.palette.primaryOrange : theme.palette.textSecondary)

                    ZStack {
                        Circle()
                            .fill(isSelected ? theme.palette.primaryOrange : Color.clear)
                            .frame(width: 32, height: 32)
                        if isToday && !isSelected {
                            Circle()
                                .strokeBorder(theme.palette.primaryOrange, lineWidth: 1.5)
                                .frame(width: 32, height: 32)
                        }
                        Text("\(Calendar.current.component(.day, from: day))")
                            .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                            .foregroundStyle(isSelected ? .white : (isToday ? theme.palette.primaryOrange : theme.palette.textPrimary))
                    }

                    Circle()
                        .fill(count > 0 ? theme.palette.primaryOrange : Color.clear)
                        .frame(width: 5, height: 5)
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedDate = day
                    if viewMode == .timetable { viewMode = .agenda }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Day Agenda

    private var dayAgenda: some View {
        let sessions = sessionVM.sessionsForDay(selectedDate)
        return ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 10) {
                if sessions.isEmpty {
                    EmptyScheduleDay().environmentObject(theme).padding(.top, 60)
                } else {
                    DaySummaryChip(sessions: sessions)
                        .environmentObject(theme)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                    ForEach(sessions, id: \.objectID) { session in
                        SessionCard(
                            session: session,
                            onTap: { sessionToEdit = session },
                            onComplete: { sessionVM.markCompleted(session) },
                            onSkip: { sessionVM.markSkipped(session) }
                        )
                        .environmentObject(theme)
                        .padding(.horizontal, 16)
                    }

                    if !sessionVM.warnings.isEmpty {
                        WarningBanner(warnings: sessionVM.warnings)
                            .environmentObject(theme)
                            .padding(.horizontal, 16)
                    }
                }
            }
            .padding(.bottom, 100)
        }
    }

    // MARK: - Helpers

    private func shift(by weeks: Int) {
        selectedDate = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: selectedDate) ?? selectedDate
    }

    private var weekRangeLabel: String {
        guard weekDays.count == 7 else { return "" }
        let df = DateFormatter()
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : "\(languageStore.current.rawValue)_ES")
        df.dateFormat = "d MMM"
        return "\(df.string(from: weekDays.first!)) – \(df.string(from: weekDays.last!))"
    }

    private func dayLetter(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : "\(languageStore.current.rawValue)_ES")
        df.dateFormat = "EEEEE"
        return df.string(from: date).uppercased()
    }
}

// MARK: - WeekTimetableView

struct WeekTimetableView: View {
    let weekDays: [Date]
    @ObservedObject var sessionVM: StudySessionViewModel
    let onTapSession: (StudySessionEntity) -> Void
    let onReschedule: (StudySessionEntity, Date, Date) -> Void

    @EnvironmentObject private var theme: StudIATaskTheme

    private let hourHeight: CGFloat = 62
    private let timeColWidth: CGFloat = 36
    private let startHour = 7
    private let endHour   = 23
    private var totalHours: Int { endHour - startHour }

    // Drag state
    @State private var draggingSession: StudySessionEntity?
    @State private var dragTranslation: CGSize = .zero
    @State private var draggingOriginalBlock: BlockFrame?

    var body: some View {
        GeometryReader { geo in
            let dayColWidth = (geo.size.width - timeColWidth) / CGFloat(weekDays.count)

            ScrollView([.vertical], showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    // ── Hour grid ────────────────────────────────────────
                    hourGrid(dayColWidth: dayColWidth)

                    // ── Column separators ────────────────────────────────
                    columnSeparators(dayColWidth: dayColWidth)

                    // ── Current time line ────────────────────────────────
                    currentTimeLine

                    // ── Session blocks (ghost when dragging) ─────────────
                    ForEach(weekDays.indices, id: \.self) { col in
                        let day = weekDays[col]
                        ForEach(sessionVM.sessionsForDay(day), id: \.objectID) { session in
                            if let block = blockFrame(session: session, col: col, dayColWidth: dayColWidth) {
                                let isDragging = draggingSession?.objectID == session.objectID
                                TimetableBlock(session: session, width: block.width, height: block.height)
                                    .environmentObject(theme)
                                    .position(x: block.x, y: block.y)
                                    .opacity(isDragging ? 0.2 : 1)
                                    .onTapGesture { if !isDragging { onTapSession(session) } }
                                    .gesture(dragGesture(for: session, block: block, dayColWidth: dayColWidth))
                            }
                        }
                    }

                    // ── Floating drag preview ────────────────────────────
                    if let session = draggingSession, let orig = draggingOriginalBlock {
                        let accent = Color(hex: session.subject?.colorHex ?? "#FF6B35")
                        TimetableBlock(session: session, width: orig.width, height: orig.height)
                            .environmentObject(theme)
                            .position(
                                x: orig.x + dragTranslation.width,
                                y: orig.y + dragTranslation.height
                            )
                            .shadow(color: accent.opacity(0.45), radius: 14, y: 6)
                            .scaleEffect(1.05)
                            .zIndex(100)
                    }
                }
                .frame(width: geo.size.width, height: CGFloat(totalHours + 1) * hourHeight)
                .padding(.bottom, 24)
                .contentShape(Rectangle())
            }
        }
    }

    // MARK: - Grid helpers

    @ViewBuilder
    private func hourGrid(dayColWidth: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(startHour...endHour, id: \.self) { hour in
                HStack(alignment: .top, spacing: 0) {
                    Text(String(format: "%02d", hour))
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(theme.palette.textSecondary.opacity(0.6))
                        .frame(width: timeColWidth, alignment: .trailing)
                        .padding(.trailing, 6)

                    Rectangle()
                        .fill(theme.palette.fieldBorder.opacity(0.35))
                        .frame(height: 0.5)
                        .frame(maxWidth: .infinity)
                }
                .frame(height: hourHeight)
            }
        }
    }

    @ViewBuilder
    private func columnSeparators(dayColWidth: CGFloat) -> some View {
        HStack(spacing: 0) {
            Spacer().frame(width: timeColWidth)
            ForEach(0..<weekDays.count, id: \.self) { i in
                // Today column highlight
                let isToday = Calendar.current.isDateInToday(weekDays[i])
                Rectangle()
                    .fill(isToday
                          ? theme.palette.primaryOrange.opacity(0.04)
                          : Color.clear)
                    .frame(width: dayColWidth)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(theme.palette.fieldBorder.opacity(0.2))
                            .frame(width: 0.5)
                    }
                    .frame(height: CGFloat(totalHours + 1) * hourHeight)
            }
        }
    }

    @ViewBuilder
    private var currentTimeLine: some View {
        let now = Date()
        let cal = Calendar.current
        let h = cal.component(.hour, from: now)
        let m = cal.component(.minute, from: now)
        if h >= startHour && h < endHour && weekDays.contains(where: { cal.isDateInToday($0) }) {
            let y = CGFloat(h - startHour) * hourHeight + CGFloat(m) / 60.0 * hourHeight
            HStack(spacing: 0) {
                Spacer().frame(width: timeColWidth - 4)
                Circle()
                    .fill(Color.red)
                    .frame(width: 7, height: 7)
                Rectangle()
                    .fill(Color.red.opacity(0.65))
                    .frame(height: 1.5)
            }
            .offset(y: y)
            .frame(maxWidth: .infinity, alignment: .leading)
            .allowsHitTesting(false)
        }
    }

    // MARK: - Drag gesture

    private func dragGesture(for session: StudySessionEntity,
                              block: BlockFrame,
                              dayColWidth: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { val in
                if draggingSession == nil {
                    draggingSession = session
                    draggingOriginalBlock = block
                }
                withAnimation(.interactiveSpring(response: 0.15)) {
                    dragTranslation = val.translation
                }
            }
            .onEnded { val in
                if let orig = draggingOriginalBlock {
                    commitDrop(session: session, block: orig,
                               translation: val.translation, dayColWidth: dayColWidth)
                }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                    draggingSession = nil
                    dragTranslation = .zero
                    draggingOriginalBlock = nil
                }
            }
    }

    private func commitDrop(session: StudySessionEntity,
                             block: BlockFrame,
                             translation: CGSize,
                             dayColWidth: CGFloat) {
        let newCenterX = block.x + translation.width
        let newTopY    = (block.y + translation.height) - block.height / 2

        // Column → day
        let rawCol = Int((newCenterX - timeColWidth) / dayColWidth)
        let col    = max(0, min(weekDays.count - 1, rawCol))
        let newDay = weekDays[col]

        // Y → minutes, snapped to 15 min
        let rawMinutes  = Double(newTopY) / Double(hourHeight) * 60.0
        let snapped     = max(0, (Int(rawMinutes) / 15) * 15)
        let absMinutes  = startHour * 60 + snapped
        let hour        = min(absMinutes / 60, endHour - 1)
        let minute      = absMinutes % 60

        let cal = Calendar.current
        guard let newStart = cal.date(bySettingHour: hour, minute: minute, second: 0, of: newDay)
        else { return }

        let duration  = max(session.durationMinutes, 30)
        let newEnd    = newStart.addingTimeInterval(TimeInterval(duration * 60))
        let maxEnd    = cal.date(bySettingHour: endHour, minute: 0, second: 0, of: newDay) ?? newEnd

        onReschedule(session, newStart, min(newEnd, maxEnd))
    }

    // MARK: - Block frame

    struct BlockFrame { let x: CGFloat; let y: CGFloat; let width: CGFloat; let height: CGFloat }

    private func blockFrame(session: StudySessionEntity,
                             col: Int,
                             dayColWidth: CGFloat) -> BlockFrame? {
        guard let start = session.startTime,
              let end   = session.endTime else { return nil }
        let cal = Calendar.current
        let sH  = cal.component(.hour, from: start)
        let sM  = cal.component(.minute, from: start)
        let eH  = cal.component(.hour, from: end)
        let eM  = cal.component(.minute, from: end)
        guard sH >= startHour && sH < endHour else { return nil }

        let top  = CGFloat(sH - startHour) * hourHeight + CGFloat(sM) / 60.0 * hourHeight
        let bot  = CGFloat(min(eH, endHour) - startHour) * hourHeight + CGFloat(eM) / 60.0 * hourHeight
        let h    = max(bot - top, 22)
        let pad: CGFloat = 2
        let x    = timeColWidth + CGFloat(col) * dayColWidth + dayColWidth / 2
        let y    = top + h / 2

        return BlockFrame(x: x, y: y, width: dayColWidth - pad * 2, height: h)
    }
}

// MARK: - TimetableBlock (glass style)

private struct TimetableBlock: View {
    let session: StudySessionEntity
    let width: CGFloat
    let height: CGFloat
    @EnvironmentObject private var theme: StudIATaskTheme

    private var accent: Color {
        Color(hex: session.subject?.colorHex ?? "#FF6B35")
    }
    private var fillOpacity: Double {
        session.isCompleted ? 0.07 : 0.18
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left colour strip
            RoundedRectangle(cornerRadius: 1.5)
                .fill(accent.opacity(session.isCompleted ? 0.4 : 1))
                .frame(width: 3)
                .padding(.vertical, 3)
                .padding(.leading, 3)

            // Text content
            VStack(alignment: .leading, spacing: 1) {
                Text(session.subject?.name ?? "")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(accent)
                    .lineLimit(1)
                if height > 32 {
                    Text(session.timeRangeFormatted)
                        .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(accent.opacity(0.65))
                        .lineLimit(1)
                }
                if height > 52, let task = session.task {
                    Text(task.name ?? "")
                        .font(.system(size: 7, weight: .medium))
                        .foregroundStyle(accent.opacity(0.55))
                        .lineLimit(1)
                }
            }
            .padding(.leading, 5)
            .padding(.vertical, 3)
            .padding(.trailing, 3)

            Spacer(minLength: 0)
        }
        .frame(width: width, height: height)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(accent.opacity(fillOpacity))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(accent.opacity(0.3), lineWidth: 0.75)
        )
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .opacity(session.sessionStatus == .skipped ? 0.35 : 1)
    }
}

// MARK: - DaySummaryChip

private struct DaySummaryChip: View {
    let sessions: [StudySessionEntity]
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        HStack(spacing: 16) {
            Label(languageStore.strings.planned_hours(sessions.reduce(0) { $0 + $1.durationHours }),
                  systemImage: "clock")
            .font(.caption.weight(.semibold))
            .foregroundStyle(theme.palette.textSecondary)

            let done = sessions.filter { $0.isCompleted }.count
            Label(languageStore.strings.sessions_done_chip(done, sessions.count),
                  systemImage: "checkmark.circle")
            .font(.caption.weight(.semibold))
            .foregroundStyle(done == sessions.count ? .green : theme.palette.textSecondary)

            Spacer()
        }
    }
}

// MARK: - SessionCard

struct SessionCard: View {
    let session: StudySessionEntity
    let onTap: () -> Void
    let onComplete: () -> Void
    let onSkip: () -> Void
    @EnvironmentObject private var theme: StudIATaskTheme

    private var accentColor: Color {
        Color(hex: session.subject?.colorHex ?? "#FF6B35")
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                // Left accent strip
                Rectangle()
                    .fill(accentColor)
                    .frame(width: 4)
                    .clipShape(RoundedCorners(corners: [.topLeft, .bottomLeft], radius: 16))

                HStack(spacing: 12) {
                    // Subject initial circle
                    ZStack {
                        Circle()
                            .fill(accentColor.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Text(session.subject?.name?.prefix(1).uppercased() ?? "?")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(accentColor)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .top) {
                            Text(session.subject?.name ?? "")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(theme.palette.textPrimary)
                            Spacer()
                            statusBadge
                        }

                        if let task = session.task {
                            Text(task.name ?? "")
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                                .lineLimit(1)
                        }

                        if let exam = session.exam {
                            Label(exam.name ?? "", systemImage: "graduationcap.fill")
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                                .lineLimit(1)
                        }

                        HStack(spacing: 8) {
                            Label(session.timeRangeFormatted, systemImage: "clock")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(theme.palette.textSecondary)

                            if session.sourceEnum == .algorithm {
                                Label("IA", systemImage: "sparkles")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(theme.palette.primaryOrange)
                            }
                        }
                    }

                    if session.sessionStatus == .scheduled {
                        VStack(spacing: 10) {
                            Button {
                                withAnimation(.spring(response: 0.3)) { onComplete() }
                            } label: {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(.green)
                            }

                            Button {
                                withAnimation(.spring(response: 0.3)) { onSkip() }
                            } label: {
                                Image(systemName: "forward.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.gray.opacity(0.5))
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
            }
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(session.isCompleted
                                ? Color.green.opacity(0.3)
                                : theme.palette.fieldBorder,
                                lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        )
        .opacity(session.sessionStatus == .skipped ? 0.45 : 1)
        .overlay(
            Group {
                if session.isCompleted {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.green.opacity(0.05))
                }
            }
        )
    }

    @ViewBuilder private var statusBadge: some View {
        let status = session.sessionStatus
        let color: Color = switch status {
        case .completed: .green
        case .skipped:   .gray
        case .scheduled: .blue
        }
        Text(status.displayName)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

// MARK: - Empty Day View

struct EmptyScheduleDay: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 56))
                .foregroundStyle(theme.palette.primaryOrange.opacity(0.4))

            VStack(spacing: 8) {
                Text(languageStore.strings.no_session_today)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(languageStore.strings.empty_schedule_hint)
                    .font(.subheadline)
                    .foregroundStyle(theme.palette.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}

// MARK: - Warning Banner

private struct WarningBanner: View {
    let warnings: [String]
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(languageStore.strings.planning_warnings, systemImage: "exclamationmark.triangle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.orange)
            ForEach(warnings, id: \.self) { w in
                Text("• \(w)")
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.orange.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.orange.opacity(0.3), lineWidth: 1))
        )
    }
}

// MARK: - Generating Overlay

private struct GeneratingOverlay: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(theme.palette.primaryOrange)
                Text(languageStore.strings.generating_schedule)
                    .font(.headline)
                    .foregroundStyle(theme.palette.textPrimary)
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 20).fill(theme.palette.cardBackground))
        }
    }
}

// MARK: - AddStudySessionSheet

struct AddStudySessionSheet: View {
    @ObservedObject var sessionVM: StudySessionViewModel
    let date: Date
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @StateObject private var subjectVM = SubjectViewModel()
    @StateObject private var taskVM    = TaskViewModel()

    @State private var selectedSubject: SubjectEntity?
    @State private var selectedTask: TaskEntity?
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var desc: String = ""

    init(sessionVM: StudySessionViewModel, date: Date) {
        self.sessionVM = sessionVM
        self.date = date
        let cal  = Calendar.current
        let base = cal.date(bySettingHour: 9, minute: 0, second: 0, of: date) ?? date
        _startTime = State(initialValue: base)
        _endTime   = State(initialValue: base.addingTimeInterval(3600))
    }

    private var filteredTasks: [TaskEntity] {
        guard let s = selectedSubject else { return [] }
        return taskVM.tasks.filter { $0.subject?.objectID == s.objectID && $0.isActive }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.palette.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        sectionLabel(languageStore.strings.session_subject_required)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(subjectVM.subjects, id: \.objectID) { s in
                                    subjectChip(s)
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        if !filteredTasks.isEmpty {
                            sectionLabel(languageStore.strings.session_task_optional).padding(.horizontal, 20)
                            VStack(spacing: 8) {
                                ForEach(filteredTasks, id: \.objectID) { t in taskRow(t) }
                            }
                            .padding(.horizontal, 20)
                        }

                        sectionLabel(languageStore.strings.tab_schedule).padding(.horizontal, 20)
                        HStack(spacing: 12) {
                            timePicker(languageStore.strings.start, time: $startTime)
                            timePicker(languageStore.strings.end,   time: $endTime)
                        }
                        .padding(.horizontal, 20)

                        sectionLabel(languageStore.strings.description_optional).padding(.horizontal, 20)
                        TextField(languageStore.strings.add_note_placeholder, text: $desc, axis: .vertical)
                            .lineLimit(3...5)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(RoundedRectangle(cornerRadius: 12)
                                        .stroke(theme.palette.fieldBorder, lineWidth: 1))
                            )
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 60)
                }
            }
            .navigationTitle(languageStore.strings.new_session)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageStore.strings.cancel) { dismiss() }
                        .foregroundStyle(theme.palette.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(languageStore.strings.done) {
                        guard let subject = selectedSubject, endTime > startTime else { return }
                        sessionVM.addSession(subject: subject, task: selectedTask,
                                             startTime: startTime, endTime: endTime,
                                             desc: desc.isEmpty ? nil : desc)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(selectedSubject == nil || endTime <= startTime
                                     ? theme.palette.textSecondary
                                     : theme.palette.primaryOrange)
                    .disabled(selectedSubject == nil || endTime <= startTime)
                }
            }
            .onAppear { subjectVM.loadSubjects(); taskVM.loadTasks() }
        }
    }

    @ViewBuilder private func sectionLabel(_ text: String) -> some View {
        Text(text).font(.footnote.weight(.semibold)).foregroundStyle(theme.palette.textSecondary)
            .padding(.horizontal, 20)
    }

    @ViewBuilder private func subjectChip(_ subject: SubjectEntity) -> some View {
        let isSelected = selectedSubject?.objectID == subject.objectID
        let color = Color(hex: subject.colorHex ?? "#FF6B35")
        Button { selectedSubject = subject; selectedTask = nil } label: {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(subject.name ?? "").font(.subheadline.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : theme.palette.textPrimary)
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Capsule().fill(isSelected ? color : theme.palette.cardBackground)
                .overlay(Capsule().stroke(isSelected ? color : theme.palette.fieldBorder, lineWidth: 1.5)))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private func taskRow(_ task: TaskEntity) -> some View {
        let isSelected = selectedTask?.objectID == task.objectID
        Button { selectedTask = isSelected ? nil : task } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? theme.palette.primaryOrange : theme.palette.textSecondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.name ?? "").font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.palette.textPrimary)
                    if let due = task.dueDate {
                        Text(due, style: .date).font(.caption).foregroundStyle(theme.palette.textSecondary)
                    }
                }
                Spacer()
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? theme.palette.primaryOrange.opacity(0.08) : theme.palette.cardBackground)
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? theme.palette.primaryOrange.opacity(0.4) : theme.palette.fieldBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private func timePicker(_ label: String, time: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption.weight(.semibold)).foregroundStyle(theme.palette.textSecondary)
            DatePicker("", selection: time, displayedComponents: .hourAndMinute)
                .labelsHidden().tint(theme.palette.primaryOrange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(theme.palette.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(theme.palette.fieldBorder, lineWidth: 1)))
    }
}

// MARK: - SessionDetailSheet

struct SessionDetailSheet: View {
    let session: StudySessionEntity
    @ObservedObject var sessionVM: StudySessionViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    private var accentColor: Color { Color(hex: session.subject?.colorHex ?? "#FF6B35") }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.palette.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        ZStack {
                            Circle().fill(accentColor.opacity(0.15)).frame(width: 80, height: 80)
                            Text(session.subject?.name?.prefix(1).uppercased() ?? "?")
                                .font(.system(size: 36, weight: .bold)).foregroundStyle(accentColor)
                        }
                        .padding(.top, 24)

                        VStack(spacing: 6) {
                            Text(session.subject?.name ?? "")
                                .font(.title2.weight(.bold)).foregroundStyle(theme.palette.textPrimary)
                            if let task = session.task {
                                Text(task.name ?? "").font(.subheadline).foregroundStyle(theme.palette.textSecondary)
                            }
                            if let exam = session.exam {
                                Label(exam.name ?? "", systemImage: "graduationcap")
                                    .font(.subheadline).foregroundStyle(theme.palette.textSecondary)
                            }
                        }

                        VStack(spacing: 10) {
                            infoRow("clock",    languageStore.strings.tab_schedule,     session.timeRangeFormatted)
                            infoRow("timer",    languageStore.strings.duration,          "\(session.durationMinutes) min")
                            infoRow("flag",     languageStore.strings.status,            session.sessionStatus.displayName)
                            infoRow("sparkles", languageStore.strings.source,            session.sourceEnum == .algorithm ? languageStore.strings.generated_by_ai : languageStore.strings.manual_label)
                            if let d = session.desc, !d.isEmpty {
                                infoRow("note.text", languageStore.strings.description_label, d)
                            }
                        }
                        .padding(.horizontal, 20)

                        Spacer(minLength: 20)

                        if session.sessionStatus == .scheduled {
                            VStack(spacing: 12) {
                                Button { sessionVM.markCompleted(session); dismiss() } label: {
                                    Label(languageStore.strings.mark_completed, systemImage: "checkmark.circle.fill")
                                        .font(.headline).foregroundStyle(.white)
                                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.green))
                                }
                                Button { sessionVM.markSkipped(session); dismiss() } label: {
                                    Label(languageStore.strings.skip_session, systemImage: "forward")
                                        .font(.subheadline).foregroundStyle(theme.palette.textSecondary)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 32)
                        }
                    }
                }
            }
            .navigationTitle(languageStore.strings.session_detail_title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageStore.strings.close) { dismiss() }.foregroundStyle(theme.palette.textSecondary)
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button(role: .destructive) { sessionVM.delete(session); dismiss() } label: {
                        Image(systemName: "trash").foregroundStyle(.red)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func infoRow(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).frame(width: 20).foregroundStyle(accentColor)
            Text(label).font(.subheadline.weight(.medium)).foregroundStyle(theme.palette.textSecondary)
            Spacer()
            Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(theme.palette.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 12).fill(theme.palette.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(theme.palette.fieldBorder, lineWidth: 1)))
    }
}

// MARK: - RoundedCorners helper

struct RoundedCorners: Shape {
    var corners: UIRectCorner
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        WeekScheduleView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(LanguageStore())
    }
}
