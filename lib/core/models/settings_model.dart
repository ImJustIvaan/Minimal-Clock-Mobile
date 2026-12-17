import 'package:flutter/material.dart';

class AppSettings {
  final ThemeMode themeMode;
  final bool use24Hour;
  final bool showSeconds;
  final bool showDate;
  final bool showWeekday;
  final double clockFontSize;
  final bool keepScreenAwake;
  final bool hourlyNotifier;
  final String selectedTimezone;
  final String clockFontFamily;
  final List<String> worldClocks;
  // Local-only Pro test flag — not reachable in release builds. Replaced by
  // (or combined with) real subscription status once payments are wired up;
  // see entitlementProvider / isProProvider.
  final bool proTestOverride;
  // A kAccentPresets key (Sunset/Ocean/Forest/Berry/Graphite), or '' for the
  // default theme color. Pro-only.
  final String clockThemePreset;
  final String hourlyNotifierMessage;
  // A kHourlyNotifierSounds key. Pro-only.
  final String hourlyNotifierSound;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.use24Hour = false,
    this.showSeconds = true,
    this.showDate = true,
    this.showWeekday = true,
    this.clockFontSize = 72,
    this.keepScreenAwake = false,
    this.hourlyNotifier = false,
    this.selectedTimezone = '',
    this.clockFontFamily = '',
    this.worldClocks = const [],
    this.proTestOverride = false,
    this.clockThemePreset = '',
    this.hourlyNotifierMessage = "It's the top of the hour.",
    this.hourlyNotifierSound = 'gong',
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? use24Hour,
    bool? showSeconds,
    bool? showDate,
    bool? showWeekday,
    double? clockFontSize,
    bool? keepScreenAwake,
    bool? hourlyNotifier,
    String? selectedTimezone,
    String? clockFontFamily,
    List<String>? worldClocks,
    bool? proTestOverride,
    String? clockThemePreset,
    String? hourlyNotifierMessage,
    String? hourlyNotifierSound,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      use24Hour: use24Hour ?? this.use24Hour,
      showSeconds: showSeconds ?? this.showSeconds,
      showDate: showDate ?? this.showDate,
      showWeekday: showWeekday ?? this.showWeekday,
      clockFontSize: clockFontSize ?? this.clockFontSize,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      hourlyNotifier: hourlyNotifier ?? this.hourlyNotifier,
      selectedTimezone: selectedTimezone ?? this.selectedTimezone,
      clockFontFamily: clockFontFamily ?? this.clockFontFamily,
      worldClocks: worldClocks ?? this.worldClocks,
      proTestOverride: proTestOverride ?? this.proTestOverride,
      clockThemePreset: clockThemePreset ?? this.clockThemePreset,
      hourlyNotifierMessage: hourlyNotifierMessage ?? this.hourlyNotifierMessage,
      hourlyNotifierSound: hourlyNotifierSound ?? this.hourlyNotifierSound,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.index,
        'use24Hour': use24Hour,
        'showSeconds': showSeconds,
        'showDate': showDate,
        'showWeekday': showWeekday,
        'clockFontSize': clockFontSize,
        'keepScreenAwake': keepScreenAwake,
        'hourlyNotifier': hourlyNotifier,
        'selectedTimezone': selectedTimezone,
        'clockFontFamily': clockFontFamily,
        'worldClocks': worldClocks,
        'proTestOverride': proTestOverride,
        'clockThemePreset': clockThemePreset,
        'hourlyNotifierMessage': hourlyNotifierMessage,
        'hourlyNotifierSound': hourlyNotifierSound,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
        use24Hour: json['use24Hour'] as bool? ?? false,
        showSeconds: json['showSeconds'] as bool? ?? true,
        showDate: json['showDate'] as bool? ?? true,
        showWeekday: json['showWeekday'] as bool? ?? true,
        clockFontSize: (json['clockFontSize'] as num?)?.toDouble() ?? 72,
        keepScreenAwake: json['keepScreenAwake'] as bool? ?? false,
        hourlyNotifier: json['hourlyNotifier'] as bool? ?? false,
        selectedTimezone: json['selectedTimezone'] as String? ?? '',
        clockFontFamily: json['clockFontFamily'] as String? ?? '',
        worldClocks: (json['worldClocks'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        proTestOverride: json['proTestOverride'] as bool? ?? false,
        clockThemePreset: json['clockThemePreset'] as String? ?? '',
        hourlyNotifierMessage: json['hourlyNotifierMessage'] as String? ??
            "It's the top of the hour.",
        hourlyNotifierSound: json['hourlyNotifierSound'] as String? ?? 'gong',
      );
}
