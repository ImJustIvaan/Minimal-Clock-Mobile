import 'package:flutter/material.dart';

/// Pro-only named color presets for the clock/timer/stopwatch display,
/// applied on top of the existing light/dark mode toggle. Matches the web
/// app's 5 presets.
const Map<String, Color> kAccentPresets = {
  'Sunset': Color(0xFFFF7A59),
  'Ocean': Color(0xFF3AA6FF),
  'Forest': Color(0xFF3E8E5A),
  'Berry': Color(0xFFB4428D),
  'Graphite': Color(0xFF6B7280),
};

/// The color the clock/timer/stopwatch digits should use: the chosen accent
/// preset when one is set and the user is Pro, otherwise the theme's normal
/// onSurface color.
Color resolveAccentColor(
  BuildContext context, {
  required String preset,
  required bool isPro,
}) {
  final fallback = Theme.of(context).colorScheme.onSurface;
  if (!isPro || preset.isEmpty) return fallback;
  return kAccentPresets[preset] ?? fallback;
}
