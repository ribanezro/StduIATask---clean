import Foundation
import Combine

// MARK: - ScheduleChangeDetector

@MainActor
final class ScheduleChangeDetector: ObservableObject {

    static let shared = ScheduleChangeDetector()

    @Published var pendingRegeneration = false
    @Published var changeReason: ChangeReason?

    private var pendingReason: ChangeReason?
    private var debounceTimer: Timer?

    private init() {}

    // MARK: - Raó del canvi

    enum ChangeReason {
        case taskAdded(String)
        case taskModified(String)
        case taskDeleted(String)
        case examAdded(String)
        case examModified(String)
        case examDeleted(String)
        case availabilityChanged
        case holidayChanged
        case blockedTimeChanged

        var message: String {
            switch self {
            case .taskAdded(let n):    return "You added \"\(n)\"."
            case .taskModified(let n): return "You modified \"\(n)\"."
            case .taskDeleted(let n):  return "You deleted \"\(n)\"."
            case .examAdded(let n):    return "You added exam \"\(n)\"."
            case .examModified(let n): return "You modified exam \"\(n)\"."
            case .examDeleted(let n):  return "You deleted exam \"\(n)\"."
            case .availabilityChanged: return "Your weekly availability changed."
            case .holidayChanged:      return "Your holidays changed."
            case .blockedTimeChanged:  return "A blocked time slot changed."
            }
        }
    }

    // MARK: - Notificació de canvis

    func reportChange(_ reason: ChangeReason) {
        pendingReason = reason
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.changeReason = self.pendingReason
                self.pendingRegeneration = true
            }
        }
    }

    // MARK: - Reset

    func dismissPending() {
        pendingRegeneration = false
        changeReason  = nil
        pendingReason = nil
        debounceTimer?.invalidate()
        debounceTimer = nil
    }
}
