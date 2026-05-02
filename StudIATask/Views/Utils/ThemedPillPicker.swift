import SwiftUI

// MARK: - ThemedPillPicker

struct ThemedPillPicker<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let label: (Option) -> String
    var columns: Int = 0

    @Namespace private var namespace
    @EnvironmentObject private var theme: StudIATaskTheme

    var body: some View {
        Group {
            if columns > 0 {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns),
                    spacing: 4
                ) {
                    pillContent
                }
            } else {
                HStack(spacing: 0) {
                    pillContent
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private var pillContent: some View {
        ForEach(options, id: \.self) { option in
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    selection = option
                }
            } label: {
                Text(label(option))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(selection == option ? .white : theme.palette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if selection == option {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(theme.palette.primaryOrange)
                                .matchedGeometryEffect(id: "pill", in: namespace)
                        }
                    }
            }
            .buttonStyle(.plain)
        }
    }
}
