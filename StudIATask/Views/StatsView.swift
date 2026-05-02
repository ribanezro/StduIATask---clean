import SwiftUI
import Charts

// MARK: - StatsView

struct StatsView: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    @EnvironmentObject private var languageStore: LanguageStore
    @StateObject private var vm = StatsViewModel()

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    summaryGrid
                    if !vm.hoursPerSubject.isEmpty { subjectHoursSection }
                    weeklySection
                    heatmapSection
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .background(theme.palette.background.ignoresSafeArea())
            .navigationTitle(languageStore.strings.tab_stats)
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear { vm.load() }
        .onReceive(NotificationCenter.default.publisher(for: .studySessionsDidChange)) { _ in
            vm.load()
        }
    }

    // MARK: - Seccions

    private var summaryGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatSummaryCard(
                value: vm.totalHoursStudied.asHoursString(),
                label: languageStore.strings.stats_total_hours,
                icon: "clock.fill",
                color: theme.palette.primaryOrange
            )
            StatSummaryCard(
                value: "\(vm.currentStreak)",
                label: languageStore.strings.days_in_a_row,
                icon: "flame.fill",
                color: .red
            )
            StatSummaryCard(
                value: "\(vm.completedTasksCount)",
                label: languageStore.strings.stats_tasks_done,
                icon: "checkmark.circle.fill",
                color: .green
            )
            StatSummaryCard(
                value: vm.averageGrade > 0 ? String(format: "%.1f", vm.averageGrade) : "—",
                label: languageStore.strings.stats_avg_grade,
                icon: "star.fill",
                color: .yellow
            )
        }
    }

    private var subjectHoursSection: some View {
        StatsCard(title: languageStore.strings.stats_hours_by_subject) {
            let maxHours = vm.hoursPerSubject.first?.hours ?? 1
            VStack(spacing: 10) {
                ForEach(vm.hoursPerSubject.prefix(6)) { item in
                    SubjectHoursRow(item: item, maxHours: maxHours)
                        .environmentObject(theme)
                }
            }
        }
    }

    private var weeklySection: some View {
        StatsCard(title: languageStore.strings.stats_weekly_activity) {
            if vm.weeklyHours.allSatisfy({ $0.hours == 0 }) {
                emptyDataView
            } else {
                Chart(vm.weeklyHours) { bar in
                    BarMark(
                        x: .value("Setmana", bar.shortLabel),
                        y: .value("Hores", bar.hours)
                    )
                    .foregroundStyle(theme.palette.primaryOrange.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(theme.palette.textSecondary)
                            .font(.system(size: 10))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisValueLabel()
                            .foregroundStyle(theme.palette.textSecondary)
                            .font(.system(size: 10))
                        AxisGridLine()
                            .foregroundStyle(theme.palette.fieldBorder)
                    }
                }
                .frame(height: 160)
            }
        }
    }

    private var heatmapSection: some View {
        StatsCard(title: languageStore.strings.stats_activity_calendar) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(0..<12, id: \.self) { col in
                        let index = col * 7
                        let date = index < vm.dailyActivity.count ? vm.dailyActivity[index].date : nil
                        Text(monthLabel(for: date, col: col))
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(theme.palette.textSecondary)
                            .frame(width: 20, height: 12, alignment: .leading)
                    }
                }

                HStack(alignment: .top, spacing: 3) {
                    ForEach(0..<12, id: \.self) { col in
                        VStack(spacing: 3) {
                            ForEach(0..<7, id: \.self) { row in
                                let index = col * 7 + row
                                let activity = index < vm.dailyActivity.count
                                    ? vm.dailyActivity[index] : nil
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(heatmapColor(for: activity))
                                    .frame(width: 20, height: 20)
                            }
                        }
                    }
                }

                HStack(spacing: 6) {
                    Text(languageStore.strings.stats_no_data)
                        .font(.system(size: 10))
                        .foregroundStyle(theme.palette.textSecondary)
                    HStack(spacing: 3) {
                        ForEach([0.0, 0.25, 0.5, 0.75, 1.0], id: \.self) { level in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(heatmapColor(intensity: level))
                                .frame(width: 12, height: 12)
                        }
                    }
                    Text(languageStore.strings.stats_total_hours)
                        .font(.system(size: 10))
                        .foregroundStyle(theme.palette.textSecondary)
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var emptyDataView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundStyle(theme.palette.textSecondary.opacity(0.4))
            Text(languageStore.strings.stats_no_data)
                .font(.subheadline)
                .foregroundStyle(theme.palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    // MARK: - Helpers

    private func heatmapColor(for activity: StatsViewModel.DayActivity?) -> Color {
        heatmapColor(intensity: activity?.intensity ?? 0)
    }

    private func heatmapColor(intensity: Double) -> Color {
        if intensity == 0 { return theme.palette.fieldBorder.opacity(0.6) }
        return theme.palette.primaryOrange.opacity(0.2 + intensity * 0.8)
    }

    private func monthLabel(for date: Date?, col: Int) -> String {
        guard let date else { return "" }
        // Only show month label at month boundary
        let cal = Calendar.current
        let day = cal.component(.day, from: date)
        if col == 0 || day <= 7 {
            let df = DateFormatter()
            df.dateFormat = "MMM"
            df.locale = Locale(identifier: languageStore.current == .en ? "en_US" : languageStore.current == .es ? "es_ES" : "ca_ES")
            return df.string(from: date).capitalized
        }
        return ""
    }
}

// MARK: - StatsCard

struct StatsCard<Content: View>: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.palette.textPrimary)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(theme.palette.fieldBorder, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
        )
    }
}

// MARK: - StatSummaryCard

struct StatSummaryCard: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(theme.palette.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(theme.palette.textSecondary)
                .lineLimit(2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.palette.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(color.opacity(0.2), lineWidth: 1.5)
                )
                .shadow(color: color.opacity(0.06), radius: 8, y: 3)
        )
    }
}

// MARK: - SubjectHoursRow

private struct SubjectHoursRow: View {
    @EnvironmentObject private var theme: StudIATaskTheme
    let item: StatsViewModel.SubjectHours
    let maxHours: Double

    private var accent: Color { Color(hex: item.colorHex) }
    private var fraction: Double { maxHours > 0 ? min(item.hours / maxHours, 1) : 0 }

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(accent)
                .frame(width: 10, height: 10)

            Text(item.subjectName)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(theme.palette.textPrimary)
                .lineLimit(1)
                .frame(minWidth: 80, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(theme.palette.fieldBorder)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(accent.opacity(0.85))
                        .frame(width: geo.size.width * fraction, height: 8)
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 20)

            Text(String(format: "%.1fh", item.hours))
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.palette.textSecondary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}

#Preview {
    StatsView()
        .environmentObject(StudIATaskTheme.shared)
        .environmentObject(LanguageStore())
}
