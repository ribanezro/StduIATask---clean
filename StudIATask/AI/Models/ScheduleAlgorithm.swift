import SwiftUI

// MARK: - ScheduleAlgorithm

enum ScheduleAlgorithm: String, CaseIterable {
    case basic       = "basic"
    case intelligent = "intelligent"
    case bandit      = "bandit"
    case llm         = "llm"
    
    var displayName: String {
        switch self {
        case .basic:       return "Basic (EDF)"
        case .intelligent: return "Intelligent"
        case .bandit:      return "Bandit (UCB1)"
        case .llm:         return "AI (LLM)"
        }
    }

    var description: String {
        switch self {
        case .basic:       return "Fast · deadline-first"
        case .intelligent: return "Smart · learns your habits"
        case .bandit:      return "Adaptive · explores & exploits"
        case .llm:         return "Natural language · flexible"
        }
    }

    var icon: String {
        switch self {
        case .basic:       return "bolt.fill"
        case .intelligent: return "brain.head.profile"
        case .bandit:      return "chart.line.uptrend.xyaxis"
        case .llm:         return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .basic:       return Color(red: 0.18, green: 0.70, blue: 0.45)
        case .intelligent: return Color(red: 0.42, green: 0.27, blue: 0.88)
        case .bandit:      return Color(red: 1.00, green: 0.42, blue: 0.21)
        case .llm:         return Color(red: 0.20, green: 0.55, blue: 0.95)
        }
    }

    var isAvailable: Bool {
        switch self {
        case .basic, .intelligent, .bandit, .llm: return true
        }
    }

    private static let defaultsKey = "lastUsedScheduleAlgorithm"

    static var lastUsed: ScheduleAlgorithm {
        get {
            let raw = UserDefaults.standard.string(forKey: defaultsKey) ?? ""
            return ScheduleAlgorithm(rawValue: raw) ?? .intelligent
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: defaultsKey)
        }
    }
}
