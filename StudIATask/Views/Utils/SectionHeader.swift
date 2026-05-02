import SwiftUI

// MARK: - SectionHeader

struct SectionHeader: View {
    let title: String
    @EnvironmentObject private var theme: StudIATaskTheme

    // MARK: - Body

    var body: some View {
        Text(title)
            .font(.title3.weight(.bold))
            .foregroundColor(theme.palette.darkBrown)
    }
}
