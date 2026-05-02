import SwiftUI

// MARK: - StudySchedulePreferencesView

struct StudySchedulePreferencesView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @Environment(\.dismiss) private var dismiss

    @State private var showResetConfirm = false

    @State private var maxDailyHours: Double          = 3.0
    @State private var startHour: Int                 = 9
    @State private var endHour: Int                   = 22
    @State private var sessionMinutes: Int            = 60
    @State private var minMinutes: Int                = 30
    @State private var weeklyHoursPerSubject: Double  = 3.0
    @State private var pomodoroWork: Int              = 25
    @State private var pomodoroShortBreak: Int        = 5
    @State private var pomodoroLongBreak: Int         = 15
    @State private var pomodoroSessionsBefore: Int    = 4
    @State private var hasChanges                     = false
    @State private var isLoading                      = true

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "clock.fill",
                                       title: languageStore.strings.max_daily_hours_pref,
                                       color: theme.palette.primaryOrange)
                            HStack {
                                Text("\(Int(maxDailyHours)) h")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(theme.palette.textPrimary)
                                    .frame(width: 48, alignment: .leading)
                                Slider(value: $maxDailyHours, in: 1...10, step: 0.5)
                                    .tint(theme.palette.primaryOrange)
                                    .onChange(of: maxDailyHours) { _, _ in hasChanges = true }
                            }
                            Text(languageStore.strings.algo_max_hours_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "sun.horizon.fill",
                                       title: languageStore.strings.study_window_pref,
                                       color: .orange)
                            HStack(spacing: 24) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(languageStore.strings.start)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.palette.textSecondary)
                                    hourStepper(value: $startHour, range: 0...23)
                                }
                                Divider().frame(height: 40)
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(languageStore.strings.end)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.palette.textSecondary)
                                    hourStepper(value: $endHour, range: 0...24)
                                }
                                Spacer()
                            }
                            Text(languageStore.strings.study_window_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "timer",
                                       title: languageStore.strings.target_session_duration_pref,
                                       color: theme.palette.accent)
                            minutesStepper(label: languageStore.strings.duration,
                                           value: $sessionMinutes,
                                           range: 15...180, step: 15)
                            Text(languageStore.strings.target_session_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "arrow.down.to.line",
                                       title: languageStore.strings.min_session_pref,
                                       color: .green)
                            minutesStepper(label: languageStore.strings.min_label,
                                           value: $minMinutes,
                                           range: 10...sessionMinutes, step: 5)
                            Text(languageStore.strings.min_session_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "books.vertical.fill",
                                       title: languageStore.strings.weekly_hours_subject_pref,
                                       color: .indigo)
                            HStack {
                                Text(String(format: "%.1f h", weeklyHoursPerSubject))
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(theme.palette.textPrimary)
                                    .frame(width: 56, alignment: .leading)
                                Slider(value: $weeklyHoursPerSubject, in: 0.5...10, step: 0.5)
                                    .tint(.indigo)
                                    .onChange(of: weeklyHoursPerSubject) { _, _ in hasChanges = true }
                            }
                            Text(languageStore.strings.weekly_hours_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "timer.circle.fill",
                                       title: "Pomodoro",
                                       color: .red)
                            minutesStepper(label: languageStore.strings.work_label,
                                           value: $pomodoroWork,
                                           range: 5...90, step: 5)
                            Divider().opacity(0.5)
                            minutesStepper(label: languageStore.strings.pomodoro_phase_short_break,
                                           value: $pomodoroShortBreak,
                                           range: 1...30, step: 1)
                            Divider().opacity(0.5)
                            minutesStepper(label: languageStore.strings.pomodoro_phase_long_break,
                                           value: $pomodoroLongBreak,
                                           range: 5...60, step: 5)
                            Divider().opacity(0.5)
                            HStack {
                                Text(languageStore.strings.sessions_until_long_break)
                                    .font(.subheadline)
                                    .foregroundStyle(theme.palette.textSecondary)
                                Spacer()
                                HStack(spacing: 16) {
                                    Button {
                                        if pomodoroSessionsBefore > 1 { pomodoroSessionsBefore -= 1; hasChanges = true }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title3).foregroundStyle(theme.palette.textSecondary)
                                    }.buttonStyle(.plain)
                                    Text("\(pomodoroSessionsBefore)")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(theme.palette.textPrimary)
                                        .frame(width: 28)
                                    Button {
                                        if pomodoroSessionsBefore < 8 { pomodoroSessionsBefore += 1; hasChanges = true }
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title3).foregroundStyle(theme.palette.primaryOrange)
                                    }.buttonStyle(.plain)
                                }
                            }
                            Text(languageStore.strings.pomodoro_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                    }

                    prefCard {
                        VStack(alignment: .leading, spacing: 14) {
                            prefHeader(icon: "brain.head.profile",
                                       title: languageStore.strings.ai_profile_pref,
                                       color: Color(red: 0.42, green: 0.27, blue: 0.88))
                            Text(languageStore.strings.ai_profile_hint)
                                .font(.caption)
                                .foregroundStyle(theme.palette.textSecondary)
                            Button {
                                showResetConfirm = true
                            } label: {
                                Label(languageStore.strings.reset_ai_profile, systemImage: "arrow.counterclockwise")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.red)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(Color.red.opacity(0.08))
                                    .cornerRadius(10)
                            }
                            .buttonStyle(.plain)
                            .confirmationDialog(
                                languageStore.strings.reset_ai_confirm_title,
                                isPresented: $showResetConfirm,
                                titleVisibility: .visible
                            ) {
                                Button(languageStore.strings.reset_button, role: .destructive) {
                                    UserLearningProfile.reset()
                                    BanditState.reset()
                                }
                                Button(languageStore.strings.cancel, role: .cancel) {}
                            } message: {
                                Text(languageStore.strings.reset_ai_message)
                            }
                        }
                    }

                    Spacer(minLength: 24)
                }
                .padding(20)
            }

            VStack {
                Spacer()
                Button(action: save) {
                    HStack(spacing: 8) {
                        if hasChanges {
                            Image(systemName: "checkmark.circle.fill")
                        }
                        Text(hasChanges ? languageStore.strings.save_changes : languageStore.strings.no_changes)
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(hasChanges ? theme.palette.primaryOrange : theme.palette.fieldBorder)
                    .foregroundStyle(hasChanges ? .white : theme.palette.textSecondary)
                    .cornerRadius(12)
                }
                .disabled(!hasChanges)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .background(theme.palette.background.opacity(0.95))
            }
        }
        .navigationTitle(languageStore.strings.study_prefs_title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: load)
        .onReceive(session.userViewModel.$user) { _ in load() }
    }

    // MARK: - Sub-vistes

    @ViewBuilder
    private func prefCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
            )
    }

    @ViewBuilder
    private func prefHeader(icon: String, title: String, color: Color) -> some View {
        Label {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(theme.palette.textPrimary)
        } icon: {
            Image(systemName: icon).foregroundStyle(color)
        }
    }

    @ViewBuilder
    private func hourStepper(value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 12) {
            Button { if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1; hasChanges = true } }
            label: { Image(systemName: "minus.circle.fill").font(.title3).foregroundStyle(theme.palette.textSecondary) }
            .buttonStyle(.plain)

            Text(String(format: "%02d:00", value.wrappedValue))
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundStyle(theme.palette.textPrimary)
                .frame(width: 72)

            Button { if value.wrappedValue < range.upperBound { value.wrappedValue += 1; hasChanges = true } }
            label: { Image(systemName: "plus.circle.fill").font(.title3).foregroundStyle(theme.palette.primaryOrange) }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func minutesStepper(label: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
            Spacer()
            HStack(spacing: 16) {
                Button {
                    let next = value.wrappedValue - step
                    if next >= range.lowerBound { value.wrappedValue = next; hasChanges = true }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .buttonStyle(.plain)

                Text("\(value.wrappedValue) min")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .frame(width: 64)

                Button {
                    let next = value.wrappedValue + step
                    if next <= range.upperBound { value.wrappedValue = next; hasChanges = true }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(theme.palette.primaryOrange)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Càrrega i guardament

    private func load() {
        let prefs = session.userViewModel.user?.studyPreferences ?? .defaults
        maxDailyHours          = prefs.maxDailyStudyHours
        startHour              = prefs.studyStartHour
        endHour                = prefs.studyEndHour
        sessionMinutes         = prefs.sessionDurationMinutes
        minMinutes             = prefs.minSessionMinutes
        weeklyHoursPerSubject  = prefs.weeklyStudyHoursPerSubject
        pomodoroWork           = prefs.pomodoroWorkMinutes
        pomodoroShortBreak     = prefs.pomodoroShortBreakMinutes
        pomodoroLongBreak      = prefs.pomodoroLongBreakMinutes
        pomodoroSessionsBefore = prefs.pomodoroSessionsBeforeLongBreak
        isLoading              = false
        hasChanges             = false
    }

    private func save() {
        let prefs = StudyPreferences(
            maxDailyStudyHours:              maxDailyHours,
            studyStartHour:                  startHour,
            studyEndHour:                    endHour,
            sessionDurationMinutes:          sessionMinutes,
            minSessionMinutes:               minMinutes,
            weeklyStudyHoursPerSubject:      weeklyHoursPerSubject,
            pomodoroWorkMinutes:             pomodoroWork,
            pomodoroShortBreakMinutes:       pomodoroShortBreak,
            pomodoroLongBreakMinutes:        pomodoroLongBreak,
            pomodoroSessionsBeforeLongBreak: pomodoroSessionsBefore
        )
        session.userViewModel.updateStudyPreferences(prefs)
        hasChanges = false
        dismiss()
    }
}

#Preview {
    NavigationStack {
        StudySchedulePreferencesView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(SessionViewModel())
    }
}
