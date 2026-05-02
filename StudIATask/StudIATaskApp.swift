import SwiftUI

@main
struct StudIATaskApp: App {

    @StateObject private var session       = SessionViewModel()
    @StateObject private var scheduleVM    = StudySessionViewModel()
    @StateObject private var theme         = StudIATaskTheme.shared
    @StateObject private var languageStore = LanguageStore()
    @StateObject private var appState      = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .environmentObject(scheduleVM)
                .environmentObject(theme)
                .environmentObject(languageStore)
                .environmentObject(ScheduleChangeDetector.shared)
                .environmentObject(appState)
                .environment(\.locale, Locale(identifier: languageStore.current.rawValue))
                .onAppear {
                    theme.apply(theme.storedTheme, animated: false)
                    session.checkIfUserLoggedIn()
                    NotificationManager.shared.requestPermission()
                }
        }
    }
}
