import SwiftUI

// MARK: - ChatView

struct ChatView: View {

    @EnvironmentObject private var theme: StudIATaskTheme
    @State private var chatService    = ChatService()
    @State private var inputText      = ""
    @State private var showClearAlert = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            theme.palette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Context strip (only when not chatting)
                if chatService.messages.isEmpty {
                    contextStrip
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Messages / welcome
                messagesPane
                    .animation(.easeInOut(duration: 0.25), value: chatService.messages.isEmpty)

                // Suggestion chips — only in empty state
                if chatService.messages.isEmpty && !inputFocused {
                    suggestionRow
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Input bar
                inputBar
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { navBar }
        .toolbarBackground(theme.palette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .alert("Esborrar conversa?", isPresented: $showClearAlert) {
            Button("Esborrar", role: .destructive) { chatService.clearConversation() }
            Button("Cancel·lar", role: .cancel) {}
        } message: {
            Text("Tota la conversa s'eliminarà.")
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var navBar: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            HStack(spacing: 8) {
                AIAvatar(size: 28).environmentObject(theme)
                Text("StudIA")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            if !chatService.messages.isEmpty {
                Button { showClearAlert = true } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }
        }
    }

    // MARK: - Context strip

    private var contextStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                contextPills
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(theme.palette.cardBackground.opacity(0.6))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(theme.palette.fieldBorder.opacity(0.5))
                .frame(height: 0.5)
        }
    }

    @ViewBuilder
    private var contextPills: some View {
        let todaySessions   = (try? StudySessionRepository.shared.fetchForDay(Date())) ?? []
        let completedToday  = todaySessions.filter { $0.isCompleted }.count
        let upcomingExams   = ExamRepository.shared.fetchAll().filter {
            guard let d = $0.examDate else { return false }
            return d > Date() && Calendar.current.dateComponents([.day], from: Date(), to: d).day ?? 999 <= 7
        }
        let overdueTasks    = TaskRepository.shared.fetchAll().filter { t in
            guard let due = t.dueDate, !t.statusEnum.isCompleted else { return false }
            return due < Date()
        }

        if !todaySessions.isEmpty {
            ContextPill(
                icon: "calendar",
                label: "\(completedToday)/\(todaySessions.count) sessions avui",
                color: completedToday == todaySessions.count ? .green : theme.palette.primaryOrange
            )
            .environmentObject(theme)
        }

        if !upcomingExams.isEmpty {
            let next = upcomingExams.first!
            let days = Calendar.current.dateComponents([.day], from: Date(), to: next.examDate!).day ?? 0
            ContextPill(
                icon: "graduationcap.fill",
                label: "\(next.name ?? "Examen") en \(days)d",
                color: days <= 2 ? .red : .orange
            )
            .environmentObject(theme)
        }

        if !overdueTasks.isEmpty {
            ContextPill(
                icon: "exclamationmark.circle.fill",
                label: "\(overdueTasks.count) \(overdueTasks.count == 1 ? "tasca vençuda" : "tasques vençudes")",
                color: .red
            )
            .environmentObject(theme)
        }

        let activeTasks = TaskRepository.shared.fetchAll().filter { $0.isActive }
        if !activeTasks.isEmpty && overdueTasks.isEmpty {
            ContextPill(
                icon: "checklist",
                label: "\(activeTasks.count) tasques actives",
                color: theme.palette.primaryOrange
            )
            .environmentObject(theme)
        }
    }

    // MARK: - Messages pane

    private var messagesPane: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    if chatService.messages.isEmpty {
                        welcomeView
                            .padding(.top, 20)
                    } else {
                        ForEach(chatService.messages) { msg in
                            MessageBubble(message: msg)
                                .environmentObject(theme)
                                .id(msg.id)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                        if chatService.isProcessing {
                            TypingBubble()
                                .environmentObject(theme)
                                .id("typing")
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: chatService.messages.count)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: chatService.messages.count) { _, _ in
                withAnimation(.easeOut(duration: 0.3)) {
                    if chatService.isProcessing {
                        proxy.scrollTo("typing", anchor: .bottom)
                    } else if let last = chatService.messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
            .onChange(of: chatService.isProcessing) { _, processing in
                if processing {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Welcome view

    private var welcomeView: some View {
        VStack(spacing: 24) {
            // Animated avatar
            VStack(spacing: 10) {
                AIAvatar(size: 60).environmentObject(theme)
                    .shadow(color: theme.palette.primaryOrange.opacity(0.3), radius: 12)

                VStack(spacing: 4) {
                    Text(greetingText)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(theme.palette.textPrimary)
                    Text("Sóc StudIA, el teu assistent d'estudi")
                        .font(.subheadline)
                        .foregroundStyle(theme.palette.textSecondary)
                }
            }
            .padding(.top, 16)

            // Capabilities chips
            VStack(alignment: .leading, spacing: 10) {
                capabilityRow(icon: "calendar.badge.clock", text: "Consulta i gestiona el teu horari")
                capabilityRow(icon: "checklist",            text: "Crea i organitza tasques")
                capabilityRow(icon: "sparkles",             text: "Genera una planificació intel·ligent")
                capabilityRow(icon: "chart.bar.fill",       text: "Analitza el teu progrés")
            }
            .padding(.horizontal, 20)
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Bon dia! 👋"
        case 12..<19: return "Bona tarda! 👋"
        default:      return "Bona nit! 👋"
        }
    }

    @ViewBuilder
    private func capabilityRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(theme.palette.primaryOrange)
                .frame(width: 22)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
        }
    }

    // MARK: - Suggestion chips row

    private var suggestionRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(suggestions, id: \.text) { s in
                    SuggestionChip(suggestion: s) {
                        sendSuggestion(s.text)
                    }
                    .environmentObject(theme)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(theme.palette.background)
    }

    private var suggestions: [Suggestion] {
        var result: [Suggestion] = []

        let todaySessions = (try? StudySessionRepository.shared.fetchForDay(Date())) ?? []
        let overdueTasks  = TaskRepository.shared.fetchAll().filter { t in
            guard let due = t.dueDate, !t.statusEnum.isCompleted else { return false }
            return due < Date()
        }
        let upcomingExams = ExamRepository.shared.fetchAll().filter {
            ($0.examDate ?? .distantPast) > Date()
        }

        if !todaySessions.isEmpty {
            result.append(Suggestion(icon: "calendar",      text: "Quines sessions tinc avui?"))
        }
        if !overdueTasks.isEmpty {
            result.append(Suggestion(icon: "exclamationmark.circle", text: "Tinc tasques vençudes?"))
        }
        if !upcomingExams.isEmpty {
            result.append(Suggestion(icon: "graduationcap", text: "Quins exàmens tinc pròximament?"))
        }

        result.append(contentsOf: [
            Suggestion(icon: "sparkles",        text: "Genera una planificació d'estudi"),
            Suggestion(icon: "chart.bar",        text: "Quantes hores he estudiat?"),
            Suggestion(icon: "plus.circle",      text: "Afegeix una nova tasca"),
            Suggestion(icon: "checklist",        text: "Llista les tasques pendents"),
            Suggestion(icon: "calendar.badge.plus", text: "Afegeix un examen nou"),
        ])

        return Array(result.prefix(6))
    }

    private func sendSuggestion(_ text: String) {
        inputText = ""
        inputFocused = false
        Task { await chatService.sendMessage(text) }
    }

    // MARK: - Input bar

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Escriu un missatge...", text: $inputText, axis: .vertical)
                .lineLimit(1...4)
                .font(.body)
                .foregroundStyle(theme.palette.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(theme.palette.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(
                                    inputFocused
                                        ? theme.palette.primaryOrange.opacity(0.5)
                                        : theme.palette.fieldBorder,
                                    lineWidth: 1
                                )
                        )
                )
                .focused($inputFocused)
                .onSubmit { sendMessage() }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button(action: { inputFocused = false }) {
                            Image(systemName: "keyboard.chevron.compact.down")
                        }
                    }
                }

            Button(action: sendMessage) {
                Image(systemName: chatService.isProcessing ? "stop.circle.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        canSend ? theme.palette.primaryOrange : theme.palette.textSecondary.opacity(0.4)
                    )
                    .animation(.easeInOut(duration: 0.15), value: canSend)
            }
            .disabled(!canSend)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            theme.palette.background
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(theme.palette.fieldBorder.opacity(0.4))
                        .frame(height: 0.5)
                }
        )
    }

    private var canSend: Bool {
        !inputText.trimmingCharacters(in: .whitespaces).isEmpty && !chatService.isProcessing
    }

    private func sendMessage() {
        guard canSend else { return }
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        inputText = ""
        Task { await chatService.sendMessage(text) }
    }
}

// MARK: - AIAvatar

struct AIAvatar: View {
    let size: CGFloat
    @EnvironmentObject private var theme: StudIATaskTheme
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [theme.palette.primaryOrange, theme.palette.primaryOrange.opacity(0.7)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .scaleEffect(pulse ? 1.06 : 1.0)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulse)

            Image(systemName: "sparkles")
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(.white)
        }
        .onAppear { pulse = true }
    }
}

// MARK: - MessageBubble

struct MessageBubble: View {
    let message: ChatMessage
    @EnvironmentObject private var theme: StudIATaskTheme
    @State private var showTime = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.role == .user {
                Spacer(minLength: 52)
            } else {
                AIAvatar(size: 26).environmentObject(theme)
            }

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                bubbleContent
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) { showTime.toggle() }
                    }

                if showTime {
                    Text(message.timestamp, style: .time)
                        .font(.system(size: 10))
                        .foregroundStyle(theme.palette.textSecondary.opacity(0.6))
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }

            if message.role == .assistant {
                Spacer(minLength: 52)
            }
        }
    }

    @ViewBuilder
    private var bubbleContent: some View {
        let isUser = message.role == .user

        Group {
            if let attributed = try? AttributedString(
                markdown: message.content,
                options: AttributedString.MarkdownParsingOptions(
                    interpretedSyntax: .inlineOnlyPreservingWhitespace
                )
            ) {
                Text(attributed)
                    .font(.body)
            } else {
                Text(message.content)
                    .font(.body)
            }
        }
        .foregroundStyle(isUser ? Color.white : theme.palette.textPrimary)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isUser
                      ? theme.palette.primaryOrange
                      : theme.palette.cardBackground
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(
                            isUser ? Color.clear : theme.palette.fieldBorder,
                            lineWidth: 1
                        )
                )
        )
        .shadow(
            color: (isUser ? theme.palette.primaryOrange : Color.black).opacity(0.08),
            radius: 4, y: 2
        )
    }
}

// MARK: - TypingBubble

struct TypingBubble: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @State private var phase = 0

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            AIAvatar(size: 26).environmentObject(theme)

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(theme.palette.textSecondary.opacity(0.5))
                        .frame(width: 7, height: 7)
                        .scaleEffect(phase == i ? 1.4 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.4)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.15),
                            value: phase
                        )
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(theme.palette.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(theme.palette.fieldBorder, lineWidth: 1)
                    )
            )

            Spacer(minLength: 52)
        }
        .onAppear {
            withAnimation { phase = 1 }
        }
    }
}

// MARK: - ContextPill

private struct ContextPill: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(label)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(color.opacity(0.1))
                .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 1))
        )
    }
}

// MARK: - SuggestionChip

private struct SuggestionChip: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    let suggestion: Suggestion
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: suggestion.icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(theme.palette.primaryOrange)
                Text(suggestion.text)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(theme.palette.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(theme.palette.cardBackground)
                    .overlay(Capsule().stroke(theme.palette.fieldBorder, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Suggestion model

struct Suggestion {
    let icon: String
    let text: String
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ChatView()
            .environmentObject(StudIATaskTheme.shared)
            .environmentObject(LanguageStore())
    }
}
