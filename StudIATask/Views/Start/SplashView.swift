import SwiftUI

// MARK: - SplashView

struct SplashView: View {
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var appeared = false

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(theme.palette.primaryOrange)
                        .frame(width: 120, height: 120)
                        .shadow(color: theme.palette.primaryOrange.opacity(0.25), radius: 10, x: 0, y: 6)
                    Image(systemName: "graduationcap")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)
                }
                Text(languageStore.strings.app_title)
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(theme.palette.darkBrown)
            }
            .opacity(appeared ? 1 : 0.1)
            .scaleEffect(appeared ? 1 : 0.9)
            .animation(.easeOut(duration: 0.4), value: appeared)
        }
        .onAppear {
            appeared = true
            // Espera 1.5 s perquè l'animació inicial acabi abans de comprovar login
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                session.checkIfUserLoggedIn()
            }
        }
    }
}

#Preview {
    SplashView()
        .environmentObject(SessionViewModel())
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
