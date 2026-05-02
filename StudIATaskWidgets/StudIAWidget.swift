import WidgetKit
import SwiftUI

struct StudIAWidgetEntry: TimelineEntry {
    let date: Date
    let sessionsTodayCount: Int
    let sessionsDoneCount: Int
    let streak: Int
    let nextExamName: String?
    let nextExamDays: Int?
}

struct StudIAWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> StudIAWidgetEntry {
        StudIAWidgetEntry(date: Date(), sessionsTodayCount: 3, sessionsDoneCount: 1, streak: 5, nextExamName: "Matemàtiques", nextExamDays: 3)
    }
    func getSnapshot(in context: Context, completion: @escaping (StudIAWidgetEntry) -> Void) {
        completion(readEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<StudIAWidgetEntry>) -> Void) {
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [readEntry()], policy: .after(next)))
    }
    private func readEntry() -> StudIAWidgetEntry {
        let d = UserDefaults(suiteName: "group.studiatask.shared") ?? .standard
        return StudIAWidgetEntry(
            date: Date(),
            sessionsTodayCount: d.integer(forKey: "widget_sessions_today"),
            sessionsDoneCount: d.integer(forKey: "widget_sessions_done"),
            streak: d.integer(forKey: "widget_streak"),
            nextExamName: d.string(forKey: "widget_next_exam_name"),
            nextExamDays: d.object(forKey: "widget_next_exam_days") as? Int
        )
    }
}

struct StudIAWidgetView: View {
    let entry: StudIAWidgetEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("StudIA")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text("🔥 \(entry.streak) dies")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondary.opacity(0.25))
                        .frame(height: 8)
                    let ratio: CGFloat = entry.sessionsTodayCount > 0
                        ? CGFloat(entry.sessionsDoneCount) / CGFloat(entry.sessionsTodayCount)
                        : 0
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color("AccentColor"))
                        .frame(width: geo.size.width * ratio, height: 8)
                }
            }
            .frame(height: 8)
            Text("Avui: \(entry.sessionsDoneCount)/\(entry.sessionsTodayCount) sessions")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            if let examName = entry.nextExamName, let days = entry.nextExamDays {
                Text("\(examName) · \(days)d")
                    .font(.caption)
                    .fontWeight(.medium)
            } else {
                Text("Cap examen proper")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct StudIAWidget: Widget {
    let kind = "StudIAWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StudIAWidgetProvider()) { entry in
            StudIAWidgetView(entry: entry)
        }
        .configurationDisplayName("StudIA")
        .description("Sessions d'avui i proper examen.")
        .supportedFamilies([.systemMedium])
    }
}
