import WidgetKit
import SwiftUI
import ActivityKit

// MARK: - Punt d'entrada

@available(iOS 16.2, *)
struct PomodoroLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroActivityAttributes.self) { context in
            PomodoroLockScreenView(context: context)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ExpandedLeadingView(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ExpandedTrailingView(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ExpandedBottomView(context: context)
                }
            } compactLeading: {
                Circle()
                    .fill(Color(hex: context.attributes.subjectColorHex))
                    .frame(width: 10, height: 10)
                    .padding(.leading, 4)
            } compactTrailing: {
                if context.state.phase != .complete {
                    Text(context.state.phaseEndDate, style: .timer)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .frame(maxWidth: 52)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.green)
                }
            } minimal: {
                ZStack {
                    Circle()
                        .stroke(Color(hex: context.attributes.subjectColorHex).opacity(0.3), lineWidth: 2)
                    if context.state.phase != .complete {
                        Text(context.state.phaseEndDate, style: .timer)
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                    } else {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.green)
                    }
                }
            }
        }
    }
}

// MARK: - Pantalla de bloqueig

@available(iOS 16.2, *)
private struct PomodoroLockScreenView: View {
    let context: ActivityViewContext<PomodoroActivityAttributes>

    private var accent: Color { Color(hex: context.attributes.subjectColorHex) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: context.state.phase.sfSymbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(accent)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(context.attributes.subjectName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Text(context.state.phase.label)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                if context.state.phase != .complete {
                    Text(context.state.phaseEndDate, style: .timer)
                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.green)
                }

                if context.state.totalPomodoros > 0 {
                    HStack(spacing: 4) {
                        ForEach(0..<context.state.totalPomodoros, id: \.self) { i in
                            Circle()
                                .fill(i < context.state.pomodorosCompleted
                                      ? accent : accent.opacity(0.25))
                                .frame(width: 6, height: 6)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Dynamic Island expandida

@available(iOS 16.2, *)
private struct ExpandedLeadingView: View {
    let context: ActivityViewContext<PomodoroActivityAttributes>

    private var accent: Color { Color(hex: context.attributes.subjectColorHex) }

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle().fill(accent.opacity(0.18)).frame(width: 38, height: 38)
                Image(systemName: context.state.phase.sfSymbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(context.attributes.subjectName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(context.state.phase.label)
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.65))
            }
        }
        .padding(.leading, 4)
    }
}

@available(iOS 16.2, *)
private struct ExpandedTrailingView: View {
    let context: ActivityViewContext<PomodoroActivityAttributes>

    private var accent: Color { Color(hex: context.attributes.subjectColorHex) }

    var body: some View {
        if context.state.phase != .complete {
            Text(context.state.phaseEndDate, style: .timer)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(.white)
                .padding(.trailing, 4)
        } else {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundStyle(.green)
                .padding(.trailing, 4)
        }
    }
}

@available(iOS 16.2, *)
private struct ExpandedBottomView: View {
    let context: ActivityViewContext<PomodoroActivityAttributes>

    private var accent: Color { Color(hex: context.attributes.subjectColorHex) }

    var body: some View {
        if context.state.totalPomodoros > 0 {
            HStack(spacing: 6) {
                ForEach(0..<context.state.totalPomodoros, id: \.self) { i in
                    Circle()
                        .fill(i < context.state.pomodorosCompleted
                              ? accent : accent.opacity(0.2))
                        .frame(width: 8, height: 8)
                }
                Spacer()
                Text("\(context.state.pomodorosCompleted)/\(context.state.totalPomodoros)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
    }
}

// MARK: - Color(hex:)

private extension Color {
    init(hex: String) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h.removeFirst() }
        var rgba: UInt64 = 0
        guard Scanner(string: h).scanHexInt64(&rgba) else { self = .orange; return }
        let r, g, b: Double
        switch h.count {
        case 3:
            r = Double((rgba & 0xF00) >> 8) / 15; g = Double((rgba & 0x0F0) >> 4) / 15
            b = Double(rgba & 0x00F) / 15
        case 6:
            r = Double((rgba & 0xFF0000) >> 16) / 255; g = Double((rgba & 0x00FF00) >> 8) / 255
            b = Double(rgba & 0x0000FF) / 255
        default:
            self = .orange; return
        }
        self.init(.sRGB, red: r, green: g, blue: b)
    }
}
