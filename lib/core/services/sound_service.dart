import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService._();
  static final instance = SoundService._();

  final _player = AudioPlayer();

  /// Plays the bundled chime for a countdown ending. 'default' (or null)
  /// intentionally plays nothing here — it relies on the countdown
  /// notification's own system sound instead.
  Future<void> playCountdownEndSound(String? sound) async {
    if (sound != 'gong') return;
    try {
      await _player.play(AssetSource('sounds/gong.wav'));
    } catch (_) {
      // Non-fatal — the countdown's own notification sound still fires.
    }
  }
}
