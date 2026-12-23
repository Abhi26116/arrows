import 'dart:math';

import '../models/block_arrow.dart';

/// Fills a 3D shape with arrow blocks that can always be cleared.
///
/// Works the way the 2D generator does: blocks go down in reverse order of
/// removal, and one is only placed while the way out from its tip is still
/// empty. Taking them back out in the opposite order therefore always works.
class BlockGenerator {
  BlockGenerator(this._rng);

  final Random _rng;

  /// [shape] is the set of cells to fill and [maxLength] caps how long a bar
  /// may grow. [tangle], from 0 to 1, is how often a block is pointed at the
  /// side that still has the most of the shape left to fill, rather than the
  /// way that gives it the longest body. Those cells get blocks later, which
  /// then have to leave first — so it makes longer chains out of shorter bars.
  List<BlockArrow> fill(
    Set<Cell3> shape, {
    required int maxLength,
    required double tangle,
  }) {
    var sizeX = 0, sizeY = 0, sizeZ = 0;
    for (final (x, y, z) in shape) {
      sizeX = max(sizeX, x + 1);
      sizeY = max(sizeY, y + 1);
      sizeZ = max(sizeZ, z + 1);
    }
    bool inside(Cell3 c) =>
        c.$1 >= 0 &&
        c.$1 < sizeX &&
        c.$2 >= 0 &&
        c.$2 < sizeY &&
        c.$3 >= 0 &&
        c.$3 < sizeZ;

    final taken = <Cell3>{};
    final placed = <BlockArrow>[];

    /// Cells of the shape still to fill on the way out from [tip], or null
    /// when a block already stands there.
    int? wayOut(Cell3 tip, Direction3 dir) {
      var open = 0;
      for (var c = dir.from(tip); inside(c); c = dir.from(c)) {
        if (taken.contains(c)) return null;
        if (shape.contains(c)) open++;
      }
      return open;
    }

    // Deepest cells first. A buried cell needs a clear run to the outside, so
    // it has to be filled while the shell around it is still open.
    int depth(Cell3 c) {
      var least = 1 << 20;
      for (final dir in Direction3.values) {
        var n = 0;
        for (var p = dir.from(c); shape.contains(p); p = dir.from(p)) {
          n++;
        }
        least = min(least, n);
      }
      return least;
    }

    final order = shape.toList()
      // A Set's order is its insertion order; sort before shuffling so the
      // same seed gives the same level however the shape was written down.
      ..sort((a, b) {
        if (a.$1 != b.$1) return a.$1 - b.$1;
        if (a.$2 != b.$2) return a.$2 - b.$2;
        return a.$3 - b.$3;
      })
      ..shuffle(_rng);
    final depths = {for (final c in order) c: depth(c)};
    final sorted = [
      for (var d = depths.values.fold(0, max); d >= 0; d--)
        for (final c in order)
          if (depths[c] == d) c,
    ];

    // Sweep until a whole pass places nothing, as in 2D: whatever is left
    // after that has no legal arrow at all.
    var placing = true;
    while (placing) {
      placing = false;
      for (final tip in sorted) {
        if (taken.contains(tip)) continue;
        final options = <({Direction3 dir, int open, int length})>[];
        for (final dir in Direction3.values) {
          final open = wayOut(tip, dir);
          if (open == null) continue;
          var length = 1;
          while (length < maxLength) {
            final next = dir.from(tip, -length);
            if (!shape.contains(next) || taken.contains(next)) break;
            length++;
          }
          options.add((dir: dir, open: open, length: length));
        }
        if (options.isEmpty) continue;
        // Otherwise the longest body wins, as on the 2D boards: long bars are
        // what makes one block stand in the way of many.
        options.shuffle(_rng);
        if (_rng.nextDouble() < tangle) {
          options.sort((a, b) => b.open - a.open);
        } else {
          options.sort((a, b) => b.length - a.length);
        }
        final (:dir, open: _, :length) = options.first;

        final block = BlockArrow(
          id: placed.length,
          tip: tip,
          direction: dir,
          length: length,
        );
        placed.add(block);
        taken.addAll(block.cells);
        placing = true;
      }
    }
    return placed;
  }
}

/// How tightly a level is wound.
///
/// [rounds] is how many passes it takes when every free block is cleared at
/// once, and [free] is how many are free at the start. [knot] is the one number
/// for how hard the whole board is: for every block, how many passes it has to
/// wait for its turn, added up. A board gets a higher one by having more
/// blocks, by burying them deeper, or both.
({int rounds, int free, int knot, bool solvable}) measureBlocks(
  BlockLevel level,
) {
  final left = {for (final b in level.blocks) b.id: b};
  final cells = <Cell3, int>{
    for (final b in level.blocks)
      for (final c in b.cells) c: b.id,
  };
  var rounds = 0;
  var free = 0;
  var knot = 0;
  while (left.isNotEmpty) {
    final out = <BlockArrow>[];
    for (final b in left.values) {
      var c = b.direction.from(b.tip);
      while (level.contains(c) && !cells.containsKey(c)) {
        c = b.direction.from(c);
      }
      if (!level.contains(c)) out.add(b);
    }
    if (out.isEmpty) {
      return (rounds: rounds, free: free, knot: knot, solvable: false);
    }
    if (rounds == 0) free = out.length;
    rounds++;
    for (final b in out) {
      left.remove(b.id);
      b.cells.forEach(cells.remove);
    }
    knot += left.length;
  }
  return (rounds: rounds, free: free, knot: knot, solvable: true);
}
