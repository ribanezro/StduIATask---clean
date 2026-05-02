import SwiftUI

// MARK: - AlgorithmPickerMenu

/// Full de selecció inferior per triar quin algorisme de planificació executar.
struct AlgorithmPickerMenu: View {
    @Binding var isPresented: Bool
    let onSelect: (ScheduleAlgorithm) -> Void
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    // MARK: - Body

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
                        Text(languageStore.strings.generate_schedule_button)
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
                        ForEach(Array(ScheduleAlgorithm.allCases.enumerated()), id: \.element.rawValue) { idx, algo in
                            algorithmRow(algo) {
                                guard algo.isAvailable else { return }
                                dismiss()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                                    onSelect(algo)
                                }
                            }
                            if idx < ScheduleAlgorithm.allCases.count - 1 {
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
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
    }

    // MARK: - Seccions

    @ViewBuilder
    private func algorithmRow(_ algo: ScheduleAlgorithm, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(algo.color.opacity(algo.isAvailable ? 0.16 : 0.08))
                        .frame(width: 46, height: 46)
                    Image(systemName: algo.icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(algo.color.opacity(algo.isAvailable ? 1.0 : 0.45))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(algo.displayName)
                        .font(.body.weight(.medium))
                        .foregroundStyle(
                            algo.isAvailable ? theme.palette.textPrimary : theme.palette.textSecondary
                        )
                    Text(algo.description)
                        .font(.caption)
                        .foregroundStyle(theme.palette.textSecondary)
                }

                Spacer()

                if !algo.isAvailable {
                    Text(languageStore.strings.soon_label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.secondary.opacity(0.12), in: Capsule())
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(theme.palette.textSecondary.opacity(0.5))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!algo.isAvailable)
    }

    // MARK: - Privat

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isPresented = false
        }
    }
}
