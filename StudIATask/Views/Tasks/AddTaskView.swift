import SwiftUI
import CoreData

// MARK: - AddTaskView

struct AddTaskView: View {

    // MARK: - Propietats

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var taskToEdit: TaskEntity? = nil
    var initialSubject: SubjectEntity? = nil
    var onSaved: (() -> Void)? = nil
    @State private var isEditingMode: Bool = false

    @StateObject private var viewModel = TaskViewModel()

    @State private var taskName = ""
    @State private var taskDescription = ""
    @State private var selectedSubject: SubjectEntity? = nil
    @State private var dueDate = Date()
    @State private var dueStartHour = Date()
    @State private var dueEndHour = Date().addingTimeInterval(60 * 60)
    @State private var priority: Int16 = 1
    @State private var estimatedHours: Double = 1.0
    @State private var taskStatus: TaskEntity.Status = .pending

    @State private var userSubjects: [SubjectEntity] = []

    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showDatePicker = false
    @State private var showDeleteConfirm = false

    // MARK: - Constants de disseny

    struct Design {
        static let paddingHorizontal: CGFloat = DesignConstants.paddingHorizontal
        static let paddingVertical: CGFloat   = DesignConstants.paddingVertical
        static let sectionSpacing: CGFloat    = DesignConstants.sectionSpacing
        static let fieldSpacing: CGFloat      = DesignConstants.fieldSpacing
        static let cornerRadius: CGFloat      = DesignConstants.cornerRadius
        static let iconSize: CGFloat          = DesignConstants.iconSize
    }
    
    // MARK: - Computed
    
    private var subjectColor: Color {
        guard let subject = selectedSubject,
              let hex = subject.colorHex
        else {
            return theme.palette.accent
        }
        return Color(hex: hex)
    }
    
    private var isFormValid: Bool {
        !taskName.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedSubject != nil
    }
    
    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack(spacing: Design.sectionSpacing) {
                headerIcon
                basicInfoSection
                datesAndPrioritySection
                estimatedHoursSection
                statusSection
                saveButtonSection
                if isEditingMode {
                    deleteButtonSection
                }
            }
            .padding(.horizontal, Design.paddingHorizontal)
            .padding(.top, 20)
            .padding(.bottom, max(24, Design.paddingVertical * 2))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(isEditingMode ? languageStore.strings.edit_task : languageStore.strings.new_task)
                    .font(.headline)
                    .foregroundColor(theme.palette.textPrimary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.close) { dismiss() }
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .onAppear {
            loadUserSubjects()
            if let task = taskToEdit {
                loadTaskData(task)
                isEditingMode = true
            } else if let subject = initialSubject {
                selectedSubject = subject
            } else if selectedSubject == nil {
                selectedSubject = userSubjects.first
            }
        }
        .alert(languageStore.strings.success_title, isPresented: $showSuccessAlert) {
            Button(languageStore.strings.ok) {
                onSaved?()
                dismiss()
            }
        } message: {
            Text(isEditingMode ?
                 languageStore.strings.task_updated(taskName) :
                 languageStore.strings.task_created(taskName))
        }
        .alert(languageStore.strings.error_title, isPresented: $showErrorAlert) {
            Button(languageStore.strings.ok) {}
        } message: {
            Text(errorMessage)
        }
        .alert(languageStore.strings.delete_task_question, isPresented: $showDeleteConfirm) {
            Button(languageStore.strings.delete, role: .destructive) {
                if let task = taskToEdit {
                    viewModel.deleteTask(task)
                    dismiss()
                }
            }
            Button(languageStore.strings.cancel, role: .cancel) {}
        }
    }
    
    // MARK: - Header Icon
    
    private var headerIcon: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(subjectColor.opacity(0.15))
                    .frame(width: 70, height: 70)
                
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(subjectColor)
            }
            
            Text(isEditingMode ? languageStore.strings.edit_task : languageStore.strings.new_task)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Sections
    
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.palette.primaryOrange)
                    .frame(width: 20)
                
                Text(languageStore.strings.basic_info)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
            }
            
            // Nom
            VStack(alignment: .leading, spacing: 6) {
                Text(languageStore.strings.task_name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
                
                TextField(languageStore.strings.task_name_example, text: $taskName)
                    .font(.body)
                    .foregroundColor(theme.palette.textPrimary) // ← FIXED
                    .tint(subjectColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: Design.cornerRadius)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                    )
            }
            
            // Assignatura
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "book.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.palette.primaryOrange)
                        .frame(width: 20)
                    
                    Text(languageStore.strings.add_subject)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.palette.textPrimary)
                    
                    Spacer()
                    
                    Text(languageStore.strings.required)
                        .font(.caption)
                        .foregroundColor(.red)
                }
                
                Menu {
                    ForEach(userSubjects, id: \.self) { subject in
                        Button {
                            selectedSubject = subject
                        } label: {
                            HStack {
                                Circle()
                                    .fill(Color(hex: subject.colorHex ?? "#6645D6"))
                                    .frame(width: 8, height: 8)
                                Text(subject.name ?? languageStore.strings.unnamed)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        if let subject = selectedSubject {
                            Circle()
                                .fill(subjectColor)
                                .frame(width: 12, height: 12)
                            
                            Text(subject.name ?? languageStore.strings.unnamed)
                                .font(.body)
                                .foregroundColor(theme.palette.textPrimary)
                        } else {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(theme.palette.primaryOrange)
                            
                            Text(languageStore.strings.select_subject)
                                .font(.body)
                                .foregroundColor(theme.palette.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.palette.textSecondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: Design.cornerRadius)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                    )
                }
            }
            
            // Description - FIXED with proper colors
            VStack(alignment: .leading, spacing: 6) {
                Text(languageStore.strings.description_optional)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
                
                ZStack(alignment: .topLeading) {
                    // Placeholder
                    if taskDescription.isEmpty {
                        Text(languageStore.strings.add_task_details)
                            .font(.body)
                            .foregroundColor(theme.palette.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 16)
                    }
                    
                    TextEditor(text: $taskDescription)
                        .font(.body)
                        .foregroundColor(theme.palette.textPrimary) // ← FIXED
                        .tint(subjectColor)
                        .scrollContentBackground(.hidden)
                        .frame(height: 80)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 12)
                }
                .background(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
    
    private var datesAndPrioritySection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            HStack(spacing: 8) {
                Image(systemName: "calendar.circle.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.palette.primaryOrange)
                    .frame(width: 20)
                
                Text(languageStore.strings.date_and_priority)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
            }
            
            // Date
            VStack(alignment: .leading, spacing: 8) {
                Text(languageStore.strings.due_date)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)

                GraphicalDatePicker(
                    selection: $dueDate,
                    accentColor: UIColor(subjectColor)
                )
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .clipped()
                .cornerRadius(10)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: Design.cornerRadius)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: Design.cornerRadius)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                    )
            )

            // Hours
            VStack(alignment: .leading, spacing: 8) {
                Text(languageStore.strings.time_slot)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        timeField(title: languageStore.strings.start,    selection: $dueStartHour)
                        timeField(title: languageStore.strings.end_time, selection: $dueEndHour)
                    }

                    VStack(spacing: 10) {
                        timeField(title: languageStore.strings.start,    selection: $dueStartHour)
                        timeField(title: languageStore.strings.end_time, selection: $dueEndHour)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: Design.cornerRadius)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.cornerRadius)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                        )
                )
            }
            
            // Priority
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.palette.primaryOrange)
                        .frame(width: 20)
                    
                    Text(languageStore.strings.priority)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.palette.textPrimary)
                }

                ThemedPillPicker(
                    options: [Int16(0), Int16(1), Int16(2)],
                    selection: $priority,
                    label: {
                        switch $0 {
                        case 0:  return languageStore.strings.priority_low
                        case 1:  return languageStore.strings.priority_normal
                        default: return languageStore.strings.priority_high
                        }
                    }
                )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func timeField(title: String, selection: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(theme.palette.textSecondary)
            TimePicker(
                selection: selection,
                accentColor: UIColor(subjectColor)
            )
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .clipped()
            .cornerRadius(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var estimatedHoursSection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            HStack(spacing: 8) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.palette.primaryOrange)
                    .frame(width: 20)
                
                Text(languageStore.strings.estimated_hours)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
                
                Spacer()
                
                Text(String(format: "%.1f h", estimatedHours))
                    .font(.headline.weight(.bold))
                    .foregroundColor(subjectColor)
            }
            
            // Slider - FIXED with proper tint
            Slider(value: $estimatedHours, in: 0.5...10.0, step: 0.5)
                .tint(subjectColor)
                .accentColor(subjectColor) // ← Ensures slider is colored
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
    
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            HStack(spacing: 8) {
                Image(systemName: "tag.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.palette.primaryOrange)
                    .frame(width: 20)
                
                Text(languageStore.strings.status)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)
            }

            ThemedPillPicker(
                options: [TaskEntity.Status.pending, .inProgress, .completed],
                selection: $taskStatus,
                label: {
                    switch $0 {
                    case .pending:    return languageStore.strings.status_pending
                    case .inProgress: return languageStore.strings.status_in_progress
                    case .completed:  return languageStore.strings.status_completed
                    default:          return languageStore.strings.status_unknown
                    }
                }
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: Design.cornerRadius, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
    
    private var saveButtonSection: some View {
        Button(action: handleSave) {
            HStack {
                Image(systemName: isEditingMode ? "pencil.circle.fill" : "plus.circle.fill")
                Text(isEditingMode ? languageStore.strings.update_task : languageStore.strings.add_task_button)
                    .font(.headline.weight(.semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                isFormValid ?
                subjectColor :
                theme.palette.fieldBorder
            )
            .cornerRadius(12)
            .shadow(
                color: isFormValid ?
                subjectColor.opacity(0.3) :
                .clear,
                radius: 8, x: 0, y: 4
            )
        }
        .disabled(!isFormValid)
        .opacity(isFormValid ? 1 : 0.6)
    }
    
    private var deleteButtonSection: some View {
        Button(role: .destructive) {
            showDeleteConfirm = true
        } label: {
            Text(languageStore.strings.delete_task)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
    
    // MARK: - Actions
    
    private func handleSave() {
        guard isFormValid, let subject = selectedSubject else {
            errorMessage = languageStore.strings.error_name_and_subject
            showErrorAlert = true
            return
        }
        
        if isEditingMode, let task = taskToEdit {
            viewModel.updateTask(
                task,
                name: taskName,
                dueDate: dueDate,
                dueStartHour: dueStartHour,
                dueEndHour: dueEndHour,
                estimatedHours: estimatedHours,
                notes: taskDescription.isEmpty ? nil : taskDescription,
                priority: priority,
                status: taskStatus
            )
        } else {
            viewModel.addTask(
                name: taskName,
                subject: subject,
                dueDate: dueDate,
                dueStartHour: dueStartHour,
                dueEndHour: dueEndHour,
                estimatedHours: estimatedHours,
                notes: taskDescription.isEmpty ? nil : taskDescription,
                priority: priority
            )
        }
        
        showSuccessAlert = true
    }
    
    private func loadUserSubjects() {
        let repo = SubjectRepository.shared
        do {
            userSubjects = try repo.fetchAll()
        } catch {
            userSubjects = []
            errorMessage = languageStore.strings.error_loading_subjects
            showErrorAlert = true
        }
    }
    
    private func loadTaskData(_ task: TaskEntity) {
        taskName = task.name ?? ""
        taskDescription = task.notes ?? ""
        dueDate = task.dueDate ?? Date()
        dueStartHour = task.dueStartHour ?? Date()
        dueEndHour = task.dueEndHour ?? Date().addingTimeInterval(3600)
        priority = task.priority
        estimatedHours = task.estimatedHours
        taskStatus = task.statusEnum
        selectedSubject = task.subject
    }
}

#Preview {
    let theme = StudIATaskTheme.shared
    return NavigationStack {
        AddTaskView()
            .environmentObject(theme)
            .environmentObject(LanguageStore())
    }
}

