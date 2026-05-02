import Foundation
import Combine

final class LanguageStore: ObservableObject {

    @Published var current: AppLanguage {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: Self.storageKey)
        }
    }

    var strings: Strings {
        Strings.forLanguage(current)
    }

    private static let storageKey = "app.language"

    init(current: AppLanguage = .default) {
        if let stored = UserDefaults.standard.string(forKey: Self.storageKey),
           let parsed = AppLanguage(rawValue: stored) {
            self.current = parsed
        } else {
            self.current = current
        }
    }
}
