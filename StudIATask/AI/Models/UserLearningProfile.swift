import Foundation

// MARK: - UserLearningProfile

struct UserLearningProfile: Codable {
    
    var productivityByHour: [Int: Double] = [:]
    var completionRateBySubject: [String: Double] = [:]
    var avgActualDurationBySubject: [String: Int] = [:]
    var lastStudiedBySubject: [String: Date] = [:]
    var totalCompletedSessions: Int = 0

    static var defaults: UserLearningProfile { UserLearningProfile() }
}

extension UserLearningProfile {
    private static let storageKey = "userLearningProfile_v1"

    static func load() -> UserLearningProfile {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let profile = try? JSONDecoder().decode(UserLearningProfile.self, from: data)
        else { return .defaults }
        return profile
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
