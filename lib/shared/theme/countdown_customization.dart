import 'package:flutter/material.dart';
import 'accent_theme.dart';

/// Pro-only per-countdown theme colors — reuses the same named presets as
/// the clock/timer/stopwatch accent theme for visual consistency.
const Map<String, Color> kCountdownThemeColors = kAccentPresets;

/// Pro-only ending sound choices for a countdown reaching zero. 'default'
/// (the platform's default notification/system sound) is also what free
/// countdowns always use.
const Map<String, String> kCountdownEndSounds = {
  'default': 'Default',
  'gong': 'Gong',
};

/// Ending animation choices. 'confetti' is the fixed default for free
/// countdowns; Pro countdowns can pick any of these.
const Map<String, String> kCountdownEndAnimations = {
  'confetti': 'Confetti',
  'fireworks': 'Fireworks',
  'pulse': 'Pulse',
  'none': 'None',
};
