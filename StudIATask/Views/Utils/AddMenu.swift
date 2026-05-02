import SwiftUI

// MARK: - AddMenuOverlay

struct AddMenuOverlay: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    @State private var showAddSubject     = false
    @State private var showAddTask        = false
    @State private var showAddExam        = false
    @State private var showAddHoliday     = false
    @State private var showAddBlockedTime = false

    private var items: [AddMenuItem] {
        [
            AddMenuItem(icon: "book.closed.fill",       title: languageStore.strings.add_subject,      color: Color(red: 0.42, green: 0.27, blue: 0.88)),
            AddMenuItem(icon: "checkmark.square.fill",  title: languageStore.strings.add_task,         color: Color(red: 0.20, green: 0.68, blue: 0.42)),
            AddMenuItem(icon: "graduationcap.fill",     title: languageStore.strings.add_exam,         color: Color(red: 0.94, green: 0.32, blue: 0.26)),
            AddMenuItem(icon: "beach.umbrella.fill",    title: languageStore.strings.add_vacation,     color: Color(red: 0.18, green: 0.70, blue: 0.75)),
            AddMenuItem(icon: "clock.badge.xmark.fill", title: languageStore.strings.add_blocked_time, color: Color(red: 0.97, green: 0.56, blue: 0.22)),
        ]
    }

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
                        .padding(.top, 12)
                        .padding(.bottom, 4)

                    HStack {
                        Text(languageStore.strings.add_title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(theme.palette.textPrimary)
                        Spacer()
                        Button(action: dismiss) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(.secondary)
                                .symbolRenderingMode(.hierarchical)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)

                    Divider().opacity(0.4)

                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.title) { index, item in
                            addRow(item: item) {
                                select(index: index)
                            }
                            if index < items.count - 1 {
                                Divider()
                                    .padding(.leading, 78)
                                    .opacity(0.4)
                            }
                        }
                    }
                    .padding(.bottom, 8)
                }
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.40), .white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
        .sheet(isPresented: $showAddSubject) {
            NavigationStack { AddSubjectView() }
                .environmentObject(theme)
        }
        .sheet(isPresented: $showAddTask) {
            NavigationStack { AddTaskView() }
                .environmentObject(theme)
        }
        .sheet(isPresented: $showAddExam) {
            NavigationStack { AddExamView() }
                .environmentObject(theme)
        }
        .sheet(isPresented: $showAddHoliday) {
            NavigationStack { AddHolidayView() }
                .environmentObject(theme)
        }
        .sheet(isPresented: $showAddBlockedTime) {
            NavigationStack { AddBlockedTimeView() }
                .environmentObject(theme)
        }
    }

    // MARK: - Helpers

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isPresented = false
        }
    }

    private func select(index: Int) {
        dismiss()
        // Delay breu perquè la card acabi de tancar-se abans d'obrir el sheet
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            switch index {
            case 0: showAddSubject     = true
            case 1: showAddTask        = true
            case 2: showAddExam        = true
            case 3: showAddHoliday     = true
            default: showAddBlockedTime = true
            }
        }
    }

    @ViewBuilder
    private func addRow(item: AddMenuItem, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(item.color.opacity(0.16))
                        .frame(width: 46, height: 46)
                    Image(systemName: item.icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(item.color)
                }
                Text(item.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(theme.palette.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - AddMenuItem

private struct AddMenuItem {
    let icon: String
    let title: String
    let color: Color
}

// MARK: - AddMenuButton

/// Orange "+" button for use in navigation toolbars.
struct AddMenuButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(Color(red: 0.988, green: 0.600, blue: 0.227))
        }
    }
}

// MARK: - SettingsMenuOverlay

struct SettingsMenuOption {
    let icon: String?
    let badgeText: String?
    let title: String
    let color: Color
}

struct SettingsMenuOverlay: View {
    let title: String
    let options: [SettingsMenuOption]
    @Binding var isPresented: Bool
    let onSelect: (Int) -> Void
    @EnvironmentObject private var theme: StudIATaskTheme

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
                        .padding(.top, 12)
                        .padding(.bottom, 4)

                    HStack {
                        Text(title)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(theme.palette.textPrimary)
                        Spacer()
                        Button(action: dismiss) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(.secondary)
                                .symbolRenderingMode(.hierarchical)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)

                    Divider().opacity(0.4)

                    VStack(spacing: 0) {
                        ForEach(Array(options.enumerated()), id: \.offset) { index, item in
                            Button {
                                // Aplica la selecció abans de tancar perquè l'estat del caller segueixi accessible
                                onSelect(index)
                                dismiss()
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                                            .fill(item.color.opacity(0.16))
                                            .frame(width: 52, height: 38)

                                        if let badge = item.badgeText {
                                            Text(badge)
                                                .font(.system(size: 12, weight: .heavy))
                                                .foregroundStyle(item.color)
                                        } else if let icon = item.icon {
                                            Image(systemName: icon)
                                                .font(.system(size: 18, weight: .semibold))
                                                .foregroundStyle(item.color)
                                        }
                                    }
                                    Text(item.title)
                                        .font(.body.weight(.medium))
                                        .foregroundStyle(theme.palette.textPrimary)
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 15)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < options.count - 1 {
                                Divider()
                                    .padding(.leading, 78)
                                    .opacity(0.4)
                            }
                        }
                    }
                    .padding(.bottom, 8)
                }
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.40), .white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
    }

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isPresented = false
        }
    }
}
