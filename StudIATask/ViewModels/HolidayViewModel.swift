import Foundation
import Combine

// MARK: - HolidayViewModel

final class HolidayViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var holidays:     [HolidayEntity] = []
    @Published var isLoading     = false
    @Published var errorMessage: String?

    private let repository   = HolidayRepository.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() {
        setupNotifications()
        loadHolidays()
    }

    // MARK: - Configuració

    private func setupNotifications() {
        NotificationCenter.default.publisher(for: .holidaysDidChange)
            .sink { [weak self] _ in self?.loadHolidays() }
            .store(in: &cancellables)
    }

    // MARK: - Consultes

    func loadHolidays() {
        isLoading = true
        errorMessage = nil
        do {
            holidays = try repository.fetchAll()
        } catch {
            errorMessage = "Error carregant vacances: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func loadUpcoming(limit: Int = 5) {
        do {
            holidays = try repository.fetchUpcoming(limit: limit)
        } catch {
            errorMessage = "Error carregant vacances: \(error.localizedDescription)"
        }
    }

    // MARK: - Escriptura

    func addHoliday(name: String, startDate: Date, endDate: Date, notes: String? = nil) {
        do {
            _ = try repository.createHoliday(name: name, startDate: startDate,
                                             endDate: endDate, notes: notes)
            ScheduleChangeDetector.shared.reportChange(.holidayChanged)
        } catch {
            errorMessage = "Error creant vacances: \(error.localizedDescription)"
        }
    }

    // MARK: - Actualització

    func updateHoliday(_ holiday: HolidayEntity, name: String? = nil,
                       startDate: Date? = nil, endDate: Date? = nil, notes: String? = nil) {
        do {
            try repository.updateHoliday(holiday, name: name, startDate: startDate,
                                         endDate: endDate, notes: notes)
            ScheduleChangeDetector.shared.reportChange(.holidayChanged)
        } catch {
            errorMessage = "Error actualitzant vacances: \(error.localizedDescription)"
        }
    }

    // MARK: - Eliminació

    func deleteHoliday(_ holiday: HolidayEntity) {
        do {
            try repository.deleteHoliday(holiday)
            ScheduleChangeDetector.shared.reportChange(.holidayChanged)
        } catch {
            errorMessage = "Error eliminant vacances: \(error.localizedDescription)"
        }
    }

    // MARK: - Helpers

    func isDateInHoliday(_ date: Date) -> Bool {
        holidays.contains {
            guard let start = $0.startDate, let end = $0.endDate else { return false }
            return date >= start && date <= end
        }
    }

    func getHolidaysFor(date: Date) -> [HolidayEntity] {
        holidays.filter {
            guard let start = $0.startDate, let end = $0.endDate else { return false }
            return date >= start && date <= end
        }
    }
}
