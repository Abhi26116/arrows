import 'package:flutter/painting.dart';

/// What drifts behind the shape.
enum Drift { stars, bubbles, cubes, shards, planets }

/// The look of one world of 3D levels: the light in the background and what
/// floats in it.
///
/// Worked out from the world's number, so there is one for every world there
/// will ever be. The blocks themselves keep the colours of the player's theme:
/// those carry meaning, and some themes are paid for.
class BlockWorld {
  BlockWorld._(this.number)
    : hue = _hues[(number - 1) % _hues.length],
      drift = Drift.values[(number - 1) % Drift.values.length];

  /// Picked by eye. Yellows and oranges are left out: as dark as a background
  /// has to be, they turn to mud.
  static const _hues = <double>[
    196, 268, 332, 226, 152, 292, 8, 176, 246, 350, 134, 312, //
  ];

  factory BlockWorld.of(int number) =>
      _cache.putIfAbsent(number, () => BlockWorld._(number));

  static final Map<int, BlockWorld> _cache = {};

  final int number;

  /// The colour changes with every world and what drifts by does too, in cycles
  /// of twelve and five: sixty worlds go by before one looks like another.
  final double hue;
  final Drift drift;

  Color _tone(double shift, double saturation, double lightness) =>
      HSLColor.fromAHSL(
        1,
        (hue + shift) % 360,
        saturation,
        lightness,
      ).toColor();

  /// Bright enough for text and lines on the dark background.
  late final Color bright = _tone(0, 0.85, 0.68);

  /// Behind the shape.
  late final Color glow = _tone(0, 0.80, 0.42);

  /// The second light, low in the corner.
  late final Color far = _tone(hue > 300 || hue < 30 ? -62 : 50, 0.75, 0.40);

  /// The dark the lights sit in: nearly black, with a cast of the world.
  late final Color deep = _tone(20, 0.55, 0.055);
  late final Color floor = _tone(-10, 0.60, 0.10);
}
