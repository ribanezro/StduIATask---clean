import SwiftUI

// MARK: - AddSubjectView

struct AddSubjectView: View {

    // MARK: - Propietats

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var subjectToEdit: SubjectEntity? = nil
    @State private var isEditingMode: Bool = false

    @State private var subjectName = ""
    @State private var teacherName = ""
    @State private var semester = ""
    @State private var courseYear = ""
    @State private var selectedColor: Color = .blue

    @State private var showColorPicker = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false

    struct Design {
        static let paddingHorizontal: CGFloat = DesignConstants.paddingHorizontal
        static let paddingVertical: CGFloat = DesignConstants.paddingVertical
        static let sectionSpacing: CGFloat = DesignConstants.sectionSpacing
        static let fieldSpacing: CGFloat = DesignConstants.fieldSpacing
        static let cornerRadius: CGFloat = DesignConstants.cornerRadius
        static let iconSize: CGFloat = DesignConstants.iconSize
        static let colorCircleSize: CGFloat = DesignConstants.colorCircleSize
    }

    private let availableColors: [Color] = [
        .blue, .red, .green, .orange, .purple, .pink,
        .yellow, .cyan, .mint, .indigo, .brown
    ]

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            mainContent

            floatingButton
        }
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(isEditingMode ? languageStore.strings.edit_subject : languageStore.strings.new_subject)
                    .font(.headline)
                    .foregroundColor(theme.palette.darkBrown)
            }
        }
        .alert(languageStore.strings.success_title, isPresented: $showSuccessAlert) {
            Button(languageStore.strings.ok, role: .cancel) { dismiss() }
        } message: {
            Text(isEditingMode
                ? languageStore.strings.subject_updated(subjectName)
                : languageStore.strings.subject_created(subjectName))
        }
        .alert(languageStore.strings.error_title, isPresented: $showErrorAlert) {
            Button(languageStore.strings.ok, role: .cancel) {}
        } message: {
            Text(isEditingMode
                ? languageStore.strings.subject_update_error
                : languageStore.strings.subject_create_error)
        }
        .sheet(isPresented: $showColorPicker) {
            CustomColorPickerSheet(selectedColor: $selectedColor)
                .environmentObject(theme)
        }
        .onAppear {
            // Determine edit mode and populate fields if editing
            isEditingMode = subjectToEdit != nil
            if let subject = subjectToEdit {
                subjectName = subject.name ?? ""
                teacherName = subject.teacher ?? ""
                semester = subject.semester ?? ""
                courseYear = subject.courseYear > 0 ? String(subject.courseYear) : ""
                if let hex = subject.colorHex {
                    #if canImport(UIKit)
                    if let uiColor = UIColor(hex: hex) {
                        selectedColor = Color(uiColor)
                    }
                    #endif
                }
            }
        }
    }

    // MARK: - Seccions

    private var mainContent: some View {
        ScrollView {
            VStack(spacing: Design.sectionSpacing) {
                headerIcon

                basicInfoSection
                academicDetailsSection
                colorSelectionSection

                Color.clear.frame(height: 80)
            }
            .padding(.horizontal, Design.paddingHorizontal)
            .padding(.top, 20)
        }
    }

    private var headerIcon: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(theme.palette.primaryOrange.opacity(0.15))
                    .frame(width: Design.iconSize + 16, height: Design.iconSize)

                Image(systemName: "book.closed.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 8)
    }

    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            SectionHeader(title: languageStore.strings.basic_info)

            FormField(
                title: languageStore.strings.subject_name,
                placeholder: languageStore.strings.subject_name_example,
                text: $subjectName,
                icon: "textformat.abc"
            )

            FormField(
                title: languageStore.strings.teacher,
                placeholder: languageStore.strings.teacher_example,
                text: $teacherName,
                icon: "person.fill",
                isOptional: true
            )
        }
    }

    private var academicDetailsSection: some View {
        VStack(alignment: .leading, spacing: Design.fieldSpacing) {
            SectionHeader(title: languageStore.strings.academic_details)

            HStack(spacing: 12) {
                FormField(
                    title: languageStore.strings.course,
                    placeholder: "1",
                    text: $courseYear,
                    icon: "number",
                    keyboardType: .numberPad,
                    isOptional: true
                )

                FormField(
                    title: languageStore.strings.semester,
                    placeholder: languageStore.strings.semester_example,
                    text: $semester,
                    icon: "calendar",
                    isOptional: true
                )
            }
        }
    }

    private var colorSelectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: languageStore.strings.color_identifier)

            ColorGrid(
                colors: availableColors,
                selectedColor: $selectedColor,
                onCustomTap: { showColorPicker = true }
            )
        }
    }

    private var floatingButton: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [
                    theme.palette.background.opacity(0),
                    theme.palette.background.opacity(0.8),
                    theme.palette.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 40)

            Button(action: handleSave) {
                HStack(spacing: 8) {
                    Image(systemName: isEditingMode ? "pencil.circle.fill" : "plus.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text(isEditingMode ? languageStore.strings.edit_subject : languageStore.strings.add_subject)
                        .font(.headline)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: Design.cornerRadius)
                        .fill(theme.palette.primaryOrange)
                        .shadow(
                            color: theme.palette.primaryOrange.opacity(0.3),
                            radius: 8,
                            y: 4
                        )
                )
            }
            .disabled(isSaveDisabled)
            .opacity(isSaveDisabled ? 0.5 : 1.0)
            .padding(.horizontal, Design.paddingHorizontal)
            .padding(.bottom, 12)
            .padding(.top, 8)
            .background(theme.palette.background)
        }
    }

    // MARK: - Helpers

    private var isSaveDisabled: Bool {
        subjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Accions

    private func handleSave() {
        let trimmedName = subjectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        // No longer fetching or associating a user with subjects
        let teacher = teacherName.trimmingCharacters(in: .whitespacesAndNewlines)
        let sem = semester.trimmingCharacters(in: .whitespacesAndNewlines)
        let year = Int16(courseYear.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 1
        let colorHex = selectedColor.toHex()

        if isEditingMode, let subject = subjectToEdit {
            SubjectRepository.shared.update(
                subject: subject,
                name: trimmedName,
                colorHex: colorHex,
                teacher: teacher.isEmpty ? nil : teacher,
                semester: sem.isEmpty ? nil : sem,
                courseYear: year
            )
            showSuccessAlert = true
        } else {
            SubjectRepository.shared.add(
                name: trimmedName,
                colorHex: colorHex,
                teacher: teacher.isEmpty ? nil : teacher,
                semester: sem.isEmpty ? nil : sem,
                courseYear: year
            )
            showSuccessAlert = true
        }
    }
}

// MARK: - CustomColorPickerSheet

struct CustomColorPickerSheet: View {
    @Binding var selectedColor: Color
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        NavigationStack {
            ZStack {
                theme.palette.background.ignoresSafeArea()

                VStack(spacing: 32) {
                    VStack(spacing: 16) {
                        Text(languageStore.strings.choose_color)
                            .font(.title3.weight(.semibold))
                            .foregroundColor(theme.palette.darkBrown)

                        Text(languageStore.strings.choose_color_subtitle)
                            .font(.subheadline)
                            .foregroundColor(theme.palette.darkBrown.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)

                    ColorPicker("", selection: $selectedColor, supportsOpacity: false)
                        .labelsHidden()
                        .scaleEffect(1.5)
                        .padding(.vertical, 20)

                    VStack(spacing: 12) {
                        Text(languageStore.strings.preview)
                            .font(.caption)
                            .foregroundColor(theme.palette.darkBrown.opacity(0.6))

                        Circle()
                            .fill(selectedColor)
                            .frame(width: 80, height: 80)
                            .overlay(
                                Circle()
                                    .stroke(theme.palette.darkBrown.opacity(0.2), lineWidth: 2)
                            )
                            .shadow(color: selectedColor.opacity(0.3), radius: 8, y: 4)
                    }

                    Spacer()

                    Button(action: { dismiss() }) {
                        Text(languageStore.strings.confirm)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(theme.palette.primaryOrange)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle(languageStore.strings.custom_color)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageStore.strings.done) {
                        dismiss()
                    }
                    .foregroundColor(theme.palette.primaryOrange)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let theme = StudIATaskTheme.shared
    return NavigationStack {
        AddSubjectView()
    }
    .environmentObject(theme)
    .environmentObject(LanguageStore())
}
