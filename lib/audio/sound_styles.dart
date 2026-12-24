import 'package:flutter/material.dart';

import '../data/progress_store.dart';

/// An instrument the whole game can be played on. The files are made by
/// `tool/sounds.py`.
class SoundStyle {
  const SoundStyle({
    required this.id,
    required this.name,
    required this.icon,
    required this.tint,
    this.premium = false,
    this.price = 0,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color tint;

  /// Comes with the theme pack.
  final bool premium;

  /// What it costs in coins, for the ones that are earned by playing.
  final int price;

  /// Where its file [name] lies. The classic one was there before there were
  /// others, and has no folder of its own.
  String file(String name) =>
      id == SoundStyles.classic.id ? 'sounds/$name.wav' : 'sounds/$id/$name.wav';
}

class SoundStyles {
  SoundStyles._();

  static const classic = SoundStyle(
    id: 'classic',
    name: 'Classic',
    icon: Icons.music_note_rounded,
    tint: Color(0xFF5B8CFF),
  );

  static const all = [
    classic,
    SoundStyle(
      id: 'marimba',
      name: 'Marimba',
      icon: Icons.queue_music_rounded,
      tint: Color(0xFFE8965A),
    ),
    SoundStyle(
      id: 'bubbles',
      name: 'Bubbles',
      icon: Icons.bubble_chart_rounded,
      tint: Color(0xFF3CC8F0),
    ),
    SoundStyle(
      id: 'arcade',
      name: 'Arcade',
      icon: Icons.sports_esports_rounded,
      tint: Color(0xFF5EE08A),
      price: 800,
    ),
    SoundStyle(
      id: 'musicbox',
      name: 'Music Box',
      icon: Icons.library_music_rounded,
      tint: Color(0xFFFF8AC2),
      price: 1500,
    ),
    SoundStyle(
      id: 'piano',
      name: 'Piano',
      icon: Icons.piano_rounded,
      tint: Color(0xFFE9E4FF),
      premium: true,
    ),
    SoundStyle(
      id: 'crystal',
      name: 'Crystal',
      icon: Icons.diamond_rounded,
      tint: Color(0xFF8FF3E6),
      premium: true,
    ),
    SoundStyle(
      id: 'sitar',
      name: 'Sitar',
      icon: Icons.graphic_eq_rounded,
      tint: Color(0xFFFFB03A),
      premium: true,
    ),
    SoundStyle(
      id: 'space',
      name: 'Space',
      icon: Icons.rocket_launch_rounded,
      tint: Color(0xFFB07CFF),
      premium: true,
    ),
  ];

  static SoundStyle byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => classic);

  /// The same rule as for themes, and the same pack opens them all.
  static bool canUse(SoundStyle style) {
    final store = AppStore.instance;
    return (!style.premium && style.price == 0) ||
        store.themePackOwned ||
        store.ownsSound(style.id) ||
        store.soundTrialActive(style.id);
  }

  /// The one in use. A saved style counts only while it can still be used, so
  /// a trial that runs out falls back by itself.
  static SoundStyle get current {
    final chosen = byId(AppStore.instance.soundStyleId);
    return canUse(chosen) ? chosen : classic;
  }
}
