import ActivityKit
import WidgetKit
import SwiftUI

struct StudIATaskWidgetsAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var emoji: String
    }

    var name: String
}

struct StudIATaskWidgetsLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: StudIATaskWidgetsAttributes.self) { context in
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension StudIATaskWidgetsAttributes {
    fileprivate static var preview: StudIATaskWidgetsAttributes {
        StudIATaskWidgetsAttributes(name: "World")
    }
}

extension StudIATaskWidgetsAttributes.ContentState {
    fileprivate static var smiley: StudIATaskWidgetsAttributes.ContentState {
        StudIATaskWidgetsAttributes.ContentState(emoji: "😀")
    }

    fileprivate static var starEyes: StudIATaskWidgetsAttributes.ContentState {
        StudIATaskWidgetsAttributes.ContentState(emoji: "🤩")
    }
}

#Preview("Notification", as: .content, using: StudIATaskWidgetsAttributes.preview) {
    StudIATaskWidgetsLiveActivity()
} contentStates: {
    StudIATaskWidgetsAttributes.ContentState.smiley
    StudIATaskWidgetsAttributes.ContentState.starEyes
}
