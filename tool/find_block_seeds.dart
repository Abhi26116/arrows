// Finds good seeds for the 3D levels in lib/logic/block_catalog.dart:
//
//   dart run tool/find_block_seeds.dart [seeds to try per level]
//
// For each recipe it prints the best seeds: shapes with no holes in them,
// ranked by how many rounds of clearing they take. Copy the one you like into
// the recipe. Never change the seed of a level that has shipped — saved stars
// would point at a different board.
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/block_generator.dart';

void main(List<String> args) {
  final tries = args.isEmpty ? 4000 : int.parse(args.first);
  for (var i = 0; i < BlockCatalog.recipes.length; i++) {
    final recipe = BlockCatalog.recipes[i];
    final id = BlockCatalog.firstGenerated + i;
    final cells = recipe.shape().length;
    final found = <({int seed, int blocks, int rounds, int free})>[];
    for (var seed = 1; seed <= tries; seed++) {
      final level = recipe.build(id, seed: seed);
      final filled = level.blocks.fold(0, (n, b) => n + b.length);
      if (filled != cells) continue;
      final m = measureBlocks(level);
      found.add((
        seed: seed,
        blocks: level.blocks.length,
        rounds: m.rounds,
        free: m.free,
      ));
    }
    found.sort(
      (a, b) => b.rounds != a.rounds ? b.rounds - a.rounds : a.free - b.free,
    );
    // ignore: avoid_print
    print(
      '$id ${recipe.label}: $cells cells, '
      '${found.length}/$tries seeds fill it',
    );
    for (final f in found.take(4)) {
      // ignore: avoid_print
      print(
        '   seed ${f.seed}: ${f.blocks} blocks, '
        '${f.rounds} rounds, ${f.free} free at the start',
      );
    }
    if (found.isNotEmpty) {
      final mid = found[found.length ~/ 2];
      // ignore: avoid_print
      print(
        '   median seed ${mid.seed}: ${mid.blocks} blocks, '
        '${mid.rounds} rounds, ${mid.free} free',
      );
    }
  }
}
