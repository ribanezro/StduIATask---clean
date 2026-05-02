import Foundation
import Combine

// MARK: - BlockedTimeViewModel

final class BlockedTimeViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var blockedTimes: [BlockedTimeEntity] = []
    @Published var isLoading     = false
    @Published var errorMessage: String?

    private let repository   = BlockedTimeRepository.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() {
        setupNotifications()
        loadBlockedTimes()
    }

    // MARK: - Configuració

    private func setupNotifications() {
        NotificationCenter.default.publisher(for: .blockedTimesDidChange)
            .sink { [weak self] _ in self?.loadBlockedTimes() }
            .store(in: &cancellables)
    }

    // MARK: - Consultes

    func loadBlockedTimes() {
        isLoading = true
        errorMessage = nil
        do {
            blockedTimes = try repository.fetchAll()
        } catch {
            errorMessage = "Error carregant hores bloquejades: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func loadUpcoming(limit: Int = 10) {
        do {
            blockedTimes = try repository.fetchUpcoming(limit: limit)
        } catch {
            errorMessage = "Error carregant hores bloquejades: \(error.localizedDescription)"
        }
    }

    func loadBlockedTimes(for date: Date) {
        do {
            blockedTimes = try repository.fetchBlockedTimes(for: date)
        } catch {
            errorMessage = "Error carregant hores bloquejades: \(error.localizedDescription)"
        }
    }

    // MARK: - Escriptura

    func addBlockedTime(name: String, date: Date, startTime: Date, endTime: Date,
                        notes: String? = nil) {
        do {
            _ = try repository.createBlockedTime(name: name, date: date,
                                                 startTime: startTime, endTime: endTime,
                                                 notes: notes)
            ScheduleChangeDetector.shared.reportChange(.blockedTimeChanged)
        } catch {
            errorMessage = "Error creant hores bloquejades: \(error.localizedDescription)"
        }
    }

    // MARK: - Actualització

    func updateBlockedTime(_ blocked: BlockedTimeEntity, name: String? = nil, date: Date? = nil,
                           startTime: Date? = nil, endTime: Date? = nil, notes: String? = nil) {
        do {
            try repository.updateBlockedTime(blocked, name: name, date: date,
                                             startTime: startTime, endTime: endTime, notes: notes)
            ScheduleChangeDetector.shared.reportChange(.blockedTimeChanged)
        } catch {
            errorMessage = "Error actualitzant hores bloquejades: \(error.localizedDescription)"
        }
    }

    // MARK: - Eliminació

    func deleteBlockedTime(_ blocked: BlockedTimeEntity) {
        do {
            try repository.deleteBlockedTime(blocked)
            ScheduleChangeDetector.shared.reportChange(.blockedTimeChanged)
        } catch {
            errorMessage = "Error eliminant hores bloquejades: \(error.localizedDescription)"
        }
    }

    // MARK: - Helpers

    func getBlockedTimesFor(date: Date) -> [BlockedTimeEntity] {
        let calendar = Calendar.current
        return blockedTimes.filter {
            guard let d = $0.date else { return false }
            return calendar.isDate(d, inSameDayAs: date)
        }
    }

    func isTimeBlocked(date: Date, start: Date, end: Date) -> Bool {
        blockedTimes.contains(where: { entity in
            if let overlapsResult = (entity as? BlockedTimeEntityOverlapping)?
                .overlaps(date: date, start: start, end: end) {
                return overlapsResult
            }
            guard let entityDate  = entity.date,
                  let entityStart = entity.startTime,
                  let entityEnd   = entity.endTime else { return false }
            guard Calendar.current.isDate(entityDate, inSameDayAs: date) else { return false }
            return start < entityEnd && entityStart < end
        })
    }
}

private protocol BlockedTimeEntityOverlapping {
    func overlaps(date: Date, start: Date, end: Date) -> Bool
}
