import SwiftUI
import CoreData

// MARK: - AddExamView

struct AddExamView: View {

    // MARK: - Propietats

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var examToEdit: ExamEntity? = nil
    var initialSubject: SubjectEntity? = nil
    var onSaved: (() -> Void)? = nil

    @State private var isEditingMode = false

    @StateObject private var viewModel = ExamViewModel()

    @State private var examName = ""
    @State private var examDate = Date()
    @State private var startHour: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
    @State private var endHour: Date = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date())!
    @State private var examType: ExamEntity.ExamType = .partial
    @State private var location: String = ""
    @State private var grade: String = ""
    @State private var notes: String = ""
    @State private var selectedSubject: SubjectEntity? = nil

    @State private var userSubjects: [SubjectEntity] = []

    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // MARK: - Helpers

    private var isFormValid: Bool {
        !examName.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedSubject != nil
    }

    private var suggestedHoursText: String {
        let weekly = selectedSubject.map { Double($0.credits) } ?? 3.0
        let hours = ExamEntity.suggestedStudyHours(examType: examType, subjectWeeklyHours: weekly)
        return languageStore.strings.suggested_prep_hours(hours)
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: DesignConstants.sectionSpacing) {
                headerIcon

                basicInfoSection
                dateAndTimeSection
                extraDetailsSection

                saveButtonSection
            }
            .padding(.horizontal, DesignConstants.paddingHorizontal)
            .padding(.vertical, DesignConstants.paddingVertical)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(isEditingMode ? languageStore.strings.edit_exam : languageStore.strings.new_exam)
                    .font(.headline)
                    .foregroundColor(theme.palette.textPrimary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.close) { dismiss() }
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .onAppear {
            isEditingMode = examToEdit != nil
            loadUserSubjects()

            if let exam = examToEdit {
                loadExamData(exam)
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
                 languageStore.strings.exam_updated(examName) :
                 languageStore.strings.exam_created(examName))
        }
        .alert(languageStore.strings.error_title, isPresented: $showErrorAlert) {
            Button(languageStore.strings.ok) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Seccions

    private var headerIcon: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(theme.palette.primaryOrange.opacity(0.15))
                    .frame(width: 70, height: 70)
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
            }
            Text(isEditingMode ? languageStore.strings.edit_exam : languageStore.strings.new_exam)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)
        }
        .padding(.bottom, 8)
    }

    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: DesignConstants.fieldSpacing) {
            SectionHeader(title: languageStore.strings.basic_info)

            FormField(
                title: languageStore.strings.exam_name,
                placeholder: languageStore.strings.exam_name_example,
                text: $examName,
                icon: "pencil.circle.fill"
            )

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "book.fill")
                        .foregroundStyle(theme.palette.primaryOrange)
                    Text(languageStore.strings.add_subject)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.palette.textPrimary)
                    Spacer()
                    if selectedSubject == nil {
                        Text(languageStore.strings.required).font(.caption).foregroundColor(.red)
                    }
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
                    HStack {
                        if let subject = selectedSubject {
                            Circle()
                                .fill(Color(hex: subject.colorHex ?? "#6645D6"))
                                .frame(width: 10, height: 10)
                            Text(subject.name ?? languageStore.strings.unnamed)
                                .foregroundColor(theme.palette.textPrimary)
                        } else {
                            Text(languageStore.strings.select_subject)
                                .foregroundColor(theme.palette.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(theme.palette.primaryOrange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.palette.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        selectedSubject != nil ?
                                        theme.palette.primaryOrange :
                                        theme.palette.fieldBorder,
                                        lineWidth: 1.2
                                    )
                            )
                    )
                }
            }
        }
    }

    private var dateAndTimeSection: some View {
        VStack(alignment: .leading, spacing: DesignConstants.fieldSpacing) {
            SectionHeader(title: languageStore.strings.date_and_time)

            VStack(spacing: 8) {
                Text(languageStore.strings.exam_date)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                GraphicalDatePicker(
                    selection: $examDate,
                    accentColor: UIColor(theme.palette.primaryOrange)
                )
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .clipped()
                .cornerRadius(10)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(languageStore.strings.hour)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.palette.textPrimary)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        timeField(title: languageStore.strings.start, selection: $startHour)
                        timeField(title: languageStore.strings.end, selection: $endHour)
                    }

                    VStack(spacing: 10) {
                        timeField(title: languageStore.strings.start, selection: $startHour)
                        timeField(title: languageStore.strings.end, selection: $endHour)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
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

    @ViewBuilder
    private func timeField(title: String, selection: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(theme.palette.textSecondary)
            TimePicker(
                selection: selection,
                accentColor: UIColor(theme.palette.primaryOrange)
            )
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .clipped()
            .cornerRadius(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var extraDetailsSection: some View {
        VStack(alignment: .leading, spacing: DesignConstants.fieldSpacing) {
            SectionHeader(title: languageStore.strings.additional_details)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "list.bullet")
                        .foregroundStyle(theme.palette.primaryOrange)
                    Text(languageStore.strings.type)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(theme.palette.textPrimary)
                }
                ThemedPillPicker(
                    options: ExamEntity.ExamType.allCases,
                    selection: $examType,
                    label: { $0.displayName },
                    columns: 3
                )
                Text(suggestedHoursText)
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
                    .padding(.top, 4)
            }

            FormField(
                title: languageStore.strings.location,
                placeholder: languageStore.strings.location_example,
                text: $location,
                icon: "mappin.circle.fill"
            )

            FormField(
                title: languageStore.strings.grade_optional,
                placeholder: languageStore.strings.exam_hours_example,
                text: $grade,
                icon: "star.circle.fill",
                keyboardType: .decimalPad,
                isOptional: true
            )

            FormField(
                title: languageStore.strings.additional_notes,
                placeholder: languageStore.strings.exam_notes_placeholder,
                text: $notes,
                icon: "text.alignleft",
                isOptional: true,
                isMultiline: true
            )
        }
    }

    private var saveButtonSection: some View {
        Button(action: handleSave) {
            HStack {
                Image(systemName: isEditingMode ? "pencil.circle.fill" : "plus.circle.fill")
                Text(isEditingMode ? languageStore.strings.update_exam : languageStore.strings.add_exam)
                    .font(.headline.weight(.semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                isFormValid ?
                theme.palette.primaryOrange :
                theme.palette.fieldBorder
            )
            .cornerRadius(12)
            .shadow(
                color: isFormValid ?
                theme.palette.primaryOrange.opacity(0.3) :
                .clear,
                radius: 8, x: 0, y: 4
            )
        }
        .disabled(!isFormValid)
        .opacity(isFormValid ? 1 : 0.6)
    }

    // MARK: - Accions

    private func handleSave() {
        guard isFormValid, let subject = selectedSubject else {
            errorMessage = languageStore.strings.error_name_and_subject
            showErrorAlert = true
            return
        }

        if isEditingMode, let exam = examToEdit {
            viewModel.updateExam(
                exam,
                name: examName,
                examDate: examDate,
                startHour: startHour,
                endHour: endHour,
                type: examType.rawValue,
                location: location.isEmpty ? nil : location,
                grade: Double(grade),
                notes: notes.isEmpty ? nil : notes
            )
        } else {
            viewModel.addExam(
                name: examName,
                examDate: examDate,
                startHour: startHour,
                endHour: endHour,
                type: examType.rawValue,
                location: location.isEmpty ? nil : location,
                grade: Double(grade),
                notes: notes.isEmpty ? nil : notes,
                subject: subject
            )
        }

        showSuccessAlert = true

        // Notify observers that a final exam was saved so SubjectDetailView can offer to mark it finished
        if examType == .final, let subjectID = selectedSubject?.objectID {
            NotificationCenter.default.post(name: .subjectFinalExamSaved, object: subjectID)
        }
    }

    private func loadExamData(_ exam: ExamEntity) {
        examName = exam.name ?? ""
        examDate = exam.examDate ?? Date()
        startHour = exam.startHour ?? Date()
        endHour = exam.endHour ?? Date()
        examType = ExamEntity.ExamType(rawValue: exam.type ?? "") ?? .partial
        location = exam.location ?? ""
        grade = exam.grade > 0 ? String(format: "%.1f", exam.grade) : ""
        notes = exam.notes ?? ""
        selectedSubject = exam.examSubject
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
}

#Preview {
    let theme = StudIATaskTheme.shared
    return NavigationStack {
        AddExamView()
            .environmentObject(theme)
            .environmentObject(LanguageStore())
    }
}
