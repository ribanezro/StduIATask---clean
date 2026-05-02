import SwiftUI

// MARK: - AddHubView

struct AddHubView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    var body: some View {
        ZStack {
            theme.palette.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Spacer()
                        Text(languageStore.strings.add_title)
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(theme.palette.darkBrown)
                        Spacer()
                    }
                    .padding(.top, 14)

                    VStack(spacing: 14) {
                        NavigationLink {
                            AddSubjectView()
                                .environmentObject(theme)
                        } label: {
                            AddOptionRow(icon: "book.closed", title: languageStore.strings.add_subject)
                                .environmentObject(theme)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AddTaskView()
                                .environmentObject(theme)
                        } label: {
                            AddOptionRow(icon: "checkmark.square", title: languageStore.strings.add_task)
                                .environmentObject(theme)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AddExamView()
                        } label: {
                            AddOptionRow(icon: "doc.text", title: languageStore.strings.add_exam)
                                .environmentObject(theme)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AddHolidayView()
                        } label: {
                            AddOptionRow(icon: "calendar", title: languageStore.strings.add_vacation)
                                .environmentObject(theme)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AddBlockedTimeView()
                        } label: {
                            AddOptionRow(icon: "timer", title: languageStore.strings.add_blocked_time)
                                .environmentObject(theme)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, DesignConstants.paddingHorizontal)
                    .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
        }
    }
}

// MARK: - AddOptionRow

private struct AddOptionRow: View {
    let icon: String
    let title: String
    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.palette.primaryOrange.opacity(0.18))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(theme.palette.primaryOrange)
                }

                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(theme.palette.darkBrown)

                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
    }
}

#Preview {
    NavigationStack {
        AddHubView()
    }
    .environmentObject(StudIATaskTheme.shared)
    .environmentObject(LanguageStore())
}
