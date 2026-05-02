//
//  SubjectDetailView.swift
//  StudIATask
//
//  Created by Rafael Ibáñez Rodríguez on 5/11/25.
//

import SwiftUI
import CoreData

struct SubjectDetailView: View {
    let objectID: NSManagedObjectID
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var isEditing = false
    @State private var showDeleteAlert = false
    @State private var currentSubject: SubjectEntity?
    @State private var showAddTask = false
    @State private var showAddExam = false
    @State private var showAddMenu = false
    @State private var showFinishOverlay = false
    @State private var tasks: [TaskEntity] = []
    @State private var exams: [ExamEntity] = []
    @State private var taskToShow: TaskEntity?
    
    private let design = SubjectsHubView.Design.self
    private let taskRepository = TaskRepository.shared
    private let examRepository = ExamRepository.shared
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Header
                    VStack(spacing: 16) {
                        ZStack(alignment: .bottomTrailing) {
                            Circle()
                                .fill(Color(hex: currentSubject?.colorHex ?? "#6645D6").opacity(0.2))
                                .frame(width: 80, height: 80)
                                .overlay(
                                    Text(initials)
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundColor(Color(hex: currentSubject?.colorHex ?? "#6645D6"))
                                )
                            if currentSubject?.isFinished == true {
                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 24, height: 24)
                                    .overlay(Circle().stroke(theme.palette.background, lineWidth: 2))
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                            }
                        }

                        Text(currentSubject?.name ?? languageStore.strings.unnamed)
                            .font(.title.weight(.bold))
                            .foregroundColor(theme.palette.darkBrown)

                        if currentSubject?.isFinished == true {
                            Label(languageStore.strings.finished_badge, systemImage: "checkmark.seal.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.green)
                                .clipShape(Capsule())
                        } else if let teacher = currentSubject?.teacher, !teacher.isEmpty {
                            Text(teacher)
                                .font(.subheadline)
                                .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                        }
                    }
                    .padding(.top, 20)

                    // Stats
                    HStack(spacing: 16) {
                        StatCard(
                            icon: "clock.fill",
                            label: languageStore.strings.study_hours_stat,
                            value: String(format: "%.1f h", currentSubject?.hoursStudied ?? 0)
                        )
                        StatCard(
                            icon: "checkmark.circle.fill",
                            label: languageStore.strings.tasks_section,
                            value: "\(taskCount)"
                        )
                    }
                    .padding(.horizontal)

                    // Exams list section
                    examsListSection

                    // Task List Section
                    taskListSection

                    // MARK: - Action buttons
                    VStack(spacing: 10) {
                        // Add button → custom AddMenu overlay
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                showAddMenu = true
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text(languageStore.strings.add_to_subject)
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme.palette.primaryOrange.opacity(0.12))
                            .foregroundColor(theme.palette.primaryOrange)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        .disabled(currentSubject == nil)
                        .opacity(currentSubject == nil ? 0.6 : 1)

                        // Mark as finished / reactivate
                        if let subject = currentSubject {
                            Button {
                                if subject.isFinished {
                                    subject.isFinished = false
                                    refetchSubject()
                                } else {
                                    showFinishOverlay = true
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: subject.isFinished
                                          ? "arrow.uturn.backward.circle.fill"
                                          : "checkmark.seal.fill")
                                    Text(subject.isFinished
                                         ? languageStore.strings.reactivate_subject
                                         : languageStore.strings.mark_as_finished_button)
                                        .font(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(subject.isFinished
                                            ? theme.palette.fieldBorder
                                            : Color.green.opacity(0.12))
                                .foregroundColor(subject.isFinished
                                                 ? theme.palette.textSecondary
                                                 : .green)
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }

                        // Delete
                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {
                            Text(languageStore.strings.delete_subject)
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .background(theme.palette.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { isEditing = true } label: {
                        Image(systemName: "pencil")
                    }
                    .foregroundColor(theme.palette.primaryOrange)
                    .disabled(currentSubject == nil)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(theme.palette.primaryOrange)
                }
            }
            .alert(languageStore.strings.delete_subject_confirm, isPresented: $showDeleteAlert) {
                Button(languageStore.strings.delete, role: .destructive) {
                    if let subject = currentSubject {
                        do {
                            try SubjectRepository.shared.delete(subject)
                            NotificationCenter.default.post(name: .subjectsDidChange, object: nil)
                            NotificationCenter.default.post(name: .examsDidChange, object: nil)
                            dismiss()
                        } catch { }
                    } else { dismiss() }
                }
                Button(languageStore.strings.cancel, role: .cancel) {}
            }
            .sheet(isPresented: $isEditing, onDismiss: {
                NotificationCenter.default.post(name: .subjectsDidChange, object: nil)
            }) {
                if let subject = currentSubject {
                    AddSubjectView(subjectToEdit: subject).environmentObject(theme)
                }
            }
            .sheet(isPresented: $showAddTask, onDismiss: loadTasks) {
                if let subject = currentSubject {
                    AddTaskView(initialSubject: subject).environmentObject(theme)
                }
            }
            .sheet(isPresented: $showAddExam, onDismiss: loadExams) {
                if let subject = currentSubject {
                    NavigationStack {
                        AddExamView(initialSubject: subject).environmentObject(theme)
                    }
                }
            }
            .fullScreenCover(item: $taskToShow, onDismiss: loadTasks) { task in
                NavigationStack {
                    TaskDetailView(task: task).environmentObject(theme)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .subjectsDidChange)) { _ in refetchSubject() }
            .onReceive(NotificationCenter.default.publisher(for: .examsDidChange)) { _ in loadExams() }
            .onReceive(NotificationCenter.default.publisher(for: .subjectFinalExamSaved)) { note in
                guard let subjectID = note.object as? NSManagedObjectID,
                      subjectID == currentSubject?.objectID,
                      currentSubject?.isFinished == false
                else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    showFinishOverlay = true
                }
            }
            .onAppear { refetchSubject() }

            // MARK: - Subject Add Menu overlay
            SubjectAddMenuOverlay(
                isPresented: $showAddMenu,
                onAddExam: {
                    showAddMenu = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { showAddExam = true }
                },
                onAddTask: {
                    showAddMenu = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { showAddTask = true }
                }
            )
            .environmentObject(theme)
            .zIndex(10)

            // MARK: - Mark Subject Finished overlay
            SubjectFinishedOverlay(
                isPresented: $showFinishOverlay,
                subjectName: currentSubject?.name ?? "",
                onConfirm: {
                    currentSubject?.isFinished = true
                    showFinishOverlay = false
                    refetchSubject()
                }
            )
            .environmentObject(theme)
            .zIndex(11)
        }
    }
    
    private var initials: String {
        let name = currentSubject?.name ?? "AS"
        let words = name.split(separator: " ")
        if words.count >= 2 {
            let first = String(words[0].prefix(1))
            let second = String(words[1].prefix(1))
            return "\(first)\(second)".uppercased()
        } else {
            return String(name.prefix(2)).uppercased()
        }
    }
    
    private var taskCount: Int {
        return tasks.count
    }
    
    // MARK: - Exams Section
    private var examsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.exams_section)
                .font(.headline)
                .foregroundColor(theme.palette.darkBrown)
                .padding(.horizontal)
            
            if exams.isEmpty {
                // Placeholder card with same styling and horizontal padding as list items
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        Image(systemName: "graduationcap.fill")
                            .foregroundColor(theme.palette.primaryOrange)
                            .imageScale(.large)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(languageStore.strings.no_exams_for_subject)
                                .font(.body.weight(.semibold))
                                .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
                .padding(.horizontal) // matches the list padding
            } else {
                VStack(spacing: 8) {
                    ForEach(exams, id: \.objectID) { exam in
                        NavigationLink {
                            ExamDetailView(exam: exam)
                                .environmentObject(theme)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "graduationcap.fill")
                                    .foregroundColor(theme.palette.primaryOrange)
                                    .imageScale(.large)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(exam.name ?? languageStore.strings.unnamed)
                                        .foregroundColor(theme.palette.darkBrown)
                                        .font(.body.weight(.semibold))
                                    
                                    Text(shortExamDate(exam.examDate))
                                        .font(.subheadline)
                                        .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(theme.palette.primaryOrange)
                                    .imageScale(.small)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.top, 8)
    }
    
    private var taskListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.tasks_section)
                .font(.headline)
                .foregroundColor(theme.palette.darkBrown)
                .padding(.horizontal)
            
            if tasks.isEmpty {
                // Placeholder card consistent with exams empty state and full width
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(theme.palette.primaryOrange)
                            .imageScale(.large)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(languageStore.strings.no_tasks_for_subject)
                                .font(.body.weight(.semibold))
                                .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                )
                .padding(.horizontal)
            } else {
                VStack(spacing: 8) {
                    ForEach(tasks, id: \.objectID) { task in
                        let isCompleted = task.statusEnum == .completed
                        
                        HStack(spacing: 10) {
                            Button {
                                toggleCompleted(task)
                            } label: {
                                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(isCompleted ? theme.palette.primaryOrange : theme.palette.darkBrown.opacity(0.5))
                                    .imageScale(.large)
                            }
                            .buttonStyle(.plain)
                            
                            HStack(spacing: 6) {
                                Text(task.name ?? languageStore.strings.unnamed)
                                    .foregroundColor(theme.palette.darkBrown)
                                    .strikethrough(isCompleted, color: theme.palette.darkBrown)
                                
                                if let due = task.dueDate {
                                    Text("(\(shortDueDate(due)))")
                                        .font(.subheadline)
                                        .foregroundColor(theme.palette.darkBrown.opacity(0.7))
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            taskToShow = task
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.top, 20)
    }
    
    private func refetchSubject() {
        if let updated = SubjectRepository.shared.fetchById(objectID) {
            currentSubject = updated
            loadTasks()
            loadExams()
        } else {
            dismiss()
        }
    }
    
    private func loadTasks() {
        guard let subject = currentSubject else {
            tasks = []
            return
        }
        let fetched = taskRepository.fetchAll(for: subject)
        let now = Date()
        tasks = fetched.filter { task in
            // Keep all non-completed tasks
            if task.statusEnum != .completed {
                return true
            }
            // For completed tasks: keep them visible until their end time has passed.
            if let end = task.dueEndHour {
                return now <= end
            }
            // If no end time, fallback to dueDate end of day logic (optional) or hide immediately.
            if let due = task.dueDate {
                // Consider end of that day at 23:59:59 if needed
                let endOfDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: due) ?? due
                return now <= endOfDay
            }
            // No timing info: hide completed immediately
            return false
        }
    }
    
    private func loadExams() {
        guard let subject = currentSubject else {
            exams = []
            return
        }
        exams = examRepository.fetchAll(for: subject)
    }
    
    private func toggleCompleted(_ task: TaskEntity) {
        let newStatus: TaskEntity.Status = task.statusEnum == .completed ? .pending : .completed
        task.setStatus(newStatus)
        taskRepository.update(task: task)
        loadTasks()
    }
    
    private func shortDueDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
        df.calendar = Calendar.current
        df.dateFormat = "d LLL"
        return df.string(from: date)
    }

    private func shortExamDate(_ date: Date?) -> String {
        guard let date else { return "—" }
        let df = DateFormatter()
        df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
        df.calendar = Calendar.current
        df.dateFormat = "d LLL"
        return df.string(from: date)
    }
}

// MARK: - Subject Add Menu Overlay

struct SubjectAddMenuOverlay: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    let onAddExam: () -> Void
    let onAddTask: () -> Void

    private let examColor = Color(red: 0.94, green: 0.32, blue: 0.26)
    private let taskColor = Color(red: 0.20, green: 0.68, blue: 0.42)

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { dismissMenu() }
                    .transition(.opacity)

                VStack(spacing: 0) {
                    Capsule()
                        .fill(.secondary.opacity(0.45))
                        .frame(width: 36, height: 4)
                        .padding(.top, 12).padding(.bottom, 4)

                    HStack {
                        Text(languageStore.strings.add_to_subject)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(theme.palette.textPrimary)
                        Spacer()
                        Button(action: dismissMenu) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(.secondary)
                                .symbolRenderingMode(.hierarchical)
                        }
                    }
                    .padding(.horizontal, 20).padding(.vertical, 14)

                    Divider().opacity(0.4)

                    VStack(spacing: 0) {
                        menuRow(icon: "graduationcap.fill", title: languageStore.strings.add_exam_action, color: examColor, action: onAddExam)
                        Divider().padding(.leading, 78).opacity(0.4)
                        menuRow(icon: "checkmark.square.fill", title: languageStore.strings.add_task_action, color: taskColor, action: onAddTask)
                    }
                    .padding(.bottom, 8)
                }
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(LinearGradient(colors: [.white.opacity(0.40), .white.opacity(0.06)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
                .padding(.horizontal, 16).padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
    }

    private func dismissMenu() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { isPresented = false }
    }

    @ViewBuilder
    private func menuRow(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(color.opacity(0.16)).frame(width: 46, height: 46)
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold)).foregroundStyle(color)
                }
                Text(title).font(.body.weight(.medium)).foregroundStyle(theme.palette.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
            }
            .padding(.horizontal, 20).padding(.vertical, 15).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Subject Finished Overlay

struct SubjectFinishedOverlay: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    let subjectName: String
    let onConfirm: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }
                    .transition(.opacity)

                VStack(spacing: 0) {
                    Capsule()
                        .fill(.secondary.opacity(0.45))
                        .frame(width: 36, height: 4)
                        .padding(.top, 12).padding(.bottom, 4)

                    // Trophy header
                    VStack(spacing: 10) {
                        ZStack {
                            Circle().fill(Color.green.opacity(0.15)).frame(width: 64, height: 64)
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 30)).foregroundStyle(Color.green)
                        }
                        Text(languageStore.strings.subject_finished_title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(theme.palette.textPrimary)
                        Text(languageStore.strings.subject_finish_message(subjectName))
                            .font(.subheadline)
                            .foregroundStyle(theme.palette.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)

                    Divider().opacity(0.4)

                    VStack(spacing: 0) {
                        Button(action: onConfirm) {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .fill(Color.green.opacity(0.16)).frame(width: 46, height: 46)
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 19, weight: .semibold)).foregroundStyle(Color.green)
                                }
                                Text(languageStore.strings.mark_as_finished)
                                    .font(.body.weight(.semibold)).foregroundStyle(theme.palette.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
                            }
                            .padding(.horizontal, 20).padding(.vertical, 15).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Divider().padding(.leading, 78).opacity(0.4)

                        Button(action: dismiss) {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .fill(theme.palette.textSecondary.opacity(0.12)).frame(width: 46, height: 46)
                                    Image(systemName: "clock.fill")
                                        .font(.system(size: 19, weight: .semibold))
                                        .foregroundStyle(theme.palette.textSecondary)
                                }
                                Text(languageStore.strings.not_now)
                                    .font(.body.weight(.medium)).foregroundStyle(theme.palette.textSecondary)
                                Spacer()
                            }
                            .padding(.horizontal, 20).padding(.vertical, 15).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 8)
                }
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(LinearGradient(colors: [.white.opacity(0.40), .white.opacity(0.06)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
                .padding(.horizontal, 16).padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
    }

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { isPresented = false }
    }
}

// MARK: - StatCard

struct StatCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    
    let icon: String
    let label: String
    let value: String
    let unit: String = ""
    let color: Color = .orange

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)

                Spacer()
            }

            VStack(alignment: .leading, spacing: 2) {
                // Label - use textSecondary (adapts automatically)
                Text(label)
                    .font(.caption.weight(.medium))
                    .foregroundColor(theme.palette.textSecondary)

                // Value - use textPrimary (adapts automatically)
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundColor(theme.palette.textPrimary)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
}
