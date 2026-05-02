import SwiftUI

// MARK: - DarkCalendarDatePicker

struct DarkCalendarDatePicker: View {
    let title: String
    @Binding var date: Date

    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(theme.palette.textPrimary)

            DatePicker(
                "",
                selection: $date,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(theme.palette.primaryOrange)
            .environment(\.colorScheme, .dark)
        }
        .padding(12)
        .background(theme.palette.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.palette.fieldBorder, lineWidth: 1)
        )
        .cornerRadius(12)
    }
}
