import SwiftUI

// MARK: - UserProfileView

struct UserProfileView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @EnvironmentObject private var appState: AppState
    @StateObject private var userViewModel = UserViewModel()
    
    @State private var showEditProfile = false
    @State private var activeSelector: SelectorType? = nil
    
    @State private var selectedLanguage: UserEntity.Language = .catalan
    @State private var selectedTheme: UserEntity.Theme = .auto
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    theme.palette.background,
                    theme.palette.cardBackground
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    HeroProfileCard(user: userViewModel.user)
                        .environmentObject(theme)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    StatsGrid(user: userViewModel.user)
                        .environmentObject(theme)
                        .environmentObject(languageStore)
                        .padding(.horizontal, 20)
                    
                    SettingsSectionsFixed(
                        user: userViewModel.user,
                        selectedLanguage: $selectedLanguage,
                        selectedTheme: $selectedTheme,
                        onOpenLanguageSelector: { activeSelector = .language },
                        onOpenThemeSelector: { activeSelector = .theme },
                        onLanguageChange: { lang in
                            userViewModel.updateLanguage(lang)
                            languageStore.current = AppLanguage(userLanguage: lang)
                        },
                        onThemeChange: { th in
                            userViewModel.updateTheme(th)
                        }
                    )
                    .environmentObject(theme)
                    .environmentObject(session)
                    .environmentObject(languageStore)
                    .environmentObject(appState)
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 100)
                }
                .padding(.vertical, 12)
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
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showEditProfile = true }) {
                    Image(systemName: "pencil.line")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                        .accessibilityLabel(Text(languageStore.strings.edit_profile))
                }
            }
            ToolbarItem(placement: .principal) {
                Text(languageStore.strings.profile)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
            }
        }
        .sheet(isPresented: $showEditProfile) {
            NavigationStack {
                EditProfileView()
                    .environmentObject(theme)
            }
        }
        .onAppear {
            userViewModel.loadUser()
            if let user = userViewModel.user {
                selectedLanguage = user.languageEnum
                selectedTheme = user.currentTheme
            }
        }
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
            return UserEntity.Theme.allCases.map { th in
                let icon: String
                switch th {
                case .light: icon = "sun.max.fill"
                case .dark: icon = "moon.fill"
                case .auto: icon = "gearshape.fill"
                }
                return SettingsMenuOption(
                    icon: icon,
                    badgeText: nil,
                    title: languageStore.strings.themeDisplayName(th),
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
            let selected = UserEntity.Language.allCases[index]
            selectedLanguage = selected
            userViewModel.updateLanguage(selected)
            languageStore.current = AppLanguage(userLanguage: selected)
        case .theme:
            guard UserEntity.Theme.allCases.indices.contains(index) else { return }
            let selected = UserEntity.Theme.allCases[index]
            selectedTheme = selected
            userViewModel.updateTheme(selected)
        case .none:
            break
        }
    }

    private func languageBadge(_ language: UserEntity.Language) -> String {
        switch language {
        case .catalan: return "CAT"
        case .spanish: return "ESP"
        case .english: return "ENG"
        }
    }

    private enum SelectorType {
        case language
        case theme
    }
}

// MARK: - HeroProfileCard

struct HeroProfileCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    
    let user: UserEntity?
    
    var initials: String {
        guard let name = user?.name else { return "ST" }
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                theme.palette.primaryOrange,
                                theme.palette.primaryOrange.opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .overlay(
                        Circle()
                            .stroke(theme.palette.cardBackground, lineWidth: 4)
                    )
                    .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 20, y: 10)
                
                if let imageData = user?.profileImageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 92, height: 92)
                        .clipShape(Circle())
                } else {
                    Text(initials)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            VStack(spacing: 6) {
                Text(user?.name ?? "—")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)

                Text(user?.email ?? "—")
                    .font(.subheadline)
                    .foregroundStyle(theme.palette.textSecondary)

                HStack(spacing: 6) {
                    Text(user?.university ?? "—")
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(theme.palette.primaryOrange)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(theme.palette.primaryOrange.opacity(0.12))
                )
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 20, y: 10)
        )
    }
}

// MARK: - StatsGrid

struct StatsGrid: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    let user: UserEntity?

    private var subjectsCount: Int   { user?.subjectsArray.count ?? 0 }
    private var hoursStudied: Double { user?.hoursStudiedTotal ?? 0 }
    private var averageGrade: Double { user?.averageGradeAllExams ?? 0 }

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatTile(value: "\(subjectsCount)",
                     label: languageStore.strings.tab_subjects)
            StatTile(value: String(format: "%.0f", hoursStudied),
                     label: languageStore.strings.hours_studied_label)
            StatTile(value: averageGrade > 0 ? String(format: "%.1f", averageGrade) : "—",
                     label: languageStore.strings.stats_avg_grade)
            StatTile(value: "—",
                     label: languageStore.strings.days_in_a_row)
        }
    }
}

// MARK: - StatTile

struct StatTile: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)
            
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
        )
    }
}

// MARK: - SettingsSectionsFixed

struct SettingsSectionsFixed: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var session: SessionViewModel
    @EnvironmentObject private var languageStore: LanguageStore
    @EnvironmentObject private var appState: AppState
    @AppStorage("has_completed_setup") private var hasCompletedSetup: Bool = false

    let user: UserEntity?

    @Binding var selectedLanguage: UserEntity.Language
    @Binding var selectedTheme: UserEntity.Theme
    let onOpenLanguageSelector: () -> Void
    let onOpenThemeSelector: () -> Void
    let onLanguageChange: (UserEntity.Language) -> Void
    let onThemeChange: (UserEntity.Theme) -> Void

    @State private var showDeleteConfirm = false
    @State private var apiKeyConfigured = false

    var body: some View {
        VStack(spacing: 16) {
            SettingsSection(title: "Claude API") {
                HStack(spacing: 14) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(apiKeyConfigured ? Color.green : Color.orange)
                    Text(apiKeyConfigured ? languageStore.strings.api_key_configured : languageStore.strings.api_key_not_configured)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.palette.textPrimary)
                    Spacer()
                    Circle()
                        .fill(apiKeyConfigured ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                Divider().overlay(theme.palette.fieldBorder)
                Button {
                    appState.deleteAPIKey()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 14))
                            .foregroundStyle(theme.palette.primaryOrange)
                        Text(apiKeyConfigured ? languageStore.strings.change_api_key : languageStore.strings.configure_api_key)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(theme.palette.primaryOrange)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
            .environmentObject(theme)
            .onAppear { apiKeyConfigured = hasCompletedSetup }
            .onChange(of: hasCompletedSetup) { _, new in apiKeyConfigured = new }
            VStack(alignment: .leading, spacing: 12) {
                Text(languageStore.strings.app_settings)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
                    .padding(.horizontal, 4)

                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        Text(languageStore.strings.language_short)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(theme.palette.textPrimary)

                        Spacer()

                        Button { onOpenLanguageSelector() } label: {
                            HStack(spacing: 8) {
                                Text(languageDisplayTitle(selectedLanguage))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundStyle(theme.palette.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)

                    Divider().overlay(theme.palette.fieldBorder)

                    HStack(spacing: 14) {
                        Text(languageStore.strings.appearance)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(theme.palette.textPrimary)

                        Spacer()

                        Button { onOpenThemeSelector() } label: {
                            HStack(spacing: 8) {
                                Text(languageStore.strings.themeDisplayName(selectedTheme))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundStyle(theme.palette.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(theme.palette.fieldBorder, lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
                )
            }

            SettingsSection(title: languageStore.strings.study_section) {
                NavigationLink(destination: AvailabilityMatrixView(isOnboarding: false)
                    .environmentObject(theme)) {
                    settingsRow(title: languageStore.strings.availability_short)
                }
                .buttonStyle(.plain)

                Divider().overlay(theme.palette.fieldBorder)

                NavigationLink(destination: StudySchedulePreferencesView()
                    .environmentObject(theme)
                    .environmentObject(session)) {
                    settingsRow(title: languageStore.strings.study_preferences_short)
                }
                .buttonStyle(.plain)
            }
            .environmentObject(theme)

            SettingsSection(title: languageStore.strings.account) {
                Button(action: {}) {
                    settingsRow(title: languageStore.strings.personal_data)
                }
                .buttonStyle(.plain)

                Divider().overlay(theme.palette.fieldBorder)

                Button(action: {}) {
                    settingsRow(title: languageStore.strings.privacy_settings)
                }
                .buttonStyle(.plain)
            }
            .environmentObject(theme)

            SettingsSection(title: languageStore.strings.danger_zone) {
                Button(role: .destructive) { showDeleteConfirm = true } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(.red)
                        Text(languageStore.strings.delete_all_schedule)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.red)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
            }
            .environmentObject(theme)
            .confirmationDialog(
                languageStore.strings.delete_all_title,
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button(languageStore.strings.delete_all, role: .destructive) {
                    StudySessionRepository.shared.deleteAllSessions()
                }
                Button(languageStore.strings.cancel, role: .cancel) {}
            } message: {
                Text(languageStore.strings.delete_all_message)
            }
        }
    }

    @ViewBuilder
    private func settingsRow(title: String) -> some View {
        HStack(spacing: 14) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(theme.palette.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func languageDisplayTitle(_ language: UserEntity.Language) -> String {
        let badge: String
        switch language {
        case .catalan: badge = "CAT"
        case .spanish: badge = "ESP"
        case .english: badge = "ENG"
        }
        return "\(badge) · \(language.displayName)"
    }
}

// MARK: - SettingsSection

struct SettingsSection<Content: View>: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)
                .padding(.horizontal, 4)
            
            VStack(spacing: 0) {
                content
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
            )
        }
    }
}

#Preview {
    NavigationStack {
        UserProfileView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(SessionViewModel())
            .environmentObject(LanguageStore())
            .environmentObject(AppState())
    }
}
