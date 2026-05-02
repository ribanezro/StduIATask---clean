import ActivityKit
import Foundation

// MARK: - PomodoroActivityAttributes

@available(iOS 16.2, *) // Live Activities no disponible en totes les versions de iOS
struct PomodoroActivityAttributes: ActivityAttributes {

    // MARK: - ContentState

    public struct ContentState: Codable, Hashable {
        var phase: PomodoroPhase
        var pomodorosCompleted: Int
        var totalPomodoros: Int
        var phaseEndDate: Date
    }

    let subjectName: String
    let subjectColorHex: String

    // MARK: - PomodoroPhase

    enum PomodoroPhase: String, Codable, Hashable {
        case working    = "working"
        case shortBreak = "shortBreak"
        case longBreak  = "longBreak"
        case complete   = "complete"

        var label: String {
            switch self {
            case .working:    return "Treballant"
            case .shortBreak: return "Descans curt"
            case .longBreak:  return "Descans llarg"
            case .complete:   return "Completat"
            }
        }

        var sfSymbol: String {
            switch self {
            case .working:    return "brain.head.profile"
            case .shortBreak: return "cup.and.saucer.fill"
            case .longBreak:  return "figure.walk"
            case .complete:   return "checkmark.circle.fill"
            }
        }
    }
}
