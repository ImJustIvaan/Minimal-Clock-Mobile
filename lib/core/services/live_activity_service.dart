import 'dart:io';
import 'package:flutter/services.dart';

/// Bridges the running Timer's state to a native iOS Live Activity, which
/// shows it on the Lock Screen and — on Dynamic Island hardware — as the
/// pill at the top of the screen, while the app is backgrounded. Native side
/// lives in ios/Runner/LiveActivityManager.swift (start/pause/resume/end)
/// and ios/MinimalClockWidget/TimerLiveActivity.swift (the rendered UI).
/// No-op on every platform except iOS.
class LiveActivityService {
  LiveActivityService._();
  static final instance = LiveActivityService._();

  static const _channel =
      MethodChannel('com.imjustivaan.mimclock/live_activity');

  Future<void> start({
    required String title,
    required DateTime endDate,
    required Duration total,
  }) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod('start', {
        'title': title,
        'endEpochSeconds': endDate.millisecondsSinceEpoch / 1000,
        'totalSeconds': total.inSeconds.toDouble(),
      });
    } catch (_) {
      // Live Activities can be disabled by the user, unsupported on this iOS
      // version, or over budget — the timer still runs fine without one.
    }
  }

  Future<void> pause({required Duration remaining}) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod('pause', {
        'remainingSeconds': remaining.inSeconds.toDouble(),
      });
    } catch (_) {}
  }

  Future<void> resume({required DateTime endDate}) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod('resume', {
        'endEpochSeconds': endDate.millisecondsSinceEpoch / 1000,
      });
    } catch (_) {}
  }

  Future<void> end() async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod('end');
    } catch (_) {}
  }
}
