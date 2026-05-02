import SwiftUI

// MARK: - AvailabilityMatrixView

struct AvailabilityMatrixView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var userViewModel = UserViewModel()

    @State private var selectedSlots: Set<String> = []
    @State private var isLoading = true
    @State private var initialSlots: Set<String> = []

    let hours = 6...23
    let isOnboarding: Bool
    @Environment(\.dismiss) var dismiss

    // Els dies es llegeixen des de strings per suportar múltiples idiomes
    private var days: [String] { languageStore.strings.availability_days }

    init(isOnboarding: Bool = true) {
        self.isOnboarding = isOnboarding
    }

    var hasChanges: Bool { selectedSlots != initialSlots }

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(languageStore.strings.availability_title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(theme.palette.textPrimary)

                    Text(languageStore.strings.availability_subtitle)
                        .font(.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)

                Divider()
                    .background(theme.palette.fieldBorder)

                if isLoading {
                    Spacer()
                    ProgressView()
                        .tint(theme.palette.primaryOrange)
                    Text(languageStore.strings.loading_availability)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                        .padding(.top, 8)
                    Spacer()
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 16) {
                            HStack(spacing: 12) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundStyle(theme.palette.accent)
                                Text(languageStore.strings.availability_info)
                                    .font(.footnote)
                                    .foregroundStyle(theme.palette.textSecondary)
                            }
                            .padding(12)
                            .background(theme.palette.accent.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.horizontal, 20)

                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )

                                VStack(spacing: 1) {
                                    HStack(spacing: 1) {
                                        Text(languageStore.strings.hour)
                                            .font(.caption.weight(.semibold))
                                            .frame(width: 40)
                                            .foregroundStyle(theme.palette.textSecondary)

                                        ForEach(days, id: \.self) { day in
                                            Text(String(day.prefix(3)))
                                                .font(.caption2.weight(.semibold))
                                                .frame(maxWidth: .infinity)
                                                .foregroundStyle(theme.palette.textSecondary)
                                        }
                                    }
                                    .padding(8)
                                    .background(theme.palette.background)

                                    Divider()
                                        .background(theme.palette.fieldBorder)

                                    ForEach(Array(hours), id: \.self) { hour in
                                        HStack(spacing: 1) {
                                            Text(String(format: "%02d:00", hour))
                                                .font(.caption2)
                                                .frame(width: 40)
                                                .foregroundStyle(theme.palette.textSecondary)

                                            ForEach(0..<days.count, id: \.self) { dayIndex in
                                                let slotID = "\(dayIndex)-\(hour)"

                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 4)
                                                        .fill(
                                                            selectedSlots.contains(slotID) ?
                                                            theme.palette.primaryOrange :
                                                            theme.palette.background
                                                        )

                                                    if selectedSlots.contains(slotID) {
                                                        Image(systemName: "checkmark")
                                                            .font(.system(size: 8, weight: .bold))
                                                            .foregroundStyle(.white)
                                                    }
                                                }
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 30)
                                                .onTapGesture {
                                                    toggleSlot(slotID)
                                                }
                                            }
                                        }
                                        .padding(8)
                                        .background(theme.palette.background)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)

                            VStack(alignment: .leading, spacing: 8) {
                                Text(languageStore.strings.quick_actions)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.palette.textSecondary)
                                    .padding(.horizontal, 20)

                                HStack(spacing: 8) {
                                    Button(action: selectAllSlots) {
                                        Text(languageStore.strings.select_all)
                                            .font(.caption.weight(.semibold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(theme.palette.accent.opacity(0.1))
                                            .foregroundStyle(theme.palette.accent)
                                            .cornerRadius(6)
                                    }

                                    Button(action: selectWeekdays) {
                                        Text(languageStore.strings.weekdays)
                                            .font(.caption.weight(.semibold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(theme.palette.primaryOrange.opacity(0.1))
                                            .foregroundStyle(theme.palette.primaryOrange)
                                            .cornerRadius(6)
                                    }

                                    Button(action: deselectAllSlots) {
                                        Text(languageStore.strings.clear_all)
                                            .font(.caption.weight(.semibold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(theme.palette.fieldBorder)
                                            .foregroundStyle(theme.palette.textSecondary)
                                            .cornerRadius(6)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }

                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(theme.palette.primaryOrange)
                                Text(languageStore.strings.hours_selected(selectedSlots.count))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.palette.textSecondary)
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.vertical, 20)
                    }

                    Spacer()

                    if isOnboarding {
                        HStack(spacing: 12) {
                            Button(action: { session.onboardingStep = .details }) {
                                Text(languageStore.strings.back)
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(theme.palette.fieldBorder)
                                    .foregroundStyle(theme.palette.textPrimary)
                                    .cornerRadius(12)
                            }

                            Button(action: continueToNextStep) {
                                Text(languageStore.strings.continue_text)
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(theme.palette.primaryOrange)
                                    .foregroundStyle(.white)
                                    .cornerRadius(12)
                            }
                        }
                        .padding(20)
                    } else {
                        Button(action: saveAvailability) {
                            HStack {
                                if hasChanges {
                                    Image(systemName: "checkmark.circle.fill")
                                }
                                Text(hasChanges ? languageStore.strings.save_changes : languageStore.strings.no_changes)
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(hasChanges ? theme.palette.primaryOrange : theme.palette.fieldBorder)
                            .foregroundStyle(hasChanges ? .white : theme.palette.textSecondary)
                            .cornerRadius(12)
                        }
                        .disabled(!hasChanges)
                        .padding(20)
                    }
                }
            }
        }
        .onAppear {
            loadUserAvailability()
        }
    }

    // MARK: - Accions

    private func loadUserAvailability() {
        userViewModel.loadUser()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let user = userViewModel.user,
               let availabilityJSON = user.availabilityJSON,
               let data = availabilityJSON.data(using: .utf8),
               let availability = try? JSONDecoder().decode([String: Bool].self, from: data) {
                let loadedSlots = Set(availability.filter { $0.value }.keys)
                selectedSlots = loadedSlots
                initialSlots = loadedSlots
            } else {
                selectedSlots = []
                initialSlots = []
            }
            isLoading = false
        }
    }

    private func toggleSlot(_ slotID: String) {
        if selectedSlots.contains(slotID) {
            selectedSlots.remove(slotID)
        } else {
            selectedSlots.insert(slotID)
        }
    }

    private func selectAllSlots() {
        selectedSlots.removeAll()
        for dayIndex in 0..<days.count {
            for hour in hours {
                selectedSlots.insert("\(dayIndex)-\(hour)")
            }
        }
    }

    private func selectWeekdays() {
        selectedSlots.removeAll()
        for dayIndex in 0..<5 {
            for hour in 9...22 {
                selectedSlots.insert("\(dayIndex)-\(hour)")
            }
        }
    }

    private func deselectAllSlots() {
        selectedSlots.removeAll()
    }

    private func saveAvailability() {
        var availabilityDict: [String: Bool] = [:]
        for dayIndex in 0..<days.count {
            for hour in hours {
                let slotID = "\(dayIndex)-\(hour)"
                availabilityDict[slotID] = selectedSlots.contains(slotID)
            }
        }
        userViewModel.updateAvailability(availabilityDict)
        initialSlots = selectedSlots

        if !isOnboarding {
            dismiss()
        }
    }

    private func continueToNextStep() {
        saveAvailability()
        session.onboardingStep = .preferences
    }
}

#Preview("Onboarding") {
    AvailabilityMatrixView(isOnboarding: true)
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(SessionViewModel())
        .environmentObject(LanguageStore())
}

#Preview("Settings") {
    NavigationStack {
        AvailabilityMatrixView(isOnboarding: false)
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(SessionViewModel())
            .environmentObject(LanguageStore())
    }
}
