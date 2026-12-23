import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../data/progress_store.dart';

enum Sfx { clear, blocked, win, tap, hint, star }

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setPlayerMode(PlayerMode.lowLatency);
    _ready = true;
  }

  Future<void> play(Sfx sfx) async {
    final store = AppStore.instance;
    if (!store.soundEnabled) return;
    await init();
    final file = switch (sfx) {
      Sfx.clear => 'sounds/clear.wav',
      Sfx.blocked => 'sounds/blocked.wav',
      Sfx.win => 'sounds/win.wav',
      Sfx.tap => 'sounds/tap.wav',
      Sfx.hint => 'sounds/hint.wav',
      Sfx.star => 'sounds/star.wav',
    };
    try {
      await _player.stop();
      await _player.play(AssetSource(file));
    } catch (_) {
      // Ignore audio failures (missing asset / platform quirks).
    }
  }

  /// Notes of a scale, one step up for each block of a streak. A few players
  /// take turns, so that quick taps ring over each other instead of cutting the
  /// last note off.
  static const int _notes = 8;
  final List<AudioPlayer> _ringing = [];
  int _turn = 0;

  Future<void> playPop(int streak) async {
    if (!AppStore.instance.soundEnabled) return;
    // Past the top of the scale it keeps moving, up and down the last notes.
    final over = streak - _notes;
    final note = over <= 0
        ? streak
        : _notes - const [1, 2, 3, 2, 1, 0][(over - 1) % 6];
    try {
      if (_ringing.length < 4) {
        final player = AudioPlayer();
        _ringing.add(player);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      final player = _ringing[_turn++ % _ringing.length];
      await player.stop();
      await player.play(AssetSource('sounds/pop${note.clamp(1, _notes)}.wav'));
    } catch (_) {
      // Ignore audio failures (missing asset / platform quirks).
    }
  }

  Future<void> hapticLight() async {
    if (!AppStore.instance.hapticsEnabled) return;
    await HapticFeedback.lightImpact();
  }

  Future<void> hapticMedium() async {
    if (!AppStore.instance.hapticsEnabled) return;
    await HapticFeedback.mediumImpact();
  }

  Future<void> hapticHeavy() async {
    if (!AppStore.instance.hapticsEnabled) return;
    await HapticFeedback.heavyImpact();
  }

  Future<void> hapticSelection() async {
    if (!AppStore.instance.hapticsEnabled) return;
    await HapticFeedback.selectionClick();
  }
}
