import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sound feedback service — plays haptic + short audio cues for recording events.
///
/// On mobile we use system haptic feedback as primary cue, complemented by
/// optional audio. This avoids needing bundled WAV files for the initial release.
class SoundFeedbackService {
  final AudioPlayer _player = AudioPlayer();
  bool _enabled = true;

  set enabled(bool value) => _enabled = value;

  Future<void> playStartSound() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
  }

  Future<void> playStopSound() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  Future<void> playErrorSound() async {
    if (!_enabled) return;
    await HapticFeedback.heavyImpact();
  }

  Future<void> playLearnedSound() async {
    if (!_enabled) return;
    await HapticFeedback.selectionClick();
  }

  void dispose() {
    _player.dispose();
  }
}

final soundFeedbackProvider = Provider<SoundFeedbackService>((ref) {
  final service = SoundFeedbackService();
  ref.onDispose(() => service.dispose());
  return service;
});
