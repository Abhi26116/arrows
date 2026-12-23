import 'dart:math';

import '../models/block_arrow.dart';

/// A shape for a 3D level to be cut into blocks.
class BlockShape {
  BlockShape(this.name, Iterable<Cell3> cells) : cells = _settled(cells);

  final String name;

  /// Moved so that the smallest x, y and z are all zero.
  final Set<Cell3> cells;

  static Set<Cell3> _settled(Iterable<Cell3> cells) {
    var x0 = 1 << 20, y0 = 1 << 20, z0 = 1 << 20;
    for (final (x, y, z) in cells) {
      x0 = min(x0, x);
      y0 = min(y0, y);
      z0 = min(z0, z);
    }
    return {for (final (x, y, z) in cells) (x - x0, y - y0, z - z0)};
  }
}

/// Every shape the endless levels are made from, and a sculptor for more.
///
/// The size limits are about fingers: a shape is framed so that it can be
/// turned freely, so its footprint decides how small a cell gets. Up to
/// [maxFootprint] a cell stays about as wide as a fingertip on a phone.
class BlockShapes {
  BlockShapes._();

  /// Width squared plus depth squared.
  static const int maxFootprint = 74;
  static const int maxHeight = 8;

  static final List<BlockShape> library = [..._pictures(), ..._solids()]
    ..sort((a, b) => a.cells.length - b.cells.length);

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

  // —— Pictures with depth ——

  /// Top row first, as they look on screen.
  static const _art = <String, List<String>>{
    'Heart': ['.##.##.', '#######', '#######', '.#####.', '..###..', '...#...'],
    'House': [
      '...#...',
      '..###..',
      '.#####.',
      '#######',
      '.#####.',
      '.##.##.',
      '.##.##.',
    ],
    'Fir Tree': [
      '...#...',
      '..###..',
      '.#####.',
      '..###..',
      '.#####.',
      '#######',
      '...#...',
    ],
    'Rocket': [
      '..#..',
      '.###.',
      '.###.',
      '.###.',
      '.###.',
      '#####',
      '##.##',
      '#...#',
    ],
    'Mushroom': [
      '..###..',
      '.#####.',
      '#######',
      '#######',
      '..###..',
      '..###..',
    ],
    'Cat': [
      '#.....#',
      '##...##',
      '#######',
      '##.#.##',
      '#######',
      '.#####.',
      '..###..',
    ],
    'Ghost': [
      '..###..',
      '.#####.',
      '##.#.##',
      '#######',
      '#######',
      '#######',
      '#.#.#.#',
    ],
    'Crown': ['#..#..#', '##.#.##', '#######', '#######', '#######'],
    'Fish': ['..###..#', '.#####.#', '########', '.#####.#', '..###..#'],
    'Duck': ['..##...', '####...', '..##..#', '.######', '.#####.', '..###..'],
    'Mug': ['#####..', '#######', '#####.#', '#####.#', '#######', '.###...'],
    'Anchor': [
      '..###..',
      '..#.#..',
      '..###..',
      '...#...',
      '#..#..#',
      '##.#.##',
      '.#####.',
    ],
    'Star': [
      '...#...',
      '..###..',
      '#######',
      '.#####.',
      '.#####.',
      '##...##',
      '#.....#',
    ],
    'Signpost': [
      '...#...',
      '..###..',
      '.#####.',
      '#######',
      '..###..',
      '..###..',
      '..###..',
    ],
    'Gem': ['.#####.', '#######', '#######', '.#####.', '..###..', '...#...'],
    'Umbrella': [
      '...#...',
      '.#####.',
      '#######',
      '#..#..#',
      '...#...',
      '...#.#.',
      '...###.',
    ],
    'Car': ['..####..', '.######.', '########', '########', '.##..##.'],
    'Bell': [
      '...#...',
      '..###..',
      '.#####.',
      '.#####.',
      '.#####.',
      '#######',
      '...#...',
    ],
    'Lightning': [
      '...###',
      '..###.',
      '.###..',
      '######',
      '..###.',
      '.###..',
      '##....',
    ],
    'Butterfly': [
      '##...##',
      '###.###',
      '.#####.',
      '.#####.',
      '###.###',
      '##...##',
    ],
    'Moon': [
      '..###.',
      '.###..',
      '###...',
      '###...',
      '###...',
      '.###..',
      '..###.',
    ],
    'Robot': [
      '...#...',
      '.#####.',
      '.#.#.#.',
      '.#####.',
      '#######',
      '.#####.',
      '.##.##.',
    ],
    'Apple': [
      '...##..',
      '...#...',
      '.#####.',
      '#######',
      '#######',
      '.#####.',
      '..#.#..',
    ],
    'Boat': ['...#...', '...##..', '...###.', '...#...', '#######', '.#####.'],
    'Trophy': [
      '#######',
      '#.###.#',
      '#######',
      '..###..',
      '...#...',
      '..###..',
      '.#####.',
    ],
    'Sailfish': [
      '.##....',
      '####..#',
      '#######',
      '#######',
      '####..#',
      '.##....',
    ],
  };

  static Iterable<BlockShape> _pictures() sync* {
    for (final MapEntry(key: name, value: rows) in _art.entries) {
      for (var depth = 2; depth <= 5; depth++) {
        final width = rows.first.length;
        if (width * width + depth * depth > maxFootprint) continue;
        yield BlockShape(
          name,
          _box(
            width,
            rows.length,
            depth,
            (x, y, z) => rows[rows.length - 1 - y][x] == '#',
          ),
        );
      }
    }
  }

  // —— Solids ——

  static Iterable<BlockShape> _solids() sync* {
    for (final (x, y, z) in const [
      (4, 3, 3),
      (4, 4, 3),
      (4, 4, 4),
      (5, 4, 4),
      (5, 5, 4),
      (5, 5, 5),
      (6, 5, 5),
      (6, 6, 5),
      (5, 7, 5),
      (6, 6, 6),
      (6, 7, 5),
    ]) {
      yield BlockShape(x == y && y == z ? 'Cube' : 'Crate', _box(x, y, z));
    }
    for (final (w, h) in const [(3, 6), (3, 8), (4, 6), (4, 8), (5, 8)]) {
      yield BlockShape('Tower', _box(w, h, w));
    }

    for (final n in const [5, 6]) {
      final half = (n - 1) ~/ 2;
      yield BlockShape(
        'Pyramid',
        _box(n, half + 1, n, (x, y, z) => _ring(x, z, n) >= y),
      );
      yield BlockShape(
        'Diamond',
        _box(n, 5, n, (x, y, z) => _ring(x, z, n) >= (y - half).abs()),
      );
      yield BlockShape(
        'Hourglass',
        _box(n, 5, n, (x, y, z) => _ring(x, z, n) >= half - (y - half).abs()),
      );
    }

    for (final (n, r) in const [(5, 2.3), (5, 2.5), (6, 2.9), (6, 3.2)]) {
      final c = (n - 1) / 2;
      double square(int v) => (v - c) * (v - c);
      yield BlockShape(
        'Ball',
        _box(n, n, n, (x, y, z) => square(x) + square(y) + square(z) <= r * r),
      );
      yield BlockShape(
        'Drum',
        _box(n, 4, n, (x, y, z) => square(x) + square(z) <= r * r),
      );
      for (final tall in const [6, 8]) {
        yield BlockShape(
          'Column',
          _box(n, tall, n, (x, y, z) => square(x) + square(z) <= r * r),
        );
      }
      yield BlockShape(
        'Wheel',
        _box(
          n,
          n,
          3,
          (x, y, z) =>
              square(x) + square(y) <= r * r && square(x) + square(y) > 0.9,
        ),
      );
    }

    for (final (n, d) in const [(4, 3), (5, 3), (5, 4), (6, 4), (6, 5)]) {
      yield BlockShape('Stairs', _box(n, n, d, (x, y, z) => y <= x));
      yield BlockShape(
        'Arch',
        _box(n, n, d, (x, y, z) => x == 0 || x == n - 1 || y >= n - 2),
      );
      yield BlockShape(
        'Frame',
        _box(
          n,
          n,
          d,
          (x, y, z) => x == 0 || x == n - 1 || y == 0 || y == n - 1,
        ),
      );
    }

    for (final n in const [5, 6]) {
      bool rim(int v) => v == 0 || v == n - 1;
      yield BlockShape(
        'Star Cross',
        _box(n, n, n, (x, y, z) => [x, y, z].where(rim).length <= 1),
      );
      yield BlockShape(
        'Castle',
        _box(n, n, n, (x, y, z) {
          if (rim(x) && rim(z)) return true;
          return y <= n - 3;
        }),
      );
      yield BlockShape(
        'Temple',
        _box(
          n,
          n,
          n,
          (x, y, z) => y == 0 || y >= n - 2 || (x.isEven && z.isEven),
        ),
      );
      yield BlockShape(
        'Bowl',
        _box(n, 4, n, (x, y, z) => y <= 1 || rim(x) || rim(z)),
      );
      yield BlockShape(
        'Table',
        _box(n, 5, n, (x, y, z) => y >= 3 || (rim(x) && rim(z))),
      );
      yield BlockShape(
        'Chair',
        _box(
          n,
          7,
          n,
          (x, y, z) => switch (y) {
            < 2 => rim(x) && rim(z),
            2 || 3 => true,
            _ => z <= 1,
          },
        ),
      );
      yield BlockShape(
        'Tree',
        _box(n, 8, n, (x, y, z) {
          final in_ = _ring(x, z, n);
          return y < 2 ? in_ >= (n - 1) ~/ 2 : in_ >= (y - 2) ~/ 2;
        }),
      );
      yield BlockShape(
        'Saucer',
        _box(n, 5, n, (x, y, z) => _ring(x, z, n) >= const [1, 0, 0, 1, 2][y]),
      );
      yield BlockShape(
        'Spiral',
        _box(n, 6, n, (x, y, z) {
          if (_ring(x, z, n) >= 1) return true;
          final quarter = x == n - 1 && z != n - 1
              ? 0
              : z == n - 1 && x != 0
              ? 1
              : x == 0 && z != 0
              ? 2
              : 3;
          return (quarter + y) % 4 < 2;
        }),
      );
    }

    yield BlockShape(
      'Snowman',
      _box(5, 8, 5, (x, y, z) {
        final (cy, r) = y < 4 ? (1.5, 2.6) : (5.2, 2.0);
        final dx = x - 2, dy = y - cy, dz = z - 2;
        return dx * dx + dy * dy + dz * dz <= r * r;
      }),
    );
    yield BlockShape(
      'Gift',
      _box(5, 6, 5, (x, y, z) => y < 5 || x == 2 || z == 2),
    );
    yield BlockShape(
      'Bridge',
      _box(7, 5, 3, (x, y, z) {
        if (y == 4) return z != 1;
        return y >= 2 || x <= 1 || x >= 5;
      }),
    );
    yield BlockShape(
      'Skyline',
      _box(6, 8, 6, (x, y, z) => y <= const [4, 7, 2, 5, 7, 3][x] - z ~/ 2),
    );
  }

  /// How many steps ([x], [z]) is in from the edge of an [n] by [n] square.
  static int _ring(int x, int z, int n) =>
      [x, z, n - 1 - x, n - 1 - z].reduce(min);

  // —— Shapes nobody has seen before ——

  /// A mirrored figure of about [target] cells, grown at random from a core.
  ///
  /// Mirroring is what makes it look made rather than spilled; every cell is
  /// attached to one already there, so it is always in one piece.
  static BlockShape sculpt(Random rng, int target) {
    const half = 3;
    const deep = 2;
    final tall = min(maxHeight, 4 + target ~/ 30);
    final cells = <Cell3>{};
    // One quarter is grown, and shows up in all four when both ways mirror.
    final bothWays = rng.nextBool();
    void add(int x, int y, int z) {
      for (final sx in const [1, -1]) {
        for (final sz in bothWays ? const [1, -1] : const [1]) {
          cells.add((x * sx, y, z * sz));
        }
      }
    }

    for (var y = 0; y < tall; y++) {
      add(0, y, 0);
      add(1, y, 0);
    }
    var guard = 0;
    while (cells.length < target && guard++ < 6000) {
      final (x, y, z) = cells.elementAt(rng.nextInt(cells.length));
      final d = Direction3.values[rng.nextInt(6)];
      final (nx, ny, nz) = d.from((x, y, z));
      if (nx.abs() > half || nz.abs() > deep) continue;
      if (ny < 0 || ny >= tall) continue;
      if (cells.contains((nx, ny, nz))) continue;
      // Prefer spots with company, or it grows whiskers instead of a body.
      final company = Direction3.values
          .where((d) => cells.contains(d.from((nx, ny, nz))))
          .length;
      if (company < 2 && rng.nextDouble() < 0.8) continue;
      add(nx.abs(), ny, bothWays ? nz.abs() : nz);
    }
    final first = _firstNames[rng.nextInt(_firstNames.length)];
    final last = _lastNames[rng.nextInt(_lastNames.length)];
    return BlockShape('$first $last', cells);
  }

  static const _firstNames = [
    'Ancient',
    'Lost',
    'Silent',
    'Crystal',
    'Neon',
    'Cosmic',
    'Frozen',
    'Hidden',
    'Golden',
    'Thunder',
    'Lunar',
    'Iron',
  ];
  static const _lastNames = [
    'Totem',
    'Idol',
    'Golem',
    'Relic',
    'Shrine',
    'Beacon',
    'Guardian',
    'Mask',
    'Engine',
    'Crest',
    'Throne',
    'Monolith',
  ];
}
