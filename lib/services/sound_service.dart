import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays Skyline's short sound cues, like the bell that rings when you finish
/// your step goal for the day.
class SoundService {
  final AudioPlayer _player = AudioPlayer();

  /// A warm bell "tong" to celebrate hitting the daily step goal.
  Future<void> playComplete() async {
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/complete.wav'), volume: 1.0);
    } catch (e) {
      // No audio support (e.g. web/desktop) — stay silent.
      debugPrint('Sound unavailable: $e');
    }
  }

  void dispose() => _player.dispose();
}
