import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/countdown_model.dart';
import '../../../core/providers/countdown_provider.dart';
import '../../../shared/theme/countdown_customization.dart';

/// Bottom sheet for a countdown's Pro customization: theme color, ending
/// sound, ending animation, and background photo. Only shown to the
/// owner (only they can write to the countdown row).
class CountdownCustomizeSheet extends ConsumerStatefulWidget {
  final Countdown countdown;

  const CountdownCustomizeSheet({super.key, required this.countdown});

  @override
  ConsumerState<CountdownCustomizeSheet> createState() =>
      _CountdownCustomizeSheetState();
}

class _CountdownCustomizeSheetState
    extends ConsumerState<CountdownCustomizeSheet> {
  late String _themeColor = widget.countdown.themeColor ?? '';
  late String _endSound = widget.countdown.endSound ?? 'default';
  late String _endAnimation = widget.countdown.endAnimation ?? 'confetti';
  // null = leave the stored photo unchanged, '' = clear it, else a new
  // data: URI to save.
  String? _photoData;
  bool _busy = false;

  bool get _hasPhoto =>
      _photoData != null ? _photoData!.isNotEmpty : (widget.countdown.photoData?.isNotEmpty ?? false);

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        // Resized client-side before it's ever stored, to keep the row small.
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() => _photoData = 'data:image/jpeg;base64,${base64Encode(bytes)}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't open photo library")),
        );
      }
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final repo = ref.read(countdownRepositoryProvider);
      await repo.updateCountdownCustomization(
        widget.countdown.id,
        themeColor: _themeColor,
        endSound: _endSound == 'default' ? '' : _endSound,
        endAnimation: _endAnimation,
        photoData: _photoData,
      );
      ref.invalidate(countdownByIdProvider(widget.countdown.id));
      ref.invalidate(myCountdownsProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Customize',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: color),
            ),
            const SizedBox(height: 20),
            Text('THEME COLOR',
                style: TextStyle(fontSize: 11, letterSpacing: 2, color: color.withOpacity(0.4))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _Swatch(
                  color: color.withOpacity(0.5),
                  selected: _themeColor.isEmpty,
                  onTap: () => setState(() => _themeColor = ''),
                ),
                for (final entry in kCountdownThemeColors.entries)
                  _Swatch(
                    color: entry.value,
                    selected: _themeColor == entry.key,
                    onTap: () => setState(() => _themeColor = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('ENDING SOUND',
                style: TextStyle(fontSize: 11, letterSpacing: 2, color: color.withOpacity(0.4))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in kCountdownEndSounds.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _endSound == entry.key,
                    onSelected: (_) => setState(() => _endSound = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('ENDING ANIMATION',
                style: TextStyle(fontSize: 11, letterSpacing: 2, color: color.withOpacity(0.4))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in kCountdownEndAnimations.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _endAnimation == entry.key,
                    onSelected: (_) => setState(() => _endAnimation = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('BACKGROUND PHOTO',
                style: TextStyle(fontSize: 11, letterSpacing: 2, color: color.withOpacity(0.4))),
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: Text(_hasPhoto ? 'Change Photo' : 'Choose Photo'),
                ),
                if (_hasPhoto) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => setState(() => _photoData = ''),
                    child: const Text('Remove'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({required this.color, required this.selected, required this.onTap});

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
      ),
    );
  }
}
