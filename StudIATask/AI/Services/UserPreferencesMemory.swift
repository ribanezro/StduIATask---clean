import Foundation

// MARK: - UserPreferencesMemory

@MainActor
final class UserPreferencesMemory {
    static let shared = UserPreferencesMemory()
    private let defaultsKey = "studia_user_preferences"
    private init() {}

    // MARK: - Escriptura

    func savePreference(key: String, value: String) {
        var prefs = loadRaw()
        prefs[key] = value
        UserDefaults.standard.set(prefs, forKey: defaultsKey)
    }

    // MARK: - Lectura

    func getAllPreferences() -> String {
        let prefs = loadRaw()
        guard !prefs.isEmpty else { return "" }
        return prefs.sorted { $0.key < $1.key }.map { "• \($0.key): \($0.value)" }.joined(separator: "\n")
    }

    // MARK: - Detecció automàtica

    func detectAndSave(from message: String, response: String) {
        let combined = (message + " " + response).lowercased()
        let afterPatterns = [
            "no estudiar después de las",
            "no estudiar despres de les",
            "no estudiar después de les",
            "no estudiar after"
        ]
        for pattern in afterPatterns {
            if let range = combined.range(of: pattern) {
                let rest = String(combined[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                if let hour = extractHour(from: rest) {
                    savePreference(key: "no_study_after", value: hour)
                    break
                }
            }
        }
        let beforePatterns = [
            "no estudiar antes de las",
            "no estudiar antes de les",
            "no estudiar before"
        ]
        for pattern in beforePatterns {
            if let range = combined.range(of: pattern) {
                let rest = String(combined[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                if let hour = extractHour(from: rest) {
                    savePreference(key: "no_study_before", value: hour)
                    break
                }
            }
        }
        for pattern in [" és difícil", " es difícil", " és molt difícil", " es muy difícil"] {
            if let range = combined.range(of: pattern) {
                let before = String(combined[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                if let subject = before.split(separator: " ").last.map(String.init), !subject.isEmpty {
                    savePreference(key: "difficulty_\(subject)", value: "difícil")
                }
            }
        }
        for pattern in [" és fàcil", " es fácil", " és fácil"] {
            if let range = combined.range(of: pattern) {
                let before = String(combined[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                if let subject = before.split(separator: " ").last.map(String.init), !subject.isEmpty {
                    savePreference(key: "difficulty_\(subject)", value: "fàcil")
                }
            }
        }
        if combined.contains("pomodoro") { savePreference(key: "study_style", value: "Pomodoro") }
        if combined.contains("blocs llargs") || combined.contains("bloques largos") { savePreference(key: "study_style", value: "Blocs llargs") }
        if combined.contains("descansos freqüents") || combined.contains("descansos frecuentes") { savePreference(key: "study_style", value: "Descansos freqüents") }
    }

    // MARK: - Privat

    private func extractHour(from text: String) -> String? {
        let words = text.split(separator: " ").prefix(2)
        for word in words {
            let cleaned = word.trimmingCharacters(in: .punctuationCharacters)
            if cleaned.contains(":"), cleaned.count <= 5 { return String(cleaned) }
            if let h = Int(cleaned), h >= 0, h <= 23 { return String(format: "%02d:00", h) }
        }
        return nil
    }

    private func loadRaw() -> [String: String] {
        UserDefaults.standard.dictionary(forKey: defaultsKey) as? [String: String] ?? [:]
    }
}
