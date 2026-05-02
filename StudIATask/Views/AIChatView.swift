import SwiftUI

// MARK: - AIChatView

struct AIChatView: View {
    var body: some View {
        ChatView()
    }
}

#Preview("AI Chat - Default") {
    NavigationStack {
        AIChatView()
    }
}

#Preview("AI Chat - Dark Mode") {
    NavigationStack {
        AIChatView()
    }
    .environment(\.colorScheme, .dark)
}
