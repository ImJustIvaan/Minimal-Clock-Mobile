import Flutter
import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

/// Bridges the Flutter Timer's state to a Live Activity, so a running timer
/// keeps showing on the Lock Screen and in the Dynamic Island while the app
/// is backgrounded. TimerNotifier (lib/core/providers/timer_provider.dart)
/// calls through this channel on start/pause/resume/reset/finish via
/// lib/core/services/live_activity_service.dart.
final class LiveActivityManager {
    static let shared = LiveActivityManager()

    // Stored as Any so this class itself needs no @available annotation —
    // Activity<T> is only available iOS 16.2+ (the ActivityContent-based
    // request/update/end APIs used below), but the class has to exist
    // (and its method channel has to register) on every iOS version this
    // app supports.
    private var activity: Any?

    func register(messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: "com.imjustivaan.mimclock/live_activity",
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.2, *) else {
            result(nil) // Older iOS: silently no-op, the timer still works without one.
            return
        }
        switch call.method {
        case "start":
            guard
                let args = call.arguments as? [String: Any],
                let title = args["title"] as? String,
                let endEpochSeconds = args["endEpochSeconds"] as? Double,
                let totalSeconds = args["totalSeconds"] as? Double
            else {
                result(FlutterError(code: "BAD_ARGS", message: "Missing arguments", details: nil))
                return
            }
            start(title: title, endDate: Date(timeIntervalSince1970: endEpochSeconds), totalSeconds: totalSeconds)
            result(nil)
        case "pause":
            guard
                let args = call.arguments as? [String: Any],
                let remaining = args["remainingSeconds"] as? Double
            else {
                result(FlutterError(code: "BAD_ARGS", message: "Missing arguments", details: nil))
                return
            }
            pause(remaining: remaining)
            result(nil)
        case "resume":
            guard
                let args = call.arguments as? [String: Any],
                let endEpochSeconds = args["endEpochSeconds"] as? Double
            else {
                result(FlutterError(code: "BAD_ARGS", message: "Missing arguments", details: nil))
                return
            }
            resume(endDate: Date(timeIntervalSince1970: endEpochSeconds))
            result(nil)
        case "end":
            end()
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
        #else
        result(nil)
        #endif
    }

    #if canImport(ActivityKit)
    @available(iOS 16.2, *)
    private func start(title: String, endDate: Date, totalSeconds: Double) {
        end() // Replace any existing activity rather than stacking a second one.
        let attributes = TimerActivityAttributes(title: title)
        let state = TimerActivityAttributes.ContentState(
            endDate: endDate, totalSeconds: totalSeconds, isPaused: false, pausedRemaining: 0
        )
        do {
            activity = try Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil))
        } catch {
            // Live Activities can be disabled by the user in Settings, or the
            // app could be over its concurrent-activity budget — non-fatal.
        }
    }

    @available(iOS 16.2, *)
    private func pause(remaining: Double) {
        guard let activity = activity as? Activity<TimerActivityAttributes> else { return }
        let state = TimerActivityAttributes.ContentState(
            endDate: activity.content.state.endDate,
            totalSeconds: activity.content.state.totalSeconds,
            isPaused: true,
            pausedRemaining: remaining
        )
        Task { await activity.update(.init(state: state, staleDate: nil)) }
    }

    @available(iOS 16.2, *)
    private func resume(endDate: Date) {
        guard let activity = activity as? Activity<TimerActivityAttributes> else { return }
        let state = TimerActivityAttributes.ContentState(
            endDate: endDate,
            totalSeconds: activity.content.state.totalSeconds,
            isPaused: false,
            pausedRemaining: 0
        )
        Task { await activity.update(.init(state: state, staleDate: nil)) }
    }

    @available(iOS 16.2, *)
    private func end() {
        guard let activity = activity as? Activity<TimerActivityAttributes> else { return }
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
        self.activity = nil
    }
    #endif
}
