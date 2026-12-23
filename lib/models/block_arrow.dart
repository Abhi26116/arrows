/// A cell in the 3D lattice. x runs right, y runs up, z runs toward the player
/// when the shape is in its starting position.
typedef Cell3 = (int x, int y, int z);

enum Direction3 {
  right(1, 0, 0),
  left(-1, 0, 0),
  up(0, 1, 0),
  down(0, -1, 0),
  front(0, 0, 1),
  back(0, 0, -1);

  const Direction3(this.dx, this.dy, this.dz);

  final int dx;
  final int dy;
  final int dz;

  /// 0 for x, 1 for y, 2 for z.
  int get axis => index ~/ 2;

  /// +1 or -1 along [axis].
  int get sign => index.isEven ? 1 : -1;

  Direction3 get opposite => values[index ^ 1];

  Cell3 from(Cell3 cell, [int steps = 1]) =>
      (cell.$1 + dx * steps, cell.$2 + dy * steps, cell.$3 + dz * steps);
}

/// One block of the 3D mode: a straight bar of cells with an arrow on it.
///
/// The same piece as the 2D game's arrow, one dimension up. [tip] is the cell
/// at the arrowhead, the body runs [length] cells back from it, and the whole
/// bar slides out along [direction] when nothing stands in front of the tip.
class BlockArrow {
  BlockArrow({
    required this.id,
    required this.tip,
    required this.direction,
    this.length = 1,
  }) : assert(length >= 1);

  final int id;
  final Cell3 tip;
  final Direction3 direction;
  final int length;

  /// Every cell the block occupies, tip first.
  late final List<Cell3> cells = List.unmodifiable([
    for (var i = 0; i < length; i++) direction.from(tip, -i),
  ]);
}

/// A 3D level: some blocks inside a [sizeX] by [sizeY] by [sizeZ] box.
class BlockLevel {
  const BlockLevel({
    required this.id,
    required this.sizeX,
    required this.sizeY,
    required this.sizeZ,
    required this.blocks,
    required this.label,
    this.difficulty = 'Easy',
  });

  final int id;
  final int sizeX;
  final int sizeY;
  final int sizeZ;
  final List<BlockArrow> blocks;
  final String label;

  /// Easy / Medium / Hard / Expert, shown as the title like the 2D boards.
  final String difficulty;

  bool contains(Cell3 c) =>
      c.$1 >= 0 &&
      c.$1 < sizeX &&
      c.$2 >= 0 &&
      c.$2 < sizeY &&
      c.$3 >= 0 &&
      c.$3 < sizeZ;
}
