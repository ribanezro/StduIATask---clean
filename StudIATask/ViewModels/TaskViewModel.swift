import Foundation
import Combine

// MARK: - TaskViewModel

final class TaskViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var tasks:        [TaskEntity] = []
    @Published var isLoading     = false
    @Published var errorMessage: String?
    @Published var showError     = false

    private let repository = TaskRepository.shared

    // MARK: - Consultes

    func loadTasks() {
        isLoading = true
        DispatchQueue.main.async {
            self.tasks = self.repository.fetchAll()
            self.isLoading = false
        }
    }

    func loadTasks(for subject: SubjectEntity) {
        isLoading = true
        DispatchQueue.main.async {
            self.tasks = self.repository.fetchAll(for: subject)
            self.isLoading = false
        }
    }

    func loadTasksForDay(_ day: Date, subject: SubjectEntity? = nil) {
        isLoading = true
        DispatchQueue.main.async {
            self.tasks = self.repository.fetchForDay(day, subject: subject)
            self.isLoading = false
        }
    }

    func loadTasks(from startDate: Date, to endDate: Date) {
        isLoading = true
        DispatchQueue.main.async {
            self.tasks = self.repository.fetchBetween(startDate: startDate, endDate: endDate)
            self.isLoading = false
        }
    }

    // MARK: - Escriptura

    func addTask(
        name: String,
        subject: SubjectEntity,
        dueDate: Date? = nil,
        dueStartHour: Date? = nil,
        dueEndHour: Date? = nil,
        estimatedHours: Double = 0,
        notes: String? = nil,
        priority: Int16 = 1
    ) {
        repository.create(name: name, subject: subject, dueDate: dueDate,
                          dueStartHour: dueStartHour, dueEndHour: dueEndHour,
                          estimatedHours: estimatedHours, notes: notes,
                          priority: priority, status: .pending)
        loadTasks(for: subject)
        ScheduleChangeDetector.shared.reportChange(.taskAdded(name))
    }

    // MARK: - Actualització

    func updateTask(
        _ task: TaskEntity,
        name: String? = nil,
        dueDate: Date? = nil,
        dueStartHour: Date? = nil,
        dueEndHour: Date? = nil,
        estimatedHours: Double? = nil,
        notes: String? = nil,
        priority: Int16? = nil,
        status: TaskEntity.Status? = nil,
        spentHours: Double? = nil
    ) {
        repository.update(task: task, name: name, dueDate: dueDate,
                          dueStartHour: dueStartHour, dueEndHour: dueEndHour,
                          estimatedHours: estimatedHours, notes: notes,
                          priority: priority, status: status, spentHours: spentHours)
        if let subject = task.subject { loadTasks(for: subject) } else { loadTasks() }
    }

    func completeTask(_ task: TaskEntity) {
        repository.update(task: task, status: .completed)
        if let subject = task.subject { loadTasks(for: subject) } else { loadTasks() }
    }

    func addSpentHours(_ hours: Double, to task: TaskEntity) {
        repository.update(task: task, spentHours: task.spentHours + hours)
        if let subject = task.subject { loadTasks(for: subject) } else { loadTasks() }
    }

    func updateTaskPriority(_ priority: Int16, for task: TaskEntity) {
        repository.update(task: task, priority: priority)
        if let subject = task.subject { loadTasks(for: subject) } else { loadTasks() }
    }

    func updateTaskStatus(_ status: TaskEntity.Status, for task: TaskEntity) {
        repository.update(task: task, status: status)
        if let subject = task.subject { loadTasks(for: subject) } else { loadTasks() }
    }

    // MARK: - Eliminació

    func deleteTask(_ task: TaskEntity) {
        let subject = task.subject
        let name    = task.name ?? ""
        repository.delete(task)
        if let subject { loadTasks(for: subject) } else { loadTasks() }
        ScheduleChangeDetector.shared.reportChange(.taskDeleted(name))
    }

    // MARK: - Propietats derivades

    var tasksCount:               Int          { tasks.count }
    var completedTasksCount:      Int          { tasks.filter { $0.statusEnum == .completed }.count }
    var pendingTasksCount:        Int          { tasks.filter { $0.statusEnum == .pending }.count }
    var inProgressTasksCount:     Int          { tasks.filter { $0.statusEnum == .inProgress }.count }
    var overdueTasksCount:        Int          { tasks.filter { $0.isOverdue }.count }
    var highPriorityTasks:        [TaskEntity] { tasks.filter { $0.priorityEnum == .high } }
    var mediumPriorityTasks:      [TaskEntity] { tasks.filter { $0.priorityEnum == .medium } }
    var lowPriorityTasks:         [TaskEntity] { tasks.filter { $0.priorityEnum == .low } }
    var totalEstimatedHours:      Double       { tasks.reduce(0) { $0 + $1.estimatedHours } }
    var totalSpentHours:          Double       { tasks.reduce(0) { $0 + $1.spentHours } }
    var totalRemainingHours:      Double       { max(0, totalEstimatedHours - totalSpentHours) }

    var taskCompletionPercentage: Double {
        guard tasksCount > 0 else { return 0 }
        return (Double(completedTasksCount) / Double(tasksCount)) * 100
    }

    var nextTask: TaskEntity? {
        tasks.filter { !$0.isOverdue && $0.statusEnum != .completed }
            .min { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var tasksSortedByDueDate: [TaskEntity] {
        tasks.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var tasksSortedByPriority: [TaskEntity] {
        tasks.sorted { $0.priority > $1.priority }
    }
}
