import ActivityKit
import SwiftUI
import WidgetKit

@available(iOS 16.1, *)
struct TimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivityAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(Color.black.opacity(0.85))
                .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "timer")
                        .foregroundColor(.white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TimeText(context: context)
                        .font(.title2.monospacedDigit())
                        .foregroundColor(.white)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.attributes.title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundColor(.white)
            } compactTrailing: {
                TimeText(context: context)
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.white)
                    .frame(width: 44)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundColor(.white)
            }
        }
    }
}

@available(iOS 16.1, *)
private struct LockScreenView: View {
    let context: ActivityViewContext<TimerActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "timer")
                .font(.title2)
                .foregroundColor(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.attributes.title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                TimeText(context: context)
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding(16)
    }
}

/// Renders live-ticking Text(timerInterval:) while running (no per-second
/// pushes needed from the app) or a frozen formatted string while paused.
@available(iOS 16.1, *)
private struct TimeText: View {
    let context: ActivityViewContext<TimerActivityAttributes>

    var body: some View {
        if context.state.isPaused {
            Text(formatted(context.state.pausedRemaining))
        } else {
            Text(timerInterval: Date()...context.state.endDate, countsDown: true)
        }
    }

    private func formatted(_ seconds: Double) -> String {
        let s = max(0, Int(seconds))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}
