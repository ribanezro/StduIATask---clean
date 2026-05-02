import SwiftUI

// MARK: - APIKeySetupView

struct APIKeySetupView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var theme: StudIATaskTheme
    @AppStorage("has_completed_setup") private var hasCompletedSetup: Bool = false

    @State private var keyInput = ""
    @State private var showValidationError = false

    private var isValid: Bool {
        keyInput.hasPrefix("sk-ant-") && keyInput.count > 20
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.palette.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 28) {
                        ZStack {
                            Circle()
                                .fill(theme.palette.primaryOrange.opacity(0.12))
                                .frame(width: 96, height: 96)
                            Image(systemName: "key.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(theme.palette.primaryOrange)
                        }
                        .padding(.top, 48)

                        VStack(spacing: 10) {
                            Text("Claude API Key Required")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(theme.palette.textPrimary)
                            Text("StudIA uses Claude to power the chat assistant and schedule generator. Enter your Anthropic API key to continue.")
                                .font(.subheadline)
                                .foregroundStyle(theme.palette.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("API Key")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(theme.palette.textSecondary)
                            SecureField("sk-ant-...", text: $keyInput)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(theme.palette.cardBackground)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(
                                                    showValidationError
                                                        ? Color.red.opacity(0.7)
                                                        : (isValid ? Color.green.opacity(0.6) : theme.palette.fieldBorder),
                                                    lineWidth: 1.5
                                                )
                                        )
                                )
                            if showValidationError {
                                Text("Key must start with sk-ant- and be longer than 20 characters.")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.horizontal, 24)

                        Button {
                            if isValid {
                                hasCompletedSetup = true
                                appState.saveAPIKey(keyInput)
                            } else {
                                showValidationError = true
                            }
                        } label: {
                            Text("Save Key")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(theme.palette.primaryOrange.opacity(isValid ? 1 : 0.4))
                                )
                        }
                        .padding(.horizontal, 24)

                        Link("Get an API key at console.anthropic.com",
                             destination: URL(string: "https://console.anthropic.com/keys")!)
                            .font(.caption)
                            .foregroundStyle(theme.palette.primaryOrange)

                        Spacer(minLength: 40)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .interactiveDismissDisabled(true)
        .onChange(of: keyInput) { _, _ in showValidationError = false }
    }
}
