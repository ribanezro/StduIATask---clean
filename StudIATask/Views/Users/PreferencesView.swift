import SwiftUI

// MARK: - PreferencesView

struct PreferencesView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore

    // MARK: - Propietats

    @State private var selectedLanguage: UserEntity.Language = .catalan
    @State private var selectedTheme: UserEntity.Theme = .auto
    @State private var notificationsEnabled = true
    @State private var studyTipsEnabled = true
    @State private var isLoading = true
    @State private var hasChanges = false
    @State private var activeSelector: SelectorType? = nil

    // Determine if we're in onboarding or settings
    let isOnboarding: Bool
    @Environment(\.dismiss) var dismiss

    init(isOnboarding: Bool = true) {
        self.isOnboarding = isOnboarding
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(languageStore.strings.preferences_title)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(theme.palette.textPrimary)

                    Text(languageStore.strings.preferences_subtitle)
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
                    Spacer()
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                Label {
                                    Text(languageStore.strings.app_language)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(theme.palette.textPrimary)
                                } icon: {
                                    Image(systemName: "globe")
                                        .foregroundStyle(theme.palette.accent)
                                }

                                Button {
                                    activeSelector = .language
                                } label: {
                                    settingsSelectorLabel(title: languageDisplayTitle(selectedLanguage))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                Label {
                                    Text(languageStore.strings.appearance)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(theme.palette.textPrimary)
                                } icon: {
                                    Image(systemName: "paintbrush.fill")
                                        .foregroundStyle(theme.palette.accent)
                                }

                                Button {
                                    activeSelector = .theme
                                } label: {
                                    settingsSelectorLabel(title: languageStore.strings.themeDisplayName(selectedTheme))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Label {
                                            Text(languageStore.strings.notifications)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundStyle(theme.palette.textPrimary)
                                        } icon: {
                                            Image(systemName: "bell.fill")
                                                .foregroundStyle(theme.palette.accent)
                                        }

                                        Text(languageStore.strings.notifications_subtitle)
                                            .font(.caption)
                                            .foregroundStyle(theme.palette.textSecondary)
                                    }

                                    Spacer()

                                    Toggle("", isOn: $notificationsEnabled)
                                        .tint(theme.palette.primaryOrange)
                                        .onChange(of: notificationsEnabled) { _, _ in
                                            hasChanges = true
                                        }
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Label {
                                            Text(languageStore.strings.study_tips)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundStyle(theme.palette.textPrimary)
                                        } icon: {
                                            Image(systemName: "lightbulb.fill")
                                                .foregroundStyle(theme.palette.primaryOrange)
                                        }

                                        Text(languageStore.strings.study_tips_subtitle)
                                            .font(.caption)
                                            .foregroundStyle(theme.palette.textSecondary)
                                    }

                                    Spacer()

                                    Toggle("", isOn: $studyTipsEnabled)
                                        .tint(theme.palette.primaryOrange)
                                        .onChange(of: studyTipsEnabled) { _, _ in
                                            hasChanges = true
                                        }
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                Label {
                                    Text(languageStore.strings.data_privacy)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(theme.palette.textPrimary)
                                } icon: {
                                    Image(systemName: "lock.shield.fill")
                                        .foregroundStyle(theme.palette.accent)
                                }

                                HStack(spacing: 12) {
                                    Image(systemName: "checkmark.shield.fill")
                                        .foregroundStyle(.green)

                                    Text(languageStore.strings.cloudkit_privacy_text)
                                        .font(.caption)
                                        .foregroundStyle(theme.palette.textSecondary)

                                    Spacer()
                                }
                                .padding(12)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(8)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.palette.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                                    )
                            )
                        }
                        .padding(20)
                    }

                    Spacer()

                    if isOnboarding {
                        HStack(spacing: 12) {
                            Button(action: { session.onboardingStep = .availability }) {
                                Text(languageStore.strings.back)
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(theme.palette.fieldBorder)
                                    .foregroundStyle(theme.palette.textPrimary)
                                    .cornerRadius(12)
                            }

                            Button(action: completeOnboarding) {
                                Text(languageStore.strings.finish)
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
                        Button(action: savePreferences) {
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

            SettingsMenuOverlay(
                title: selectorTitle,
                options: selectorOptions,
                isPresented: Binding(
                    get: { activeSelector != nil },
                    set: { newValue in if !newValue { activeSelector = nil } }
                ),
                onSelect: handleSelectorPick
            )
            .environmentObject(theme)
            .zIndex(1000)
        }
        .onAppear {
            session.userViewModel.loadUser()
            loadUserPreferences()
        }
        .onReceive(session.userViewModel.$user) { _ in
            // Only reload when we're still waiting for the user to be available.
            // Subsequent $user publishes (from any CoreData save) must not overwrite
            // the user's in-progress selections.
            guard isLoading else { return }
            loadUserPreferences()
        }
    }

    // MARK: - Helpers

    private func loadUserPreferences() {
        // Language and theme are always read from their persistent stores
        // (UserDefaults-backed) to avoid CoreData timing issues.
        selectedLanguage = UserEntity.Language(appLanguage: languageStore.current)
        selectedTheme    = theme.storedTheme

        // Notification and study-tips prefs live only in the user entity.
        guard let user = session.userViewModel.user else {
            isLoading = true   // wait for user; language/theme already correct above
            return
        }
        notificationsEnabled = user.notificationsEnabled
        if let prefsJSON = user.preferencesJSON,
           let data = prefsJSON.data(using: .utf8),
           let prefs = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            studyTipsEnabled = prefs["studyTipsEnabled"] as? Bool ?? true
        }
        isLoading  = false
        hasChanges = false
    }

    private func savePreferences() {
        guard let user = session.userViewModel.user else { return }

        user.language = selectedLanguage.rawValue
        user.darkMode = (selectedTheme == .dark)
        user.notificationsEnabled = notificationsEnabled
        user.updatedAt = Date()

        var mergedPreferences: [String: Any] = [:]
        if let prefsJSON = user.preferencesJSON,
           let data = prefsJSON.data(using: .utf8),
           let decoded = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            mergedPreferences = decoded
        }
        mergedPreferences["appTheme"] = selectedTheme.rawValue
        mergedPreferences["studyTipsEnabled"] = studyTipsEnabled

        if let jsonData = try? JSONSerialization.data(withJSONObject: mergedPreferences),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            user.preferencesJSON = jsonString
        }

        PersistenceController.shared.save()

        // Update the persistent stores so they stay in sync with CoreData.
        languageStore.current = AppLanguage(userLanguage: selectedLanguage)
        theme.apply(selectedTheme)

        hasChanges = false

        if !isOnboarding {
            dismiss()
        }
    }

    private func completeOnboarding() {
        savePreferences()
        session.completeOnboarding()
    }

    private func applyLanguage(_ language: UserEntity.Language) {
        selectedLanguage = language
        if let user = session.userViewModel.user {
            user.language = language.rawValue
            user.updatedAt = Date()
            PersistenceController.shared.save()
        }
        languageStore.current = AppLanguage(userLanguage: language)
        hasChanges = true
    }

    private func applyTheme(_ appTheme: UserEntity.Theme) {
        selectedTheme = appTheme
        theme.apply(appTheme)
        if let user = session.userViewModel.user {
            user.darkMode = (appTheme == .dark)
            var mergedPreferences: [String: Any] = [:]
            if let prefsJSON = user.preferencesJSON,
               let data = prefsJSON.data(using: .utf8),
               let decoded = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                mergedPreferences = decoded
            }
            mergedPreferences["appTheme"] = appTheme.rawValue
            if let jsonData = try? JSONSerialization.data(withJSONObject: mergedPreferences),
               let jsonString = String(data: jsonData, encoding: .utf8) {
                user.preferencesJSON = jsonString
            }
            user.updatedAt = Date()
            PersistenceController.shared.save()
        }
        hasChanges = true
    }

    private var selectorTitle: String {
        switch activeSelector {
        case .language: return languageStore.strings.app_language
        case .theme: return languageStore.strings.appearance
        case .none: return ""
        }
    }

    private var selectorOptions: [SettingsMenuOption] {
        switch activeSelector {
        case .language:
            return UserEntity.Language.allCases.map { lang in
                SettingsMenuOption(
                    icon: nil,
                    badgeText: languageBadge(lang),
                    title: lang.displayName,
                    color: theme.palette.accent
                )
            }
        case .theme:
            return UserEntity.Theme.allCases.map { themeOption in
                let icon: String
                switch themeOption {
                case .light: icon = "sun.max.fill"
                case .dark: icon = "moon.fill"
                case .auto: icon = "gearshape.fill"
                }
                return SettingsMenuOption(
                    icon: icon,
                    badgeText: nil,
                    title: languageStore.strings.themeDisplayName(themeOption),
                    color: theme.palette.primaryOrange
                )
            }
        case .none:
            return []
        }
    }

    private func handleSelectorPick(_ index: Int) {
        switch activeSelector {
        case .language:
            guard UserEntity.Language.allCases.indices.contains(index) else { return }
            applyLanguage(UserEntity.Language.allCases[index])
        case .theme:
            guard UserEntity.Theme.allCases.indices.contains(index) else { return }
            applyTheme(UserEntity.Theme.allCases[index])
        case .none:
            break
        }
    }

    private enum SelectorType {
        case language
        case theme
    }

    private func languageBadge(_ language: UserEntity.Language) -> String {
        switch language {
        case .catalan: return "CAT"
        case .spanish: return "ESP"
        case .english: return "ENG"
        }
    }

    private func languageDisplayTitle(_ language: UserEntity.Language) -> String {
        "\(languageBadge(language)) · \(language.displayName)"
    }

    private func settingsSelectorLabel(title: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.body.weight(.medium))
                .foregroundStyle(theme.palette.textPrimary)
            Spacer()
            Image(systemName: "chevron.down")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(theme.palette.textSecondary.opacity(0.6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.palette.background.opacity(0.55))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }
}

#Preview("Onboarding") {
    PreferencesView(isOnboarding: true)
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(SessionViewModel())
        .environmentObject(LanguageStore())
}

#Preview("Settings") {
    NavigationStack {
        PreferencesView(isOnboarding: false)
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(SessionViewModel())
            .environmentObject(LanguageStore())
    }
}
