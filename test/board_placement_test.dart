import 'package:arrows_game/screens/game_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [placeBoard] gets the space under the progress bar — these sizes are what
/// that space measures on the devices named.
void main() {
  test('a tall phone gets its board midway between header and buttons', () {
    const space = Size(402, 669); // iPhone 15-class
    final board = placeBoard(space);
    expect(board.side, 394);
    expect(board.top, (space.height - 120 - board.side) / 2);
  });

  test('a short phone does the same without shrinking the board', () {
    const space = Size(375, 538); // iPhone SE
    final board = placeBoard(space);
    // Still as wide as the screen allows.
    expect(board.side, 367);
    expect(space.height - 120 - board.top - board.side, board.top);
  });

  test('a landscape tablet uses its full height, beside the buttons', () {
    const space = Size(976, 586); // iPad Pro 12.9", landscape
    final board = placeBoard(space);
    expect(board.side, 578);
    expect(board.top, 4);
  });
}
