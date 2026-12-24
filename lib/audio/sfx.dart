import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/progress_store.dart';
import 'sound_styles.dart';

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
    final style = SoundStyles.current;
    // Only the classic style has a sound of its own for this one.
    final name = sfx == Sfx.clear && style.id != SoundStyles.classic.id
        ? 'pop1'
        : sfx.name;
    try {
      await _player.stop();
      await _player.play(AssetSource(style.file(name)));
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
    await _ring(SoundStyles.current.file('pop${note.clamp(1, _notes)}'));
  }

  Future<void> _ring(String file) async {
    try {
      if (_ringing.length < 4) {
        final player = AudioPlayer();
        _ringing.add(player);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      final player = _ringing[_turn++ % _ringing.length];
      await player.stop();
      await player.play(AssetSource(file));
    } catch (_) {
      // Ignore audio failures (missing asset / platform quirks).
    }
  }

  // —— Listening to a style ——

  /// The id of the style that is being shown off, if one is.
  final ValueNotifier<String?> previewing = ValueNotifier(null);
  Timer? _preview;

  /// Plays a few notes in [style]. Someone who asks to hear it hears it, also
  /// with the sound of the game turned off.
  Future<void> preview(SoundStyle style) async {
    stopPreview();
    previewing.value = style.id;
    final files = [
      for (final note in const [1, 2, 3, 5, 6, 8]) style.file('pop$note'),
    ];
    try {
      // Unpacked first, or the first run through would stumble.
      await AudioCache.instance.loadAll(files);
    } catch (_) {
      // Ignore audio failures (missing asset / platform quirks).
    }
    // Another one was picked, or the screen left, in the meantime.
    if (previewing.value != style.id || _preview != null) return;
    var step = 0;
    _ring(files[step++]);
    _preview = Timer.periodic(const Duration(milliseconds: 170), (_) {
      if (step < files.length) {
        _ring(files[step]);
      } else if (step > files.length + 2) {
        stopPreview();
      }
      step++;
    });
  }

  void stopPreview() {
    _preview?.cancel();
    _preview = null;
    previewing.value = null;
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
