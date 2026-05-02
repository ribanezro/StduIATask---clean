import SwiftUI

// MARK: - AddHolidayView

struct AddHolidayView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var holidayToEdit: HolidayEntity? = nil

    @State private var isEditingMode = false
    @StateObject private var viewModel = HolidayViewModel()

    // Form fields
    @State private var name = ""
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var notes = ""

    // Alerts
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showDeleteConfirm = false

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        startDate <= endDate
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerIcon
                basicInfoSection
                dateSection
                notesSection
                saveButtonSection

                if isEditingMode {
                    deleteButtonSection
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(isEditingMode ? languageStore.strings.edit_vacation : languageStore.strings.new_vacation)
                    .font(.headline)
                    .foregroundColor(theme.palette.textPrimary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.close) { dismiss() }
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .onAppear {
            isEditingMode = holidayToEdit != nil

            if let holiday = holidayToEdit {
                loadHolidayData(holiday)
            } else {
                endDate = Calendar.current.date(
                    byAdding: .day,
                    value: 7,
                    to: startDate
                ) ?? startDate
            }
        }
        .alert(languageStore.strings.success_title, isPresented: $showSuccessAlert) {
            Button(languageStore.strings.ok) { dismiss() }
        } message: {
            Text(isEditingMode
                 ? languageStore.strings.vacation_updated(name)
                 : languageStore.strings.vacation_created(name))
        }
        .alert(languageStore.strings.error_title, isPresented: $showErrorAlert) {
            Button(languageStore.strings.ok) {}
        } message: {
            Text(errorMessage)
        }
        .alert(languageStore.strings.delete_vacation_confirm, isPresented: $showDeleteConfirm) {
            Button(languageStore.strings.delete, role: .destructive) {
                if let holiday = holidayToEdit {
                    viewModel.deleteHoliday(holiday)
                    dismiss()
                }
            }
            Button(languageStore.strings.cancel, role: .cancel) {}
        } message: {
            Text(languageStore.strings.action_irreversible)
        }
    }

    // MARK: - Sections

    private var headerIcon: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(theme.palette.primaryOrange.opacity(0.15))
                    .frame(width: 70, height: 70)

                Image(systemName: "beach.umbrella.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
            }

            Text(isEditingMode ? languageStore.strings.edit_vacation : languageStore.strings.new_vacation)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)
        }
    }

    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(languageStore.strings.period_name)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            TextField(languageStore.strings.vacation_name_placeholder, text: $name)
                .foregroundColor(theme.palette.textPrimary)
                .tint(theme.palette.primaryOrange)
                .padding(12)
                .background(theme.palette.cardBackground)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1.2)
                )
        }
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(languageStore.strings.vacation_period)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            datePickerBlock(
                title: languageStore.strings.start_date,
                selection: $startDate
            )

            datePickerBlock(
                title: languageStore.strings.end_date,
                selection: $endDate
            )

            if startDate <= endDate {
                let days = Calendar.current
                    .dateComponents([.day], from: startDate, to: endDate)
                    .day ?? 0

                HStack {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundColor(theme.palette.primaryOrange)

                    Text(languageStore.strings.vacation_duration(days + 1))
                        .foregroundColor(theme.palette.textSecondary)
                }
                .padding(12)
                .background(theme.palette.primaryOrange.opacity(0.1))
                .cornerRadius(10)
            }
        }
    }

    private func datePickerBlock(
        title: String,
        selection: Binding<Date>
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .foregroundColor(theme.palette.textSecondary)

            GraphicalDatePicker(
                selection: selection,
                accentColor: UIColor(theme.palette.primaryOrange)
            )
            .frame(height: 350)
            .background(theme.palette.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.palette.fieldBorder, lineWidth: 1)
            )
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(languageStore.strings.additional_notes)
                    .foregroundColor(theme.palette.textPrimary)
                Spacer()
                Text(languageStore.strings.optional_label)
                    .foregroundColor(theme.palette.textSecondary)
            }

            ZStack(alignment: .topLeading) {
                if notes.isEmpty {
                    Text(languageStore.strings.vacation_notes_placeholder)
                        .foregroundColor(theme.palette.textSecondary)
                        .padding(12)
                }

                TextEditor(text: $notes)
                    .foregroundColor(theme.palette.textPrimary)
                    .tint(theme.palette.primaryOrange)
                    .frame(height: 100)
                    .padding(8)
            }
            .background(theme.palette.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.palette.fieldBorder, lineWidth: 1.2)
            )
        }
    }

    private var saveButtonSection: some View {
        Button(action: handleSave) {
            Label(
                isEditingMode ? languageStore.strings.update_vacation : languageStore.strings.add_vacation_button,
                systemImage: isEditingMode ? "pencil.circle.fill" : "plus.circle.fill"
            )
            .font(.headline.weight(.semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isFormValid ? theme.palette.primaryOrange : theme.palette.fieldBorder)
            .cornerRadius(12)
        }
        .disabled(!isFormValid)
        .opacity(isFormValid ? 1 : 0.6)
    }

    private var deleteButtonSection: some View {
        Button(role: .destructive) {
            showDeleteConfirm = true
        } label: {
            Text(languageStore.strings.delete_vacation)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .cornerRadius(12)
        }
    }

    // MARK: - Actions

    private func handleSave() {
        guard isFormValid else {
            errorMessage = languageStore.strings.complete_required_fields
            showErrorAlert = true
            return
        }

        if isEditingMode, let holiday = holidayToEdit {
            viewModel.updateHoliday(
                holiday,
                name: name,
                startDate: startDate,
                endDate: endDate,
                notes: notes.isEmpty ? nil : notes
            )
        } else {
            viewModel.addHoliday(
                name: name,
                startDate: startDate,
                endDate: endDate,
                notes: notes.isEmpty ? nil : notes
            )
        }

        showSuccessAlert = true
    }

    private func loadHolidayData(_ holiday: HolidayEntity) {
        name = holiday.name ?? ""
        startDate = holiday.startDate ?? Date()
        endDate = holiday.endDate ?? Date()
        notes = holiday.notes ?? ""
    }
}

#Preview {
    NavigationStack {
        AddHolidayView()
            .environmentObject(StudIATaskTheme.shared)
    }
}
