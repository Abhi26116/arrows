import 'dart:math';

import '../models/block_arrow.dart';
import 'block_generator.dart';
import 'block_shapes.dart';
import 'seeded_random.dart';

/// The 3D levels after the ten fixed ones, as many as anyone cares to play.
///
/// A level is made from its number and nothing else, so it needs no storage
/// and no server, and everyone who opens level 512 gets the same board every
/// time. That also means **nothing in here, in [BlockShapes], [SeededRandom]
/// or [BlockGenerator] may change once it has shipped**: players' stars would
/// end up on boards they never played. `test/endless_levels_test.dart` pins a
/// sample of levels to catch it.
///
/// How hard a level should be is a number too, see [knotFor]. The generator
/// cannot be told to hit it, so several boards are made and the one that comes
/// closest is kept.
class EndlessLevels {
  EndlessLevels._();

  static const int first = 11;

  /// Levels come in worlds of this many, each a climb that ends on its hardest
  /// board and is followed by an easier start to the next.
  static const int worldSize = 10;

  /// Counted from one, over every 3D level: the fixed ones are world 1.
  static int worldOf(int id) => (id - 1) ~/ worldSize + 1;
  static int stepOf(int id) => (id - 1) % worldSize;

  /// The last level of each world is its hardest.
  static bool isBoss(int id) => stepOf(id) == worldSize - 1;

  /// Climbs through the world with one breather, then the boss.
  static const _climb = [
    0.72, 0.80, 0.88, 0.96, 0.82, 0.92, 1.00, 1.06, 0.88, 1.25, //
  ];

  /// From 0 at the first endless level toward 1, which it never reaches. Most
  /// of the way is one quick climb over the first couple of hundred levels; the
  /// rest is a slow one that still goes on after thousands.
  static double _progress(int id) {
    final m = id - first;
    return 0.6 * m / (m + 60) + 0.4 * m / (m + 600);
  }

  /// How tangled level [id] should be, on the scale of [measureBlocks]'s knot.
  ///
  /// Every world is harder than the last. It flattens out because a phone puts
  /// a limit on it: a shape can only hold so many blocks that a finger can
  /// still hit.
  static double knotFor(int id) =>
      (52 + 198 * _progress(id)) * _climb[stepOf(id)];

  static BlockLevel build(int id) {
    assert(id >= first);
    final rng = SeededRandom(id);
    final knot = knotFor(id);
    final shape = _shapeFor(id);
    var tangle = _tangleFor(knot / shape.cells.length);

    BlockLevel? best;
    var bestMiss = double.infinity;
    for (var i = 0; i < 48; i++) {
      final blocks = BlockGenerator(rng).fill(
        shape.cells,
        maxLength: 3 + rng.nextInt(3),
        tangle: (tangle + 0.3 * rng.nextDouble() - 0.15).clamp(0.0, 1.0),
      );
      final level = _level(id, shape, blocks);
      final measured = measureBlocks(level).knot;
      final holes = shape.cells.length - blocks.fold(0, (n, b) => n + b.length);
      // A hole in the shape is worse than being somewhat off the mark.
      final miss = (measured - knot).abs() / knot + holes * 0.25;
      if (miss < bestMiss) {
        bestMiss = miss;
        best = level;
      }
      if (bestMiss < 0.03 || (i >= 23 && bestMiss < 0.08)) break;
      // Some shapes wind up more readily than others: lean the other way.
      tangle = (tangle + 0.25 * (knot - measured) / knot).clamp(0.05, 1.0);
    }
    return best!;
  }

  /// The [BlockGenerator.fill] setting that on average winds a shape up to
  /// [perCell] of knot for each of its cells. Measured over the library: about
  /// 0.3 at a setting of 0.2, 0.6 at 0.6 and 1.2 at 1.
  static double _tangleFor(double perCell) => perCell < 0.6
      ? 0.2 + (perCell - 0.3) * 4 / 3
      : 0.6 + (perCell - 0.6) * 2 / 3;

  static BlockLevel _level(int id, BlockShape shape, List<BlockArrow> blocks) {
    var x = 0, y = 0, z = 0;
    for (final c in shape.cells) {
      x = max(x, c.$1 + 1);
      y = max(y, c.$2 + 1);
      z = max(z, c.$3 + 1);
    }
    return BlockLevel(
      id: id,
      sizeX: x,
      sizeY: y,
      sizeZ: z,
      blocks: blocks,
      label: shape.name,
      difficulty: _difficulty(knotFor(id)),
    );
  }

  static String _difficulty(double knot) => switch (knot) {
    < 30 => 'Easy',
    < 75 => 'Medium',
    < 150 => 'Hard',
    < 210 => 'Expert',
    _ => 'Master',
  };

  // —— Which shape ——

  /// Two in every world, the boss among them, are sculptures nobody has seen
  /// before, which is what keeps level 5000 from being a repeat.
  static bool _isSculpture(int step) => step == 3 || step == worldSize - 1;

  /// The size a shape needs for level [id]'s knot. The same knot can be a
  /// small shape tightly wound or a big one that comes apart easily, so this
  /// swings between the two and leans toward tight as the levels go on.
  static int _cellsFor(int id) {
    final p = _progress(id);
    final loose = 0.62 + 0.40 * p;
    final tight = 1.10 + 0.25 * p;
    final swing = SeededRandom(id * 31 + 5).nextDouble();
    return (knotFor(id) / (loose + (tight - loose) * swing)).round().clamp(
      30,
      isBoss(id) ? 205 : 175,
    );
  }

  static BlockShape _shapeFor(int id) {
    final step = stepOf(id);
    if (_isSculpture(step)) {
      return BlockShapes.sculpt(SeededRandom(id * 31 + 7), _cellsFor(id));
    }
    // Neighbouring worlds draw from different halves of the library, and no
    // world uses a name twice: at least ten levels pass before one comes back.
    final world = worldOf(id);
    final names = [for (var i = world % 2; i < _names.length; i += 2) _names[i]]
      ..shuffle(SeededRandom(world * 31 + 11));

    late BlockShape shape;
    for (var s = 0; s <= step; s++) {
      if (_isSculpture(s)) continue;
      final cells = _cellsFor(id - step + s);
      shape = _pick(names, cells);
      names.remove(shape.name);
    }
    return shape;
  }

  /// The first of [names] that comes in about the size asked for, or whichever
  /// is nearest when none does.
  static BlockShape _pick(List<String> names, int cells) {
    late BlockShape nearest;
    var nearestOff = 1 << 20;
    for (final name in names) {
      for (final shape in _byName[name]!) {
        final off = (shape.cells.length - cells).abs();
        if (off < nearestOff) {
          nearestOff = off;
          nearest = shape;
        }
      }
      if (nearestOff <= cells * 0.14) break;
    }
    return nearest;
  }

  static final Map<String, List<BlockShape>> _byName = () {
    final out = <String, List<BlockShape>>{};
    for (final shape in BlockShapes.library) {
      out.putIfAbsent(shape.name, () => []).add(shape);
    }
    return out;
  }();

  static final List<String> _names = _byName.keys.toList()..sort();
}
