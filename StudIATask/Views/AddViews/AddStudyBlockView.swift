import SwiftUI

// MARK: - AddBlockedTimeView

struct AddBlockedTimeView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @Environment(\.verticalSizeClass) private var vSizeClass

    var blockedTimeToEdit: BlockedTimeEntity? = nil

    @State private var isEditingMode = false
    @StateObject private var viewModel = BlockedTimeViewModel()

    // Form fields
    @State private var name = ""
    @State private var date = Date()

    @State private var startTime: Date = {
        Calendar.current.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: Date()
        ) ?? Date()
    }()

    @State private var endTime: Date = {
        Calendar.current.date(
            bySettingHour: 10,
            minute: 0,
            second: 0,
            of: Date()
        ) ?? Date()
    }()

    @State private var notes = ""

    // Alerts
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showDeleteConfirm = false

    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        startTime < endTime
    }

    private var durationHours: Double {
        endTime.timeIntervalSince(startTime) / 3600.0
    }

    // Layout helpers
    private var isCompactWidth: Bool { hSizeClass == .compact }
    private var contentHorizontalPadding: CGFloat {
        // Slightly larger padding on iPad / regular width
        isCompactWidth ? DesignConstants.paddingHorizontal : max(24, DesignConstants.paddingHorizontal)
    }
    private var cardCornerRadius: CGFloat { DesignConstants.cornerRadius }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerIcon
                    .frame(maxWidth: .infinity)

                adaptiveCard(basicInfoSection)

                adaptiveCard(dateSection)

                adaptiveCard(timeSection)

                adaptiveCard(notesSection)

                saveButtonSection
                    .frame(maxWidth: .infinity)

                if isEditingMode {
                    deleteButtonSection
                        .frame(maxWidth: .infinity)
                }

                Color.clear.frame(height: 8)
            }
            .padding(.horizontal, contentHorizontalPadding)
            .padding(.vertical, DesignConstants.paddingVertical)
            .frame(maxWidth: 720) // Cap max width for very large iPad windows
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(theme.palette.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(isEditingMode ? languageStore.strings.edit_block : languageStore.strings.new_block_short)
                    .font(.headline)
                    .foregroundColor(theme.palette.textPrimary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageStore.strings.close) { dismiss() }
                    .foregroundColor(theme.palette.primaryOrange)
            }
        }
        .onAppear {
            isEditingMode = blockedTimeToEdit != nil
            if let blocked = blockedTimeToEdit {
                loadBlockedTimeData(blocked)
            }
        }
        .alert(languageStore.strings.success_title, isPresented: $showSuccessAlert) {
            Button(languageStore.strings.ok) { dismiss() }
        } message: {
            Text(isEditingMode
                 ? languageStore.strings.block_updated(name)
                 : languageStore.strings.block_created(name))
        }
        .alert(languageStore.strings.error_title, isPresented: $showErrorAlert) {
            Button(languageStore.strings.ok) {}
        } message: {
            Text(errorMessage)
        }
        .alert(languageStore.strings.delete_block_confirm, isPresented: $showDeleteConfirm) {
            Button(languageStore.strings.delete, role: .destructive) {
                if let blocked = blockedTimeToEdit {
                    viewModel.deleteBlockedTime(blocked)
                    dismiss()
                }
            }
            Button(languageStore.strings.cancel, role: .cancel) {}
        } message: {
            Text(languageStore.strings.action_irreversible)
        }
    }

    // Wraps sections into a responsive card container with consistent styling
    @ViewBuilder
    private func adaptiveCard<Content: View>(_ content: Content) -> some View {
        content
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )
    }

    private var headerIcon: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.15))
                    .frame(width: isCompactWidth ? 70 : 84, height: isCompactWidth ? 70 : 84)

                Image(systemName: "clock.badge.xmark.fill")
                    .font(.system(size: isCompactWidth ? 26 : 30, weight: .semibold))
                    .foregroundStyle(.red)
            }

            Text(isEditingMode ? languageStore.strings.edit_block : languageStore.strings.new_block_full)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)
        }
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(languageStore.strings.block_reason)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            TextField(languageStore.strings.block_reason_placeholder, text: $name)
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
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.block_date)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            GraphicalDatePicker(
                selection: $date,
                accentColor: UIColor.red
            )
            .frame(minHeight: 280, idealHeight: 320, maxHeight: 380)
            .background(theme.palette.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(theme.palette.fieldBorder, lineWidth: 1)
            )
        }
    }

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageStore.strings.time_slot)
                .font(.headline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            Group {
                if isCompactWidth {
                    VStack(spacing: 12) {
                        timePickerBlock(
                            title: languageStore.strings.start,
                            selection: $startTime
                        )
                        timePickerBlock(
                            title: languageStore.strings.end,
                            selection: $endTime
                        )
                    }
                } else {
                    HStack(spacing: 16) {
                        timePickerBlock(
                            title: languageStore.strings.start,
                            selection: $startTime
                        )
                        timePickerBlock(
                            title: languageStore.strings.end,
                            selection: $endTime
                        )
                    }
                }
            }

            if startTime < endTime {
                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.red)
                    Text(languageStore.strings.block_duration(durationHours))
                        .foregroundColor(theme.palette.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.red.opacity(0.08))
                .cornerRadius(10)
            } else {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(languageStore.strings.time_order_error)
                        .foregroundColor(.red)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
            }
        }
    }

    private func timePickerBlock(
        title: String,
        selection: Binding<Date>
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(theme.palette.textSecondary)

            TimePicker(
                selection: selection,
                accentColor: UIColor.red
            )
            .frame(minHeight: 100, idealHeight: 120, maxHeight: 140)
            .background(theme.palette.cardBackground)
            .cornerRadius(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                    Text(languageStore.strings.block_notes_placeholder)
                        .foregroundColor(theme.palette.textSecondary)
                        .padding(12)
                }

                TextEditor(text: $notes)
                    .foregroundColor(theme.palette.textPrimary)
                    .tint(theme.palette.primaryOrange)
                    .frame(minHeight: 90, idealHeight: 110)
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
                isEditingMode ? languageStore.strings.update_block : languageStore.strings.add_block,
                systemImage: isEditingMode ? "pencil.circle.fill" : "plus.circle.fill"
            )
            .font(.headline.weight(.semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isFormValid ? Color.red : theme.palette.fieldBorder)
            .cornerRadius(12)
            .shadow(color: isFormValid ? .red.opacity(0.25) : .clear, radius: 6, y: 3)
        }
        .disabled(!isFormValid)
        .opacity(isFormValid ? 1 : 0.6)
    }

    private var deleteButtonSection: some View {
        Button(role: .destructive) {
            showDeleteConfirm = true
        } label: {
            Text(languageStore.strings.delete_block)
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.08))
                .foregroundColor(.red)
                .cornerRadius(12)
        }
    }

    private func handleSave() {
        guard isFormValid else {
            errorMessage = languageStore.strings.complete_all_fields
            showErrorAlert = true
            return
        }

        if isEditingMode, let blocked = blockedTimeToEdit {
            viewModel.updateBlockedTime(
                blocked,
                name: name,
                date: date,
                startTime: startTime,
                endTime: endTime,
                notes: notes.isEmpty ? nil : notes
            )
        } else {
            viewModel.addBlockedTime(
                name: name,
                date: date,
                startTime: startTime,
                endTime: endTime,
                notes: notes.isEmpty ? nil : notes
            )
        }

        showSuccessAlert = true
    }

    private func loadBlockedTimeData(_ blocked: BlockedTimeEntity) {
        name = blocked.name ?? ""
        date = blocked.date ?? Date()
        startTime = blocked.startTime ?? Date()
        endTime = blocked.endTime ?? Date()
        notes = blocked.notes ?? ""
    }
}

#Preview {
    NavigationStack {
        AddBlockedTimeView()
            .environmentObject(StudIATaskTheme.shared)
    }
}
