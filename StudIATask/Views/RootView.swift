import SwiftUI

// MARK: - RootView

struct RootView: View {

    // MARK: - Propietats

    @EnvironmentObject private var session:       SessionViewModel
    @EnvironmentObject private var scheduleVM:    StudySessionViewModel
    @EnvironmentObject private var theme:         StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @EnvironmentObject private var appState:      AppState
    @Environment(\.colorScheme) private var colorScheme

    // MARK: - Body

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            switch session.rootState {

            case .splash:
                SplashView()
                    .environmentObject(session)
                    .environmentObject(theme)

            case .loggedOut:
                Group {
                    switch session.onboardingStep {
                    case .details:
                        UserDetailsView()
                            .environmentObject(session)
                            .environmentObject(theme)

                    case .availability:
                        AvailabilityMatrixView()
                            .environmentObject(session)
                            .environmentObject(theme)

                    case .preferences:
                        PreferencesView()
                            .environmentObject(session)
                            .environmentObject(theme)
                    }
                }
                .transition(.move(edge: .trailing))

            case .loggedIn:
                ContentView()
                    .environmentObject(session)
                    .environmentObject(scheduleVM)
                    .environmentObject(theme)
            }
        }
        .preferredColorScheme(preferredColorScheme)
        .animation(.easeInOut(duration: 0.3), value: session.rootState)
        .animation(.easeInOut(duration: 0.3), value: session.onboardingStep)
        .onAppear {
            session.userViewModel.loadUser()
            applyThemeFromUser()
            applyLanguageFromUser()
        }
        .onReceive(session.userViewModel.$user) { _ in
            applyThemeFromUser()
            applyLanguageFromUser()
        }
        .onChange(of: colorScheme) { _, _ in
            if session.userViewModel.currentTheme == .auto { applyThemeFromUser() }
        }
        .sheet(isPresented: $appState.showAPIKeySetup) {
            APIKeySetupView()
                .environmentObject(theme)
                .environmentObject(appState)
                .interactiveDismissDisabled(true)
        }
    }

    // MARK: - Privat

    private var preferredColorScheme: ColorScheme? {
        switch session.userViewModel.currentTheme {
        case .light: return .light
        case .dark:  return .dark
        case .auto:  return nil
        }
    }

    private func applyThemeFromUser() {
        let palette: ColorPalette
        switch session.userViewModel.currentTheme {
        case .dark:  palette = StudIATaskTheme.dark
        case .light: palette = StudIATaskTheme.light
        case .auto:  palette = (colorScheme == .dark) ? StudIATaskTheme.dark : StudIATaskTheme.light
        }
        withAnimation(.easeInOut(duration: 0.25)) { theme.palette = palette }
    }

    private func applyLanguageFromUser() {
        guard let userLanguage = session.userViewModel.user?.languageEnum else { return }
        let appLanguage = AppLanguage(userLanguage: userLanguage)
        if languageStore.current != appLanguage {
            languageStore.current = appLanguage
        }
    }
}

#Preview {
    RootView()
        .environmentObject(SessionViewModel())
        .environmentObject(StudySessionViewModel())
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
        .environmentObject(AppState())
}
