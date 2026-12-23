import '../models/block_arrow.dart';
import 'game_controller.dart' show MoveResult, PlaySession;

class BlockMove {
  const BlockMove(this.result, {this.gap = 0, this.blockerId});

  final MoveResult result;

  /// Free cells between the tip and whatever stops it — how far a blocked
  /// block travels before it hits.
  final int gap;
  final int? blockerId;
}

/// A 3D board in play: which blocks are left, and the hearts.
///
/// The rule is the 2D one. A block leaves when every cell in front of its tip,
/// out to the edge of the box, is empty; a blocked tap costs a heart. Taking a
/// block out only ever frees others, so no order of legal moves can strand a
/// board that was solvable to begin with.
class BlockSession {
  BlockSession(this.level) {
    reset();
  }

  final BlockLevel level;
  final Map<int, BlockArrow> _blocks = {};
  final Map<Cell3, int> _cells = {};

  int moves = 0;
  int mistakes = 0;

  int get total => level.blocks.length;
  int get remaining => _blocks.length;
  int get cleared => total - remaining;
  double get progress => total == 0 ? 1 : cleared / total;
  bool get isWon => _blocks.isEmpty;

  int get lives =>
      (PlaySession.maxLives - mistakes).clamp(0, PlaySession.maxLives);
  bool get isOutOfLives => lives <= 0;

  Iterable<BlockArrow> get blocks => _blocks.values;
  BlockArrow? block(int id) => _blocks[id];
  int? blockIdAt(Cell3 cell) => _cells[cell];

  void reset() {
    _blocks.clear();
    _cells.clear();
    for (final b in level.blocks) {
      _blocks[b.id] = b;
      for (final c in b.cells) {
        _cells[c] = b.id;
      }
    }
    moves = 0;
    mistakes = 0;
  }

  /// What tapping block [id] would do, without doing it.
  BlockMove preview(int id) {
    final block = _blocks[id];
    if (block == null) return const BlockMove(MoveResult.invalid);
    var gap = 0;
    var cell = block.direction.from(block.tip);
    while (level.contains(cell)) {
      final hit = _cells[cell];
      if (hit != null) {
        return BlockMove(MoveResult.blocked, gap: gap, blockerId: hit);
      }
      gap++;
      cell = block.direction.from(cell);
    }
    return BlockMove(MoveResult.cleared, gap: gap);
  }

  BlockMove tap(int id) {
    final move = preview(id);
    if (move.result == MoveResult.cleared) {
      for (final c in _blocks.remove(id)!.cells) {
        _cells.remove(c);
      }
      moves++;
    } else if (move.result == MoveResult.blocked) {
      mistakes++;
    }
    return move;
  }

  List<int> clearableIds() => [
    for (final id in _blocks.keys)
      if (preview(id).result == MoveResult.cleared) id,
  ];

  /// Gives a heart back (rewarded-ad continue).
  void grantLife() {
    if (mistakes > 0) mistakes--;
  }
}
