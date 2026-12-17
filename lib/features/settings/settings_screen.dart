import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/settings_model.dart';
import '../../core/providers/entitlement_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/purchase_service.dart';
import '../../shared/theme/accent_theme.dart';
import 'font_picker_screen.dart';
import 'paywall_screen.dart';
import 'timezone_picker_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    return settingsAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (settings) => _SettingsBody(settings: settings),
    );
  }
}

class _SettingsBody extends ConsumerWidget {
  final AppSettings settings;
  const _SettingsBody({required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(settingsProvider.notifier);
    final color = Theme.of(context).colorScheme.onSurface;
    final isPro = ref.watch(isProProvider);

    void update(AppSettings s) => notifier.save(s);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                child: Text(
                  'SETTINGS',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 4,
                    color: color.withOpacity(0.35),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                _Section(label: 'MINIMAL CLOCK PRO', children: [
                  _ProRow(isPro: isPro),
                ]),
                _Section(label: 'APPEARANCE', children: [
                  _SegmentedRow(
                    label: 'Theme',
                    value: settings.themeMode,
                    options: const {
                      ThemeMode.light: 'Light',
                      ThemeMode.dark: 'Dark',
                      ThemeMode.system: 'Auto',
                    },
                    onChanged: (v) => update(settings.copyWith(themeMode: v)),
                  ),
                ]),
                _Section(label: 'CLOCK', children: [
                  _TimezoneRow(
                    value: settings.selectedTimezone,
                    onChanged: (v) => update(settings.copyWith(selectedTimezone: v)),
                  ),
                  _FontRow(
                    value: settings.clockFontFamily,
                    onChanged: (v) => update(settings.copyWith(clockFontFamily: v)),
                  ),
                  _SwitchRow(
                    label: '24-hour format',
                    value: settings.use24Hour,
                    onChanged: (v) => update(settings.copyWith(use24Hour: v)),
                  ),
                  _SwitchRow(
                    label: 'Show seconds',
                    value: settings.showSeconds,
                    onChanged: (v) => update(settings.copyWith(showSeconds: v)),
                  ),
                  _SwitchRow(
                    label: 'Show date',
                    value: settings.showDate,
                    onChanged: (v) => update(settings.copyWith(showDate: v)),
                  ),
                  _SwitchRow(
                    label: 'Show weekday',
                    value: settings.showWeekday,
                    onChanged: (v) => update(settings.copyWith(showWeekday: v)),
                  ),
                  _SliderRow(
                    label: 'Clock size',
                    value: settings.clockFontSize,
                    min: 48,
                    max: 120,
                    onChanged: (v) => update(settings.copyWith(clockFontSize: v)),
                  ),
                  _ThemePresetRow(
                    value: settings.clockThemePreset,
                    isPro: isPro,
                    onChanged: (v) => update(settings.copyWith(clockThemePreset: v)),
                    onLockedTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PaywallScreen()),
                    ),
                  ),
                ]),
                _Section(label: 'DISPLAY', children: [
                  _SwitchRow(
                    label: 'Keep screen awake',
                    value: settings.keepScreenAwake,
                    onChanged: (v) => update(settings.copyWith(keepScreenAwake: v)),
                  ),
                ]),
                _Section(label: 'NOTIFICATIONS', children: [
                  _ProGatedSwitchRow(
                    label: 'Hourly Notifier',
                    value: settings.hourlyNotifier,
                    isPro: isPro,
                    onChanged: (v) => update(settings.copyWith(hourlyNotifier: v)),
                    onLockedTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PaywallScreen()),
                    ),
                  ),
                  if (isPro && settings.hourlyNotifier) ...[
                    _TextEditRow(
                      label: 'Message',
                      value: settings.hourlyNotifierMessage,
                      onChanged: (v) => update(settings.copyWith(
                        hourlyNotifierMessage: v.isEmpty
                            ? "It's the top of the hour."
                            : v,
                      )),
                    ),
                    _SegmentedRow<String>(
                      label: 'Sound',
                      value: settings.hourlyNotifierSound,
                      options: const {'gong': 'Gong', 'default': 'Default'},
                      onChanged: (v) => update(settings.copyWith(hourlyNotifierSound: v)),
                    ),
                  ],
                ]),
                const _Section(label: 'SUPPORT THE DEV', children: [_TipJarRow()]),
                if (kDebugMode)
                  _Section(label: 'DEBUG', children: [
                    _SwitchRow(
                      label: 'Pro (test)',
                      value: settings.proTestOverride,
                      onChanged: (v) => update(settings.copyWith(proTestOverride: v)),
                    ),
                  ]),
                _Section(label: 'CREDITS', children: const [
                  _LinkRow(
                    label: 'Made By @ImJustIvaan (a.k.a Ivaan S)',
                    url: 'https://ivaan.cc',
                  ),
                  _LinkRow(
                    label: 'Visit the Minimal Clock website',
                    url: 'https://clock.gominimal.app',
                  ),
                ]),
                const SizedBox(height: 48),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _Section({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3,
              color: color.withOpacity(0.28),
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ProRow extends StatelessWidget {
  final bool isPro;

  const _ProRow({required this.isPro});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: isPro
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              isPro ? Icons.workspace_premium : Icons.workspace_premium_outlined,
              size: 18,
              color: color.withOpacity(isPro ? 0.9 : 0.5),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isPro ? 'You have Pro' : 'Unlock Pro',
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
            ),
            if (!isPro) Icon(Icons.chevron_right, color: color.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }
}

class _TipJarRow extends StatefulWidget {
  const _TipJarRow();

  @override
  State<_TipJarRow> createState() => _TipJarRowState();
}

class _TipJarRowState extends State<_TipJarRow> {
  List<ProductDetails> _products = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await PurchaseService.instance.queryProducts();
      final tips = response.productDetails
          .where((p) => kTipProductIds.contains(p.id))
          .toList()
        ..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
      if (mounted) setState(() => _products = tips);
    } catch (_) {
      // Leave the list empty — the row just won't offer tip buttons.
    }
  }

  Future<void> _buy(ProductDetails product) async {
    setState(() => _busy = true);
    try {
      await PurchaseService.instance.buyTip(product);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thank you for the support!')),
        );
      }
    } catch (_) {
      // No-op — the store's own UI already surfaces purchase failures.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    if (_products.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final product in _products)
            OutlinedButton(
              onPressed: _busy ? null : () => _buy(product),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color.withOpacity(0.2)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(product.price, style: TextStyle(color: color)),
            ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final String label;
  final String url;

  const _LinkRow({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
            ),
            Icon(Icons.open_in_new, size: 16, color: color.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }
}

class _TimezoneRow extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _TimezoneRow({required this.value, required this.onChanged});

  String _label(String id) => id.isEmpty ? 'Local' : id.replaceAll('_', ' ');

  Future<void> _openPicker(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => TimezonePickerScreen(selected: value)),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => _openPicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Timezone',
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: color.withOpacity(0.15)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _label(value),
                    style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.expand_more, size: 16, color: color.withOpacity(0.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontRow extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _FontRow({required this.value, required this.onChanged});

  Future<void> _openPicker(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => FontPickerScreen(selected: value)),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => _openPicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Clock Font',
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: color.withOpacity(0.15)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value.isEmpty ? 'Default' : value,
                    style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.expand_more, size: 16, color: color.withOpacity(0.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row whose Switch is disabled (and taps the row show the paywall)
/// when the feature is locked behind Pro.
class _ProGatedSwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final bool isPro;
  final ValueChanged<bool> onChanged;
  final VoidCallback onLockedTap;

  const _ProGatedSwitchRow({
    required this.label,
    required this.value,
    required this.isPro,
    required this.onChanged,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: isPro ? null : onLockedTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
                  ),
                  if (!isPro) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.lock_outline, size: 14, color: color.withOpacity(0.4)),
                  ],
                ],
              ),
            ),
            Switch.adaptive(
              value: isPro && value,
              onChanged: isPro ? onChanged : null,
              activeColor: color,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pro-gated grid of named accent color swatches for the clock/timer/
/// stopwatch display.
class _ThemePresetRow extends StatelessWidget {
  final String value;
  final bool isPro;
  final ValueChanged<String> onChanged;
  final VoidCallback onLockedTap;

  const _ThemePresetRow({
    required this.value,
    required this.isPro,
    required this.onChanged,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Theme Color',
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
              if (!isPro) ...[
                const SizedBox(width: 8),
                Icon(Icons.lock_outline, size: 14, color: color.withOpacity(0.4)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _SwatchDot(
                color: color.withOpacity(0.5),
                selected: value.isEmpty,
                onTap: () => onChanged(''),
              ),
              for (final entry in kAccentPresets.entries)
                _SwatchDot(
                  color: entry.value,
                  selected: isPro && value == entry.key,
                  locked: !isPro,
                  onTap: isPro ? () => onChanged(entry.key) : onLockedTap,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwatchDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  const _SwatchDot({
    required this.color,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: ringColor, width: 2) : null,
        ),
        child: locked
            ? const Icon(Icons.lock, size: 14, color: Colors.white70)
            : null,
      ),
    );
  }
}

/// Free-text entry row that opens a small dialog to edit the value.
class _TextEditRow extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const _TextEditRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  Future<void> _edit(BuildContext context) async {
    final ctrl = TextEditingController(text: value);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 80),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => _edit(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
              ),
            ),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: color.withOpacity(0.5)),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.edit_outlined, size: 16, color: color.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
                ),
              ),
              Text(
                '${value.round()}',
                style: TextStyle(fontSize: 14, color: color.withOpacity(0.4)),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              thumbColor: color,
              activeTrackColor: color,
              inactiveTrackColor: color.withOpacity(0.12),
              overlayColor: color.withOpacity(0.08),
              trackHeight: 1.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedRow<T> extends StatelessWidget {
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  const _SegmentedRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w300),
            ),
          ),
          SegmentedButton<T>(
            segments: options.entries
                .map((e) => ButtonSegment(value: e.key, label: Text(e.value)))
                .toList(),
            selected: {value},
            onSelectionChanged: (s) => onChanged(s.first),
            style: ButtonStyle(
              textStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
