import SwiftUI

// MARK: - FormField

struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var isOptional: Bool = false //Camps opcionals
    var isMultiline: Bool = false //Camps amb més d'una línea
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(theme.palette.primaryOrange)

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(theme.palette.textPrimary)

                if isOptional {
                    Text(languageStore.strings.optional_label)
                        .font(.caption)
                        .foregroundColor(theme.palette.textSecondary)
                }
            }

            if isMultiline {
                multilineField
            } else {
                singleLineField
            }
        }
    }

    // MARK: - Seccions

    private var singleLineField: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(theme.palette.textSecondary)
                    .padding(.horizontal, 12)
            }

            TextField("", text: $text)
                .foregroundColor(theme.palette.textPrimary)
                .keyboardType(keyboardType)
                .tint(theme.palette.primaryOrange)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
        }
        .background(theme.palette.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.palette.fieldBorder, lineWidth: 1)
        )
        .cornerRadius(12)
    }

    private var multilineField: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(theme.palette.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
            }

            TextEditor(text: $text)
                .foregroundColor(theme.palette.textPrimary)
                .tint(theme.palette.primaryOrange)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 90)
                .padding(8)
        }
        .background(theme.palette.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.palette.fieldBorder, lineWidth: 1)
        )
        .cornerRadius(12)
    }
}
