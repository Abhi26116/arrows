import 'dart:math';

/// A [Random] whose numbers never change.
///
/// Endless levels are not stored anywhere: level 512 is whatever its number
/// generates. Dart does not promise that `Random(seed)` keeps giving the same
/// sequence from one release to the next, so an update could quietly swap every
/// board under a player's stars. This one is ours (mulberry32).
class SeededRandom implements Random {
  SeededRandom(int seed) : _state = _scramble(seed);

  int _state;

  /// Mixes [seed] well enough that neighbouring levels have nothing in common.
  static int _scramble(int seed) {
    var h = seed & 0xffffffff;
    h = _mul(h ^ (h >>> 16), 0x45d9f3b);
    h = _mul(h ^ (h >>> 16), 0x45d9f3b);
    return h ^ (h >>> 16);
  }

  /// 32-bit multiplication that stays exact on every platform.
  static int _mul(int a, int b) =>
      (((a & 0xffff) * b) + ((((a >>> 16) * b) & 0xffff) << 16)) & 0xffffffff;

  int _next() {
    _state = (_state + 0x6d2b79f5) & 0xffffffff;
    var t = _state;
    t = _mul(t ^ (t >>> 15), t | 1);
    t ^= (t + _mul(t ^ (t >>> 7), t | 61)) & 0xffffffff;
    return (t ^ (t >>> 14)) & 0xffffffff;
  }

  @override
  int nextInt(int max) {
    RangeError.checkValueInInterval(max, 1, 1 << 32, 'max');
    return (nextDouble() * max).floor();
  }

  @override
  double nextDouble() => _next() / 4294967296;

  @override
  bool nextBool() => _next() & 1 == 1;
}
