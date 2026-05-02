import Foundation
import Combine

// MARK: - AppState

final class AppState: ObservableObject {
    static let shared = AppState()

    // MARK: - Propietats

    @Published var showAPIKeySetup: Bool

    private static let setupKey = "has_completed_setup"

    // MARK: - Inicialització

    init() {
        showAPIKeySetup = !UserDefaults.standard.bool(forKey: Self.setupKey)
    }

    // MARK: - Configuració

    func saveAPIKey(_ key: String) {
        try? KeychainService.save(key: "api_key", value: key)
        UserDefaults.standard.set(true, forKey: Self.setupKey)
        showAPIKeySetup = false
    }

    func deleteAPIKey() {
        KeychainService.delete(key: "api_key")
        UserDefaults.standard.set(false, forKey: Self.setupKey)
        showAPIKeySetup = true
    }
}
