import 'dart:math';

import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/block_generator.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/logic/block_shapes.dart';
import 'package:arrows_game/logic/endless_levels.dart';
import 'package:arrows_game/logic/seeded_random.dart';
import 'package:arrows_game/models/block_arrow.dart';
import 'package:arrows_game/theme/block_worlds.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// FNV-1a over every block, so any change to a level changes the value.
String _fingerprint(Iterable<BlockLevel> levels) {
  final buf = StringBuffer();
  for (final l in levels) {
    buf.write('${l.id}:${l.sizeX}x${l.sizeY}x${l.sizeZ}|${l.label}|');
    for (final b in l.blocks) {
      buf.write(
        '${b.tip.$1},${b.tip.$2},${b.tip.$3},'
        '${b.direction.index},${b.length};',
      );
    }
  }
  var h = 0x811c9dc5;
  for (final u in buf.toString().codeUnits) {
    h = ((h ^ u) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16);
}

void main() {
  // The first fifty worlds, made once and looked at from every side below.
  const last = 510;
  late final levels = [
    for (var id = EndlessLevels.first; id <= last; id++)
      EndlessLevels.build(id),
  ];
  late final knots = [for (final l in levels) measureBlocks(l).knot];

  test('the numbers behind the levels never change', () {
    final rng = SeededRandom(42);
    expect(
      [for (var i = 0; i < 5; i++) rng.nextInt(1000)],
      [189, 658, 319, 81, 877],
    );
    // Neighbouring seeds have nothing to do with each other.
    final firsts = {
      for (var s = 0; s < 1000; s++) SeededRandom(s).nextInt(1 << 30),
    };
    expect(firsts.length, 1000);
  });

  test('a level is the same for everyone, for ever', () {
    // Players' stars belong to these boards. If this fails, the change that
    // made it fail must not ship: put the generator back.
    expect(_fingerprint(levels.take(190)), '752b5f81');
    expect(
      _fingerprint([
        for (final id in const [777, 1000, 4321, 100000, 1000000000])
          EndlessLevels.build(id),
      ]),
      '7ca5de13',
    );
    expect(_fingerprint([BlockCatalog.byId(123)]), _fingerprint([levels[112]]));
  });

  test('every level can be cleared, and nothing overlaps or sticks out', () {
    for (final level in levels) {
      final seen = <Cell3>{};
      for (final b in level.blocks) {
        for (final c in b.cells) {
          expect(level.contains(c), isTrue, reason: 'level ${level.id}');
          expect(seen.add(c), isTrue, reason: 'level ${level.id}');
        }
      }
      expect(measureBlocks(level).solvable, isTrue, reason: '${level.id}');
    }
  });

  test('levels keep getting harder', () {
    // What is asked for: every level beats the same step of the world before.
    for (final id in [for (var i = 11; i < 5000; i++) i, 1000000]) {
      expect(
        EndlessLevels.knotFor(id + EndlessLevels.worldSize),
        greaterThan(EndlessLevels.knotFor(id)),
      );
    }
    // What comes out: close to it on average, and never far off.
    var off = 0.0;
    for (final (i, level) in levels.indexed) {
      final wanted = EndlessLevels.knotFor(level.id);
      final miss = (knots[i] - wanted).abs() / wanted;
      expect(miss, lessThan(0.45), reason: 'level ${level.id}');
      off += miss;
    }
    expect(off / levels.length, lessThan(0.06));

    // And so the worlds climb: each stretch of five is harder than the last.
    final stretches = [
      for (var i = 0; i + 50 <= knots.length; i += 50)
        knots.skip(i).take(50).reduce((a, b) => a + b) / 50,
    ];
    for (var i = 1; i < stretches.length; i++) {
      expect(stretches[i], greaterThan(stretches[i - 1]), reason: '$stretches');
    }
  });

  test('the last level of a world is its hardest, the next one easier', () {
    for (var i = 0; i + 10 <= knots.length; i += 10) {
      final world = knots.sublist(i, i + 10);
      expect(world.last, world.reduce(max), reason: 'from level ${i + 11}');
      expect(EndlessLevels.isBoss(levels[i + 9].id), isTrue);
      if (i + 10 < knots.length) expect(knots[i + 10], lessThan(world.last));
    }
  });

  test('no shape comes back within a world or in the next', () {
    for (var i = 0; i < levels.length; i++) {
      for (var j = i + 1; j < min(levels.length, i + 10); j++) {
        final a = levels[i], b = levels[j];
        // Sculptures share a few names, but no two are the same shape.
        if (EndlessLevels.stepOf(a.id) == 3 || EndlessLevels.isBoss(a.id)) {
          continue;
        }
        expect(a.label, isNot(b.label), reason: '${a.id} and ${b.id}');
      }
    }
  });

  test('shapes are in one piece and small enough to tap on a phone', () {
    bool whole(Set<Cell3> cells) {
      final seen = {cells.first};
      final todo = [cells.first];
      while (todo.isNotEmpty) {
        final c = todo.removeLast();
        for (final d in Direction3.values) {
          final n = d.from(c);
          if (cells.contains(n) && seen.add(n)) todo.add(n);
        }
      }
      return seen.length == cells.length;
    }

    final shapes = [
      ...BlockShapes.library,
      for (var i = 0; i < 200; i++)
        BlockShapes.sculpt(SeededRandom(i), 30 + i % 176),
    ];
    for (final shape in shapes) {
      var x = 0, y = 0, z = 0;
      for (final c in shape.cells) {
        x = max(x, c.$1 + 1);
        y = max(y, c.$2 + 1);
        z = max(z, c.$3 + 1);
      }
      expect(whole(shape.cells), isTrue, reason: shape.name);
      expect(x * x + z * z, lessThanOrEqualTo(BlockShapes.maxFootprint));
      expect(y, lessThanOrEqualTo(BlockShapes.maxHeight), reason: shape.name);
    }
  });

  test('a free block can always be turned into view and tapped', () {
    const board = Size(390, 560);
    for (final id in const [18, 40, 110, 257, 500]) {
      final session = BlockSession(levels[id - 11]);
      final rng = Random(id);
      while (!session.isWon) {
        final free = session.clearableIds();
        final one = free[rng.nextInt(free.length)];
        // Checking all of them at every move takes minutes and finds no more.
        if (rng.nextInt(4) == 0) {
          expect(
            BlockBoardState.bestView(session, one, board).seen,
            greaterThan(0),
            reason: 'level $id, block $one',
          );
        }
        session.tap(one);
      }
    }
  });

  test('while a shape comes together no block passes another', () {
    for (final level in [levels[8], levels[60], levels[300]]) {
      final at = {
        for (final b in level.blocks)
          for (final c in b.cells) c: b,
      };
      for (var since = 0.0; since < 1.2; since += 0.04) {
        for (final MapEntry(key: (x, y, z), value: block) in at.entries) {
          final above = at[(x, y + 1, z)];
          if (above == null) continue;
          expect(
            BlockBoardState.liftAt(above, since),
            greaterThanOrEqualTo(BlockBoardState.liftAt(block, since)),
          );
        }
      }
      expect(
        level.blocks.every((b) => BlockBoardState.liftAt(b, 1.2) == 0),
        isTrue,
      );
    }
  });

  test('neighbouring worlds never look alike', () {
    for (var n = 1; n < 200; n++) {
      final a = BlockWorld.of(n), b = BlockWorld.of(n + 1);
      final turn = (a.hue - b.hue).abs();
      expect(min(turn, 360 - turn), greaterThan(35), reason: 'world $n');
      expect(a.drift, isNot(b.drift));
    }
  });
}
