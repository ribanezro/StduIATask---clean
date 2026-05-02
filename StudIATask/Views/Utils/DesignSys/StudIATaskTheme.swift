import SwiftUI
import Combine

// MARK: - StudIATaskTheme

final class StudIATaskTheme: ObservableObject {
    static let shared = StudIATaskTheme()

    @Published var palette: ColorPalette

    private static let storageKey = "app.theme"

    // MARK: - Propietats

    static let light = ColorPalette(
        background:     Color(red: 0.996, green: 0.964, blue: 0.933),
        primaryOrange:  Color(red: 0.988, green: 0.600, blue: 0.227),
        darkBrown:      Color(red: 0.349, green: 0.161, blue: 0.078),
        fieldBorder:    Color(red: 0.988, green: 0.600, blue: 0.227).opacity(0.25),
        cardBackground: Color.white.opacity(0.9),
        textPrimary:    Color(red: 0.349, green: 0.161, blue: 0.078),
        textSecondary:  Color(red: 0.349, green: 0.161, blue: 0.078).opacity(0.6),
        accent:         Color(red: 0.988, green: 0.600, blue: 0.227)
    )

    static let dark = ColorPalette(
        background:     Color(red: 0.10, green: 0.10, blue: 0.11),
        primaryOrange:  Color(red: 1.0, green: 0.65, blue: 0.25),
        darkBrown:      Color.white.opacity(0.85),
        fieldBorder:    Color.white.opacity(0.15),
        cardBackground: Color(red: 0.18, green: 0.18, blue: 0.20),
        textPrimary:    Color.white,
        textSecondary:  Color.white.opacity(0.7),
        accent:         Color(red: 1.0, green: 0.65, blue: 0.25)
    )

    // MARK: - Inicialització

    init() {
        let stored = UserDefaults.standard.string(forKey: Self.storageKey)
            .flatMap { UserEntity.Theme(rawValue: $0) } ?? .auto
        palette = stored == .dark ? Self.dark : Self.light
    }

    // MARK: - Helpers

    var storedTheme: UserEntity.Theme {
        UserDefaults.standard.string(forKey: Self.storageKey)
            .flatMap { UserEntity.Theme(rawValue: $0) } ?? .auto
    }

    func apply(_ theme: UserEntity.Theme, animated: Bool = true) {
        UserDefaults.standard.set(theme.rawValue, forKey: Self.storageKey)
        let newPalette: ColorPalette
        switch theme {
        case .light: newPalette = Self.light
        case .dark:  newPalette = Self.dark
        case .auto:
            let isDarkSystem = UITraitCollection.current.userInterfaceStyle == .dark
            newPalette = isDarkSystem ? Self.dark : Self.light
        }
        if animated {
            withAnimation(.easeInOut(duration: 0.25)) { palette = newPalette }
        } else {
            palette = newPalette
        }
    }

    var isDark: Bool { palette.background != Self.light.background }

    func toggle() { apply(isDark ? .light : .dark) }
}
