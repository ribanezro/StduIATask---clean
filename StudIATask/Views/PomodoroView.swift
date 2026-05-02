import SwiftUI

// MARK: - PomodoroView

struct PomodoroView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @ObservedObject var vm: PomodoroViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showAddTimeSheet = false
    @State private var addTimeHours: Double = 1.0

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 20)

                if !vm.subjectName.isEmpty {
                    subjectPill
                        .padding(.bottom, 28)
                }

                ringAndTime
                    .padding(.bottom, 24)

                pomodoroDotsRow
                    .padding(.bottom, 40)

                Spacer()

                if vm.phase == .complete {
                    completeState
                        .padding(.bottom, 48)
                } else {
                    controls
                        .padding(.bottom, 48)
                }
            }
        }
        .interactiveDismissDisabled(false)
        .alert(
            languageStore.strings.pomodoro_task_done_question,
            isPresented: Binding(
                get: { vm.taskCompletionPrompt != nil && !showAddTimeSheet },
                set: { if !$0 { vm.taskCompletionPrompt = nil } }
            )
        ) {
            Button(languageStore.strings.pomodoro_yes_done) { vm.markTaskCompleted() }
            Button(languageStore.strings.pomodoro_needs_more) { showAddTimeSheet = true }
            Button(languageStore.strings.cancel, role: .cancel) { vm.taskCompletionPrompt = nil }
        } message: {
            if let task = vm.taskCompletionPrompt {
                Text(task.name ?? languageStore.strings.add_task)
            }
        }
        .sheet(isPresented: $showAddTimeSheet) {
            addTimeSheet
        }
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.down.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.secondary)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)

            Spacer()

            if vm.phase != .complete && vm.phase != .idle {
                Button { vm.markComplete() } label: {
                    Text(languageStore.strings.pomodoro_complete_session_button)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(vm.phaseColor)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var subjectPill: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(vm.subjectColor)
                .frame(width: 10, height: 10)
            Text(vm.subjectName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.palette.textSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(vm.subjectColor.opacity(0.12))
                .overlay(Capsule().stroke(vm.subjectColor.opacity(0.25), lineWidth: 1))
        )
    }

    private var ringAndTime: some View {
        ZStack {
            Circle()
                .stroke(vm.phaseColor.opacity(0.12), lineWidth: 14)
                .frame(width: 248, height: 248)

            Circle()
                .trim(from: 0, to: vm.progress)
                .stroke(vm.phaseColor,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 248, height: 248)
                .animation(.linear(duration: 0.5), value: vm.progress)

            VStack(spacing: 6) {
                Text(vm.timeFormatted)
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
                    .foregroundStyle(theme.palette.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.default, value: vm.timeFormatted)

                Text(languageStore.strings.pomodoroPhaseLabel(for: vm.phase))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.palette.textSecondary)
            }
        }
    }

    @ViewBuilder
    private var pomodoroDotsRow: some View {
        if vm.totalPomodoros > 0 && vm.phase != .idle && vm.phase != .complete {
            HStack(spacing: 10) {
                ForEach(0..<vm.totalPomodoros, id: \.self) { i in
                    Circle()
                        .fill(i < vm.pomodorosCompleted
                              ? vm.phaseColor
                              : vm.phaseColor.opacity(0.18))
                        .frame(width: 11, height: 11)
                        .animation(.spring(response: 0.3), value: vm.pomodorosCompleted)
                }
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 44) {
            Button { vm.skip() } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(theme.palette.textSecondary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)

            Button { vm.pauseResume() } label: {
                ZStack {
                    Circle()
                        .fill(vm.phaseColor)
                        .frame(width: 76, height: 76)
                        .shadow(color: vm.phaseColor.opacity(0.35), radius: 14, y: 6)
                    Image(systemName: vm.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(.white)
                        .offset(x: vm.isRunning ? 0 : 2)
                }
            }
            .buttonStyle(.plain)

            Button { vm.stop(); dismiss() } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(theme.palette.textSecondary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
        }
    }

    private var completeState: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: vm.phase)

            Text(languageStore.strings.pomodoro_session_done)
                .font(.title2.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)

            Text(languageStore.strings.pomodoro_well_done)
                .font(.subheadline)
                .foregroundStyle(theme.palette.textSecondary)

            Button {
                vm.stop()
                dismiss()
            } label: {
                Text(languageStore.strings.close)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(.green)
                    .foregroundStyle(.white)
                    .cornerRadius(16)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
    }
}

// MARK: - Add Time Sheet

extension PomodoroView {
    private var addTimeSheet: some View {
        NavigationStack {
            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Image(systemName: "clock.badge.plus")
                        .font(.system(size: 48))
                        .foregroundStyle(theme.palette.primaryOrange)
                    Text(languageStore.strings.pomodoro_add_time_title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    if let task = vm.taskCompletionPrompt {
                        Text(task.name ?? "")
                            .font(.subheadline)
                            .foregroundStyle(theme.palette.textSecondary)
                    }
                }
                .padding(.top, 24)

                VStack(spacing: 12) {
                    Text(String(format: "%.1f h", addTimeHours))
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundStyle(theme.palette.textPrimary)

                    HStack(spacing: 32) {
                        Button {
                            if addTimeHours > 0.5 { addTimeHours = (addTimeHours - 0.5 * 10).rounded() / 10 }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(theme.palette.textSecondary)
                        }
                        .buttonStyle(.plain)

                        Button {
                            if addTimeHours < 12 { addTimeHours = (addTimeHours + 0.5 * 10).rounded() / 10 }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(theme.palette.primaryOrange)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer()

                Button {
                    vm.addHoursToTask(addTimeHours)
                    showAddTimeSheet = false
                } label: {
                    Text(languageStore.strings.pomodoro_add_hours(String(format: "%.1f", addTimeHours)))
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(theme.palette.primaryOrange)
                        .foregroundStyle(.white)
                        .cornerRadius(16)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .background(theme.palette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageStore.strings.cancel) {
                        vm.taskCompletionPrompt = nil
                        showAddTimeSheet = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Preview

#Preview {
    let vm = PomodoroViewModel()
    return PomodoroView(vm: vm)
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
