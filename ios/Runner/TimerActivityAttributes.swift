import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Shared between the app (ios/Runner/LiveActivityManager.swift, which
/// starts/updates/ends the activity) and the widget extension
/// (ios/MinimalClockWidget/TimerLiveActivity.swift, which renders it) —
/// both targets need the exact same type to decode the same activity state.
@available(iOS 16.1, *)
struct TimerActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// Wall-clock time the timer finishes. Only meaningful while
        /// !isPaused — Text(timerInterval:) ticks live against this without
        /// needing per-second updates pushed from the app.
        var endDate: Date
        var totalSeconds: Double
        var isPaused: Bool
        /// Frozen remaining time to display while paused, since endDate has
        /// no meaning during a pause (nothing is counting down to it).
        var pausedRemaining: Double
    }

    var title: String
}
#endif
