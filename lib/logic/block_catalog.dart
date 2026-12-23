import 'dart:isolate';
import 'dart:math';

import '../models/block_arrow.dart';
import 'block_generator.dart';
import 'endless_levels.dart';

/// What it takes to build one generated 3D level.
class BlockRecipe {
  const BlockRecipe({
    required this.label,
    required this.difficulty,
    required this.shape,
    required this.maxLength,
    required this.tangle,
    required this.seed,
  });

  final String label;
  final String difficulty;
  final Set<Cell3> Function() shape;
  final int maxLength;
  final double tangle;
  final int seed;

  BlockLevel build(int id, {int? seed}) {
    final cells = shape();
    return BlockLevel(
      id: id,
      sizeX: cells.map((c) => c.$1).reduce(max) + 1,
      sizeY: cells.map((c) => c.$2).reduce(max) + 1,
      sizeZ: cells.map((c) => c.$3).reduce(max) + 1,
      label: label,
      difficulty: difficulty,
      blocks: BlockGenerator(
        Random(seed ?? this.seed),
      ).fill(cells, maxLength: maxLength, tangle: tangle),
    );
  }
}

/// Every level of the 3D mode, by id. There is no last one.
///
/// The first [fixedCount] are laid out here and teach the game; the seeds were
/// picked with `tool/find_block_seeds.dart`, which looks for a completely
/// filled shape with the longest chains. Everything after them comes out of
/// [EndlessLevels], which makes a level from nothing but its number.
///
/// Stars are saved against these ids, so a level that has shipped must keep
/// its place and its recipe.
class BlockCatalog {
  BlockCatalog._();

  static final Map<int, BlockLevel> _cache = {};

  /// Boards kept around: the one being played, the next, and a few to go back
  /// to. Someone who plays hundreds in a row should not be carrying them all.
  static const int _kept = 8;

  static int get fixedCount => _handmade.length + recipes.length;

  static BlockLevel byId(int id) {
    assert(id >= 1, 'No 3D level $id');
    final level = _cache.remove(id) ?? _build(id);
    _cache[id] = level;
    if (_cache.length > _kept) _cache.remove(_cache.keys.first);
    return level;
  }

  /// Makes level [id] ahead of time, away from the thread that draws. Asking
  /// for it before it is done is fine: [byId] then just makes it itself.
  static Future<void> prepare(int id) async {
    if (_cache.containsKey(id)) return;
    final level = await Isolate.run(() => _build(id));
    _cache.putIfAbsent(id, () => level);
  }

  static BlockLevel _build(int id) {
    if (id <= _handmade.length) return _handmade[id - 1];
    if (id <= fixedCount) return recipes[id - 1 - _handmade.length].build(id);
    return EndlessLevels.build(id);
  }

  /// First id built from [recipes].
  static int get firstGenerated => _handmade.length + 1;

  /// Two boards placed by hand. The first is a row of three: tap, and learn
  /// that one block can be in another's way. The second can only be finished
  /// by freeing a block round the back, so the shape has to be turned.
  static final List<BlockLevel> _handmade = [
    BlockLevel(
      id: 1,
      sizeX: 3,
      sizeY: 1,
      sizeZ: 1,
      label: 'First Tap',
      blocks: [
        BlockArrow(id: 0, tip: (0, 0, 0), direction: Direction3.right),
        BlockArrow(id: 1, tip: (1, 0, 0), direction: Direction3.up),
        BlockArrow(id: 2, tip: (2, 0, 0), direction: Direction3.right),
      ],
    ),
    BlockLevel(
      id: 2,
      sizeX: 2,
      sizeY: 2,
      sizeZ: 2,
      label: 'Turn Around',
      blocks: [
        // A chain round the shape: 0 waits for 1, 1 for 2, and 2 for block 4,
        // which can only be seen from behind.
        BlockArrow(id: 0, tip: (0, 0, 1), direction: Direction3.up),
        BlockArrow(id: 1, tip: (0, 1, 1), direction: Direction3.right),
        BlockArrow(id: 2, tip: (1, 1, 1), direction: Direction3.back),
        BlockArrow(
          id: 3,
          tip: (1, 0, 0),
          direction: Direction3.right,
          length: 2,
        ),
        BlockArrow(id: 4, tip: (1, 1, 0), direction: Direction3.back),
        BlockArrow(id: 5, tip: (0, 1, 0), direction: Direction3.left),
        BlockArrow(id: 6, tip: (1, 0, 1), direction: Direction3.down),
      ],
    ),
  ];

  static const List<BlockRecipe> recipes = [
    BlockRecipe(
      label: 'Little Wall',
      difficulty: 'Easy',
      shape: _wall,
      maxLength: 2,
      tangle: 0.3,
      seed: 478,
    ),
    BlockRecipe(
      label: 'Cube',
      difficulty: 'Easy',
      shape: _cube3,
      maxLength: 2,
      tangle: 0.4,
      seed: 898,
    ),
    BlockRecipe(
      label: 'Pyramid',
      difficulty: 'Medium',
      shape: _pyramid,
      maxLength: 2,
      tangle: 0.5,
      seed: 1362,
    ),
    BlockRecipe(
      label: 'Arch',
      difficulty: 'Medium',
      shape: _arch,
      maxLength: 3,
      tangle: 0.6,
      seed: 171,
    ),
    BlockRecipe(
      label: 'Heart',
      difficulty: 'Medium',
      shape: _heart,
      maxLength: 3,
      tangle: 0.5,
      seed: 237,
    ),
    BlockRecipe(
      label: 'Tower',
      difficulty: 'Hard',
      shape: _tower,
      maxLength: 3,
      tangle: 0.6,
      seed: 3082,
    ),
    BlockRecipe(
      label: 'Star Cross',
      difficulty: 'Hard',
      shape: _cross,
      maxLength: 3,
      tangle: 0.6,
      seed: 2810,
    ),
    BlockRecipe(
      label: 'Big Cube',
      difficulty: 'Expert',
      shape: _cube5,
      maxLength: 4,
      tangle: 0.6,
      seed: 986,
    ),
  ];

  // —— Shapes ——

  static Set<Cell3> _box(
    int sx,
    int sy,
    int sz, [
    bool Function(int x, int y, int z)? keep,
  ]) => {
    for (var x = 0; x < sx; x++)
      for (var y = 0; y < sy; y++)
        for (var z = 0; z < sz; z++)
          if (keep == null || keep(x, y, z)) (x, y, z),
  };

  static Set<Cell3> _wall() => _box(3, 3, 2);
  static Set<Cell3> _cube3() => _box(3, 3, 3);
  static Set<Cell3> _cube5() => _box(5, 5, 5);
  static Set<Cell3> _tower() => _box(3, 6, 3);

  static Set<Cell3> _pyramid() =>
      _box(5, 3, 5, (x, y, z) => x >= y && x < 5 - y && z >= y && z < 5 - y);

  /// Top row first, as it looks on screen.
  static const _heartRows = [
    '.##.##.',
    '#######',
    '#######',
    '.#####.',
    '..###..',
    '...#...',
  ];

  static Set<Cell3> _heart() => _box(
    7,
    6,
    2,
    (x, y, z) => _heartRows[_heartRows.length - 1 - y][x] == '#',
  );

  static Set<Cell3> _arch() =>
      _box(5, 5, 3, (x, y, z) => !(x >= 1 && x <= 3 && y <= 2));

  /// Three 3x3 beams through one centre: a cell stays when at most one of its
  /// coordinates is out on the rim.
  static Set<Cell3> _cross() => _box(5, 5, 5, (x, y, z) {
    bool rim(int v) => v == 0 || v == 4;
    return [x, y, z].where(rim).length <= 1;
  });
}
