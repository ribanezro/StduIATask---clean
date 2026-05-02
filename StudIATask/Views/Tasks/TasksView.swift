import SwiftUI

// MARK: - TasksView

struct TasksView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var vm = TaskViewModel()

    @State private var showAddTask  = false
    @State private var selectedFilter: TaskFilter = .active

    enum TaskFilter: String, CaseIterable {
        case active, completed

        func label(_ s: Strings) -> String {
            switch self {
            case .active:    return s.filter_active_label
            case .completed: return s.filter_done_label
            }
        }
    }

    private var filteredTasks: [TaskEntity] {
        switch selectedFilter {
        case .active:    return vm.tasks.filter { $0.isActive }
        case .completed: return vm.tasks.filter { $0.statusEnum == .completed }
        }
    }

    private var overdueCount: Int { vm.tasks.filter { $0.isActive && $0.isOverdue }.count }

    // MARK: - Body

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                filterPicker
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                if filteredTasks.isEmpty {
                    emptyState
                } else {
                    taskList
                }
            }
        }
        .navigationTitle(languageStore.strings.tab_tasks)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showAddTask = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }
            }
        }
        .sheet(isPresented: $showAddTask, onDismiss: { vm.loadTasks() }) {
            AddTaskView()
                .environmentObject(theme)
        }
        .onAppear { vm.loadTasks() }
        .onReceive(NotificationCenter.default.publisher(for: .tasksDidChange)) { _ in
            vm.loadTasks()
        }
        .onReceive(NotificationCenter.default.publisher(for: .studiaDataDidChange)) { _ in
            vm.loadTasks()
        }
    }

    // MARK: - Seccions

    private var filterPicker: some View {
        HStack(spacing: 0) {
            ForEach(TaskFilter.allCases, id: \.rawValue) { filter in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedFilter = filter }
                } label: {
                    Text(filter.label(languageStore.strings))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            selectedFilter == filter
                                ? theme.palette.primaryOrange
                                : Color.clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                        .foregroundStyle(selectedFilter == filter ? .white : theme.palette.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.palette.cardBackground)
        )
    }

    private var taskList: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 10) {
                if selectedFilter == .active && overdueCount > 0 {
                    overdueGroup
                }
                ForEach(filteredTasks.filter { selectedFilter == .completed || !$0.isOverdue },
                        id: \.objectID) { task in
                    NavigationLink(destination: TaskDetailView(task: task)
                                    .environmentObject(theme)) {
                        TaskRow(task: task)
                            .environmentObject(theme)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }

    @ViewBuilder
    private var overdueGroup: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(languageStore.strings.overdue_label, systemImage: "exclamationmark.circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.red)

            ForEach(filteredTasks.filter { $0.isOverdue }, id: \.objectID) { task in
                NavigationLink(destination: TaskDetailView(task: task)
                                .environmentObject(theme)) {
                    TaskRow(task: task)
                        .environmentObject(theme)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: selectedFilter == .completed ? "checkmark.circle" : "tray")
                .font(.system(size: 48))
                .foregroundStyle(theme.palette.textSecondary.opacity(0.4))
            Text(selectedFilter == .completed
                 ? languageStore.strings.empty_tasks_completed
                 : languageStore.strings.empty_tasks_active)
                .font(.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
            Spacer()
        }
    }
}

// MARK: - TaskRow

struct TaskRow: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    let task: TaskEntity

    // MARK: - Propietats

    private var accent: Color {
        Color(hex: task.subject?.colorHex ?? "#FF6B35")
    }

    private var priorityColor: Color {
        switch task.priorityEnum {
        case .high:   return .red
        case .medium: return .orange
        case .low:    return .green
        }
    }

    private var dueDateLabel: String {
        guard let date = task.dueDate else { return "" }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        if task.isOverdue { return "−\(abs(days))d" }
        if days == 0 { return languageStore.strings.today }
        if days == 1 { return languageStore.strings.tomorrow }
        return "\(days)d"
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(priorityColor)
                .frame(width: 3, height: 40)

            Circle()
                .fill(accent)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.name ?? "")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(task.statusEnum == .completed
                                     ? theme.palette.textSecondary
                                     : theme.palette.textPrimary)
                    .strikethrough(task.statusEnum == .completed)
                    .lineLimit(1)

                if let subject = task.subject?.name {
                    Text(subject)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }

            Spacer()

            if let _ = task.dueDate {
                Text(dueDateLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(task.isOverdue ? .red : theme.palette.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        (task.isOverdue ? Color.red : theme.palette.fieldBorder).opacity(0.15),
                        in: Capsule()
                    )
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
}

#Preview {
    TasksView()
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
