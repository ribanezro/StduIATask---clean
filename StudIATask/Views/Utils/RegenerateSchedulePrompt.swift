import SwiftUI

// MARK: - RegenerateSchedulePrompt

/// Overlay no bloquejant que informa l'estudiant que l'horari pot estar desactualitzat.
/// Apareix com a ZStack sobre ContentView sense bloquejar la navegació.
struct RegenerateSchedulePrompt: View {
    let reason: ScheduleChangeDetector.ChangeReason?
    let onRegenerate: () -> Void
    let onDismiss: () -> Void
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.28)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
                .transition(.opacity)

            VStack(spacing: 0) {
                Capsule()
                    .fill(.secondary.opacity(0.45))
                    .frame(width: 36, height: 4)
                    .padding(.top, 12)
                    .padding(.bottom, 4)

                HStack(spacing: 10) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color(red: 0.988, green: 0.600, blue: 0.227))
                    Text(languageStore.strings.schedule_outdated)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.secondary)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)

                Divider().opacity(0.4)

                VStack(alignment: .leading, spacing: 6) {
                    Text(reason?.message ?? languageStore.strings.data_changed_reason)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.palette.textPrimary)
                    Text(languageStore.strings.schedule_may_not_reflect)
                        .font(.footnote)
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)

                HStack(spacing: 12) {
                    Button(action: onDismiss) {
                        Text(languageStore.strings.keep_current)
                            .font(.body.weight(.medium))
                            .foregroundStyle(theme.palette.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                .secondary.opacity(0.12),
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )
                    }
                    Button(action: onRegenerate) {
                        Text(languageStore.strings.regenerate_button)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Color(red: 0.988, green: 0.600, blue: 0.227),
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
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
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .ignoresSafeArea()
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: reason?.message)
    }
}
