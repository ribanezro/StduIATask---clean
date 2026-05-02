import SwiftUI
import CoreData

// MARK: - TaskDetailView

struct TaskDetailView: View {
    let task: TaskEntity
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var showDeleteAlert = false
    @State private var currentTask: TaskEntity?
    @State private var navigateToEdit = false

    private let design = DesignConstants.self

    private var linkedSessions: [StudySessionEntity] {
        let set = (currentTask ?? task).studySessions as? Set<StudySessionEntity> ?? []
        return set.sorted { ($0.startTime ?? .distantPast) < ($1.startTime ?? .distantPast) }
    }

    // MARK: - Body

    var body: some View {
        let displayedTask = currentTask ?? task

        ScrollView {
            VStack(spacing: 24) {
                headerSection(displayedTask)
                infoSection(displayedTask)
                notesSection(displayedTask)
                studySessionsSection
                if let subject = displayedTask.subject {
                    subjectInfoSection(subject: subject)
                }

                deleteButton
            }
            .padding(.horizontal, design.paddingHorizontal)
            .padding(.vertical, design.paddingVertical)
        }
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $navigateToEdit) {
            AddTaskView(taskToEdit: displayedTask, onSaved: {
                refetchCurrentTaskIfNeeded()
            })
            .environmentObject(theme)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundColor(theme.palette.primaryOrange)
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.edit) {
                    refetchCurrentTaskIfNeeded()
                    navigateToEdit = true
                }
                .foregroundColor(theme.palette.primaryOrange)
            }
         }
        .onAppear {
            if currentTask == nil {
                refetchCurrentTaskIfNeeded()
            }
        }
        .alert(languageStore.strings.delete_task_question, isPresented: $showDeleteAlert) {
            Button(languageStore.strings.delete, role: .destructive) {
                TaskRepository.shared.delete(displayedTask)
                dismiss()
            }
            Button(languageStore.strings.cancel, role: .cancel) {}
        }
    }

    // MARK: - Seccions

    private func headerSection(_ task: TaskEntity) -> some View {
        VStack(spacing: 16) {
            let color = Color(hex: task.subject?.colorHex ?? "#6645D6")
            let status = task.statusEnum

            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 80, height: 80)

                Image(systemName: status == .completed ? "checkmark.circle.fill" : "doc.text.fill")
                    .font(.system(size: 32))
                    .foregroundColor(color)
            }

            Text(task.name ?? languageStore.strings.unnamed)
                .font(.title.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            HStack(spacing: 8) {
                Image(systemName: "tag.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)

                Text(status.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .padding(.top, 20)
    }

    private func infoSection(_ task: TaskEntity) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(languageStore.strings.task_detail_title)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            VStack(spacing: 12) {
                infoRow(icon: "calendar", label: languageStore.strings.due_date, value: formattedDate(task.dueDate))

                Divider()
                    .padding(.vertical, 4)

                infoRow(icon: "clock", label: languageStore.strings.time_slot, value: formattedHours(task))

                Divider()
                    .padding(.vertical, 4)

                infoRow(icon: "flame", label: languageStore.strings.priority, value: priorityLabel(task.priority))

                Divider()
                    .padding(.vertical, 4)

                infoRow(icon: "chart.bar", label: languageStore.strings.estimated_hours, value: String(format: "%.1f h", task.estimatedHours))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
        }
    }

    private func notesSection(_ task: TaskEntity) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.description_label)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            if let notes = task.notes, !notes.isEmpty {
                Text(notes)
                    .font(.body)
                    .foregroundColor(theme.palette.darkBrown.opacity(0.85))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .fill(theme.palette.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                    .stroke(theme.palette.fieldBorder, lineWidth: 1)
                            )
                    )
            } else {
                Text(languageStore.strings.no_description)
                    .font(.subheadline)
                    .foregroundColor(theme.palette.darkBrown.opacity(0.5))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .fill(theme.palette.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                    .stroke(theme.palette.fieldBorder, lineWidth: 1)
                            )
                    )
            }
        }
    }

    private func subjectInfoSection(subject: SubjectEntity) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.subject_section)
                .font(.headline.weight(.bold))
                .foregroundColor(theme.palette.darkBrown)

            HStack(spacing: 12) {
                Circle()
                    .fill(Color(hex: subject.colorHex ?? "#6645D6"))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Circle()
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(subject.name ?? languageStore.strings.unnamed)
                        .font(.headline)
                        .foregroundColor(theme.palette.darkBrown)

                    if let teacher = subject.teacher {
                        Text(teacher)
                            .font(.subheadline)
                            .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                    }
                }

                Spacer()

                NavigationLink(destination: SubjectDetailView(objectID: subject.objectID).environmentObject(theme)) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(theme.palette.primaryOrange)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
        }
    }

    @ViewBuilder
    private var studySessionsSection: some View {
        let sessions = linkedSessions
        let completedCount = sessions.filter { $0.isCompleted }.count

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(languageStore.strings.study_sessions_label)
                    .font(.headline.weight(.bold))
                    .foregroundColor(theme.palette.darkBrown)
                Spacer()
                if !sessions.isEmpty {
                    Text("\(completedCount)/\(sessions.count)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }
            }

            if sessions.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 18))
                        .foregroundStyle(theme.palette.textSecondary)
                    Text(languageStore.strings.no_linked_sessions)
                        .font(.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            } else {
                VStack(spacing: 14) {
                    let progress = Double(completedCount) / Double(sessions.count)
                    VStack(spacing: 6) {
                        HStack {
                            Text(languageStore.strings.sessions_completed_of(completedCount, sessions.count))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.palette.textSecondary)
                            Spacer()
                            Text("\(Int(progress * 100))%")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(theme.palette.primaryOrange)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4).fill(theme.palette.fieldBorder).frame(height: 6)
                                RoundedRectangle(cornerRadius: 4).fill(theme.palette.primaryOrange)
                                    .frame(width: geo.size.width * progress, height: 6)
                                    .animation(.spring(response: 0.4), value: progress)
                            }
                        }
                        .frame(height: 6)
                    }
                    Divider()
                    VStack(spacing: 10) {
                        ForEach(sessions, id: \.objectID) { s in
                            StudySessionRow(session: s).environmentObject(theme)
                        }
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: design.cornerRadius, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
            }
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteAlert = true
        } label: {
            Text(languageStore.strings.delete_task)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)
        }
        .padding(.top, 20)
    }

    // MARK: - Helpers

    private func refetchCurrentTaskIfNeeded() {
        if let id = task.id, let fetched = TaskRepository.shared.fetchById(id) {
            currentTask = fetched
        } else {
            currentTask = task
        }
    }

    private func formattedDate(_ date: Date?) -> String {
        guard let date = date else { return "—" }
        let df = DateFormatter()
        df.dateStyle = .medium
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
        return df.string(from: date)
    }

    private func formattedHours(_ task: TaskEntity) -> String {
        guard let start = task.dueStartHour, let end = task.dueEndHour else { return "—" }
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return "\(df.string(from: start)) - \(df.string(from: end))"
    }

    private func priorityLabel(_ value: Int16) -> String {
        switch value {
        case 2: return languageStore.strings.priority_high
        case 1: return languageStore.strings.priority_normal
        case 0: return languageStore.strings.priority_low
        default: return "-"
        }
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(theme.palette.primaryOrange)
                .frame(width: 24)

            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(theme.palette.darkBrown.opacity(0.8))

            Spacer()

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.palette.darkBrown)
        }
    }
}

// MARK: - Preview

#Preview {
    let theme = StudIATaskTheme.shared
    let context = PersistenceController.shared.container.viewContext

    let example = SubjectEntity(context: context)
    example.name = "Programació Swift"
    example.colorHex = "#6645D6"

    let task = TaskEntity(context: context)
    task.id = UUID()
    task.name = "Entrega PAC 4"
    task.dueDate = Date()
    task.dueStartHour = Date()
    task.dueEndHour = Date().addingTimeInterval(3600)
    task.priority = 2
    task.status = TaskEntity.Status.pending.rawValue
    task.subject = example
    task.estimatedHours = 3
    task.notes = "Aquesta és una descripció de la tasca que volem fer. Es tracta d'un projecte interessant."

    return NavigationStack {
        TaskDetailView(task: task)
    }
    .environmentObject(theme)
}
