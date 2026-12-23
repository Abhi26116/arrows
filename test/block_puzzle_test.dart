import 'dart:math';

import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/block_generator.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/logic/game_controller.dart';
import 'package:arrows_game/models/block_arrow.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

BlockLevel _level(int x, int y, int z, List<BlockArrow> blocks) => BlockLevel(
  id: 1,
  sizeX: x,
  sizeY: y,
  sizeZ: z,
  blocks: blocks,
  label: 'Test',
);

/// FNV-1a over every block, so any change to a level changes the value.
String _fingerprint(Iterable<BlockLevel> levels) {
  final buf = StringBuffer();
  for (final l in levels) {
    buf.write('${l.id}:${l.sizeX}x${l.sizeY}x${l.sizeZ}|');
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
  group('rules', () {
    test('a direction is its axis and sign, and undoes its opposite', () {
      for (final d in Direction3.values) {
        final step = [d.dx, d.dy, d.dz];
        expect(step[d.axis], d.sign);
        expect(step.where((v) => v != 0).length, 1);
        expect(d.opposite.from(d.from((4, 5, 6))), (4, 5, 6));
      }
    });

    test('a block runs back from its tip', () {
      final b = BlockArrow(
        id: 0,
        tip: (3, 1, 0),
        direction: Direction3.right,
        length: 3,
      );
      expect(b.cells, [(3, 1, 0), (2, 1, 0), (1, 1, 0)]);
    });

    test('a clear way out releases the block whichever way it points', () {
      for (final d in Direction3.values) {
        final s = BlockSession(
          _level(3, 3, 3, [BlockArrow(id: 0, tip: (1, 1, 1), direction: d)]),
        );
        final move = s.tap(0);
        expect(move.result, MoveResult.cleared, reason: '$d');
        expect(move.gap, 1);
        expect(s.isWon, isTrue);
        expect(s.mistakes, 0);
      }
    });

    test('a block in the way costs a heart and nothing moves', () {
      // The blocker is met by its middle, two cells from the tip.
      final s = BlockSession(
        _level(5, 3, 3, [
          BlockArrow(id: 0, tip: (0, 1, 1), direction: Direction3.right),
          BlockArrow(
            id: 1,
            tip: (3, 2, 1),
            direction: Direction3.up,
            length: 3,
          ),
        ]),
      );
      final move = s.tap(0);
      expect(move.result, MoveResult.blocked);
      expect(move.blockerId, 1);
      expect(move.gap, 2);
      expect(s.remaining, 2);
      expect(s.lives, PlaySession.maxLives - 1);

      expect(s.tap(1).result, MoveResult.cleared);
      expect(s.tap(0).result, MoveResult.cleared);
      expect(s.isWon, isTrue);
    });

    test('a neighbour beside the way out does not block it', () {
      final s = BlockSession(
        _level(3, 3, 3, [
          BlockArrow(id: 0, tip: (0, 1, 1), direction: Direction3.right),
          BlockArrow(id: 1, tip: (2, 2, 1), direction: Direction3.up),
          BlockArrow(id: 2, tip: (2, 1, 2), direction: Direction3.front),
        ]),
      );
      expect(s.preview(0).result, MoveResult.cleared);
    });

    test('three blocked taps end the board, and an extra heart reopens it', () {
      final s = BlockSession(BlockCatalog.byId(1));
      for (var i = 0; i < 3; i++) {
        expect(s.isOutOfLives, isFalse);
        s.tap(0);
      }
      expect(s.isOutOfLives, isTrue);
      s.grantLife();
      expect(s.lives, 1);
    });

    test('a block that has gone cannot be tapped again', () {
      final s = BlockSession(BlockCatalog.byId(1));
      expect(s.tap(1).result, MoveResult.cleared);
      expect(s.tap(1).result, MoveResult.invalid);
      expect(s.moves, 1);
    });

    test('reset puts every block back', () {
      final s = BlockSession(BlockCatalog.byId(4));
      s.tap(s.clearableIds().first);
      s.reset();
      expect(s.remaining, s.total);
      expect(s.moves, 0);
    });
  });

  group('generator', () {
    test('any seed and setting gives a full, solvable shape', () {
      final rng = Random(7);
      for (var i = 0; i < 400; i++) {
        final recipe =
            BlockCatalog.recipes[rng.nextInt(BlockCatalog.recipes.length)];
        final shape = recipe.shape();
        final level = BlockRecipe(
          label: '',
          difficulty: '',
          shape: recipe.shape,
          maxLength: 1 + rng.nextInt(5),
          tangle: rng.nextDouble(),
          seed: i,
        ).build(1);
        final cells = [for (final b in level.blocks) ...b.cells];
        expect(cells.length, cells.toSet().length, reason: 'seed $i overlaps');
        expect(cells.toSet(), shape, reason: 'seed $i has holes');
        expect(measureBlocks(level).solvable, isTrue, reason: 'seed $i');
      }
    });
  });

  group('levels', () {
    test('there are ten, and they stay the ones that shipped', () {
      // Stars are saved against these ids. If this moves, players' progress
      // points at different boards — add levels at the end instead.
      expect(BlockCatalog.fixedCount, 10);
      expect(
        _fingerprint([for (var i = 1; i <= 10; i++) BlockCatalog.byId(i)]),
        '1819cba',
      );
    });

    test('blocks never overlap or stick out of the box', () {
      for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
        final level = BlockCatalog.byId(id);
        final cells = [for (final b in level.blocks) ...b.cells];
        expect(cells.toSet().length, cells.length, reason: 'level $id');
        expect(cells.every(level.contains), isTrue, reason: 'level $id');
        expect(
          {for (final b in level.blocks) b.id}.length,
          level.blocks.length,
        );
      }
    });

    test('every level can be cleared, in whatever order it is played', () {
      for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
        for (var run = 0; run < 25; run++) {
          final rng = Random(run);
          final s = BlockSession(BlockCatalog.byId(id));
          while (!s.isWon) {
            final free = s.clearableIds();
            expect(free, isNotEmpty, reason: 'level $id stuck on run $run');
            s.tap(free[rng.nextInt(free.length)]);
          }
          expect(s.mistakes, 0);
        }
      }
    });

    test('each level has more blocks than the last, and none gets looser', () {
      var blocks = 0;
      var rounds = 0;
      for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
        final level = BlockCatalog.byId(id);
        final m = measureBlocks(level);
        expect(level.blocks.length, greaterThan(blocks), reason: 'level $id');
        expect(m.rounds, greaterThanOrEqualTo(rounds), reason: 'level $id');
        blocks = level.blocks.length;
        rounds = m.rounds;
      }
    });

    test('a block that is free can always be turned into view and tapped', () {
      // Solvable on paper is not enough: a free block at the bottom of a
      // shaft still has to be reachable by a finger from some angle.
      const phone = Size(360, 380);
      for (var id = 1; id <= BlockCatalog.fixedCount; id++) {
        final s = BlockSession(BlockCatalog.byId(id));
        while (!s.isWon) {
          final free = s.clearableIds();
          for (final block in free) {
            final view = BlockBoardState.bestView(s, block, phone);
            expect(
              view.seen,
              greaterThan(0),
              reason: 'level $id block $block cannot be seen',
            );
          }
          s.tap(free.first);
        }
      }
    });
  });
}
