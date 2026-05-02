import SwiftUI

// MARK: - ScheduleComparisonOverlay

/// Full de vidre inferior que es mostra després de generar un horari nou.
/// Compara el pla de sessions nou amb l'anterior.
struct ScheduleComparisonOverlay: View {
    @Binding var comparison: ScheduleComparison?
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore

    private var isPresented: Bool { comparison != nil }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            if let cmp = comparison {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }
                    .transition(.opacity)

                VStack(spacing: 0) {
                    dragHandle

                    headerRow
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        .padding(.bottom, 12)

                    Divider().opacity(0.4)

                    summaryRow(cmp: cmp)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)

                    if !cmp.subjectDiffs.isEmpty {
                        Divider().opacity(0.4)
                        subjectList(diffs: cmp.subjectDiffs)
                            .padding(.bottom, 4)
                    }

                    confirmButton
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 28)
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
                            ), lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.22), radius: 36, y: 14)
                .padding(.horizontal, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isPresented)
    }

    // MARK: - Seccions

    private var dragHandle: some View {
        Capsule()
            .fill(.secondary.opacity(0.45))
            .frame(width: 36, height: 4)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    private var headerRow: some View {
        HStack {
            Label {
                Text(languageStore.strings.schedule_generated_title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.palette.textPrimary)
            } icon: {
                Image(systemName: "sparkles")
                    .foregroundStyle(theme.palette.primaryOrange)
            }
            Spacer()
            Button(action: dismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.secondary)
                    .symbolRenderingMode(.hierarchical)
            }
        }
    }

    private func summaryRow(cmp: ScheduleComparison) -> some View {
        HStack(spacing: 12) {
            statCard(
                title: languageStore.strings.sessions_count_label,
                old: "\(cmp.oldSessionCount)",
                new: "\(cmp.newSessionCount)",
                delta: cmp.sessionsDelta,
                color: theme.palette.primaryOrange
            )
            statCard(
                title: languageStore.strings.hours_count_label,
                old: formatHours(cmp.oldTotalMinutes),
                new: formatHours(cmp.newTotalMinutes),
                delta: cmp.minutesDelta,
                color: .blue
            )
        }
    }

    private func statCard(title: String, old: String, new: String, delta: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.palette.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(new)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(theme.palette.textPrimary)
                deltaBadge(delta)
            }
            Text(languageStore.strings.previous_value(old))
                .font(.caption)
                .foregroundStyle(theme.palette.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(color.opacity(0.18), lineWidth: 1))
        )
    }

    @ViewBuilder
    private func deltaBadge(_ delta: Int) -> some View {
        if delta != 0 {
            let isPositive = delta > 0
            Text("\(isPositive ? "+" : "")\(delta)")
                .font(.caption.weight(.bold))
                .foregroundStyle(isPositive ? .green : .orange)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background((isPositive ? Color.green : Color.orange).opacity(0.15),
                             in: Capsule())
        }
    }

    @ViewBuilder
    private func subjectList(diffs: [ScheduleComparison.SubjectDiff]) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                ForEach(Array(diffs.enumerated()), id: \.element.id) { index, diff in
                    subjectRow(diff: diff)
                    if index < diffs.count - 1 {
                        Divider().padding(.leading, 20).opacity(0.4)
                    }
                }
            }
        }
        .frame(maxHeight: 200)
    }

    private func subjectRow(diff: ScheduleComparison.SubjectDiff) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: diff.colorHex))
                .frame(width: 10, height: 10)
                .padding(.leading, 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(diff.subjectName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.palette.textPrimary)
                Text(formatMinutesDelta(diff.minutesDelta))
                    .font(.caption)
                    .foregroundStyle(theme.palette.textSecondary)
            }

            Spacer()

            sessionsDeltaText(diff.sessionsDelta)
                .padding(.trailing, 20)
        }
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private func sessionsDeltaText(_ delta: Int) -> some View {
        let isPositive = delta > 0
        let text = delta == 0 ? "=" : (isPositive ? "+\(delta)" : "\(delta)")
        let color: Color = delta == 0 ? theme.palette.textSecondary : (isPositive ? .green : .orange)
        // "sess." és l'abreviació de sessions, comú a tots els idiomes
        Text(text + " sess.")
            .font(.caption.weight(.bold))
            .foregroundStyle(color)
    }

    private var confirmButton: some View {
        Button(action: dismiss) {
            Text(languageStore.strings.ok)
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(theme.palette.primaryOrange)
                .foregroundStyle(.white)
                .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Privat

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            comparison = nil
        }
    }

    private func formatHours(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private func formatMinutesDelta(_ delta: Int) -> String {
        let abs = Swift.abs(delta)
        let h = abs / 60
        let m = abs % 60
        let timeStr = h > 0 ? (m > 0 ? "\(h)h \(m)min" : "\(h)h") : "\(m)min"
        return delta >= 0 ? "+\(timeStr)" : "-\(timeStr)"
    }
}
