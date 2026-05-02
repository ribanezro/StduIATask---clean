import SwiftUI

// MARK: - ContentView

struct ContentView: View {
    @EnvironmentObject private var session:         SessionViewModel
    @EnvironmentObject private var scheduleVM:      StudySessionViewModel
    @EnvironmentObject private var theme:           StudIATaskTheme
    @EnvironmentObject private var languageStore:   LanguageStore
    @EnvironmentObject private var changeDetector:  ScheduleChangeDetector

    @StateObject private var scheduleGenerator = ScheduleGeneratorViewModel()
    @State private var showAlgorithmPicker     = false
    @State private var showScheduleError       = false

    var body: some View {
        ZStack {
            TabView {
                NavigationStack {
                    HomeView()
                        .environmentObject(session)
                        .environmentObject(scheduleVM)
                        .environmentObject(theme)
                        .environmentObject(scheduleGenerator)
                }
                .tabItem { Label(languageStore.strings.tab_home, systemImage: "house.fill") }

                NavigationStack {
                    WeekScheduleView()
                        .environmentObject(scheduleVM)
                        .environmentObject(theme)
                        .environmentObject(scheduleGenerator)
                }
                .tabItem { Label(languageStore.strings.tab_schedule, systemImage: "calendar.badge.clock") }

                NavigationStack {
                    CalendarView()
                        .environmentObject(theme)
                }
                .tabItem { Label(languageStore.strings.tab_calendar, systemImage: "calendar") }

                NavigationStack {
                    SubjectsHubView()
                        .environmentObject(theme)
                }
                .tabItem { Label(languageStore.strings.tab_subjects, systemImage: "book.closed.fill") }

                NavigationStack {
                    AIChatView()
                        .environmentObject(theme)
                }
                .tabItem { Label(languageStore.strings.tab_assistant, systemImage: "bubble.left.and.bubble.right.fill") }
            }
            .tint(theme.palette.primaryOrange)
            .onChange(of: scheduleGenerator.error) { _, newError in
                if newError != nil { showScheduleError = true }
            }
            .alert("Error", isPresented: $showScheduleError) {
                Button("OK") { scheduleGenerator.error = nil }
            } message: {
                Text(scheduleGenerator.error?.errorDescription ?? "")
            }

            if changeDetector.pendingRegeneration {
                RegenerateSchedulePrompt(
                    reason: changeDetector.changeReason,
                    onRegenerate: {
                        changeDetector.dismissPending()
                        showAlgorithmPicker = true
                    },
                    onDismiss: { changeDetector.dismissPending() }
                )
                .environmentObject(theme)
                .zIndex(1)
                .transition(.opacity)
            }

            AlgorithmPickerMenu(isPresented: $showAlgorithmPicker) { algo in
                Task { await scheduleGenerator.generateSchedule(algorithm: algo) }
            }
            .environmentObject(theme)
            .zIndex(2)

            ScheduleComparisonOverlay(comparison: $scheduleGenerator.lastComparison)
                .environmentObject(theme)
                .zIndex(3)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: changeDetector.pendingRegeneration)
    }
}

#Preview {
    ContentView()
        .environmentObject(SessionViewModel())
        .environmentObject(StudySessionViewModel())
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
