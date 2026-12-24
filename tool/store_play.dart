// What the store image and video tools share: the saved game they start from,
// and playing the boards the way a finger would.
import 'dart:convert';

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/logic/game_controller.dart';
import 'package:arrows_game/logic/rewards.dart';
import 'package:arrows_game/models/block_arrow.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/block_camera.dart';
import 'package:arrows_game/widgets/game_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The day the shots are taken on. Fixed, so that running this again gives the
/// same calendar and the same missions.
final storeToday = DateTime(2026, 12, 24, 9, 41);

/// How far the player in the shots has come: well on the way, with plenty
/// ahead.
const storeLevel = 56;
const storeLevel3d = 106;

Map<String, Object> _progress() {
  final today = dayKey(storeToday);
  return {
    'seen_how_to': true,
    'entitlement_remove_ads': true,
    'settings_sound': false,
    'settings_haptics': false,
    'settings_show_grid': false,
    'theme_id': 'midnight',
    'max_unlocked_level': storeLevel,
    for (var i = 1; i < storeLevel; i++) 'level_stars_$i': i % 7 == 0 ? 2 : 3,
    'max_unlocked_level_3d': storeLevel3d,
    for (var i = 1; i < storeLevel3d; i++)
      'level_stars_3d_$i': i % 9 == 0 ? 2 : 3,
    // Eighteen days in a row up to yesterday, and a week before that. Today's
    // board is still to be played.
    'daily_history': jsonEncode([
      for (var i = 1; i <= 23; i++)
        if (i != 19)
          {
            'date': dayKey(daysBefore(storeToday, i)),
            'stars': i % 5 == 0 ? 2 : 3,
          },
    ]),
    'coins': 1240,
    'bonus_hints': 6,
    'gift_date': today,
    'gift_index': 4,
    // One mission ready to collect, one under way.
    'missions_date': today,
    'missions_progress': ['3', '3', '0'],
    'missions_claimed': <String>[],
    // Leaves the chest most of the way to its next thirty stars.
    'star_chests_opened': 15,
  };
}

/// How long after the last tap a shot is taken: the piece is well on its way
/// out, its sparks are still bright and the combo is at its largest.
const midFlight = Duration(milliseconds: 290);

/// Long enough for a piece to be gone and its combo number with it.
const settled = Duration(milliseconds: 1300);

/// Lets [length] pass frame by frame. The boards move by a little each frame
/// however long it took, so one long pump would not get them there.
Future<void> _run(WidgetTester tester, Duration length) async {
  const frame = Duration(milliseconds: 16);
  for (var t = Duration.zero; t < length; t += frame) {
    await tester.pump(frame);
  }
}

/// Sends [count] blocks off the way a finger would and stops while the last
/// one is still on its way up.
Future<void> playBlocks(WidgetTester tester, int count) async {
  final session = tester.widget<BlockBoard>(find.byType(BlockBoard)).session;
  // The shape swings into place first, and a tap before that lands elsewhere.
  await _run(tester, const Duration(seconds: 3));
  for (var n = 1; n <= count; n++) {
    final at = nextBlock(tester, session, up: n == count);
    if (at == null) fail('No block in reach after ${n - 1}');
    await tester.tapAt(at);
    await _run(tester, n == count ? midFlight : settled);
  }
  expect(session.mistakes, 0);
}

/// Where to tap for the highest free block, or the highest that leaves [up].
/// [yaw] and [pitch] ask what there would be after turning it that far.
Offset? nextBlock(
  WidgetTester tester,
  BlockSession session, {
  bool up = false,
  double yaw = 0,
  double pitch = 0,
}) {
  final box = tester.renderObject<RenderBox>(find.byType(BlockBoard));
  final look = tester.widget<BlockBoard>(find.byType(BlockBoard)).look!.value;
  final camera = BlockCamera.fit(
    session.level,
    box.size,
    yaw: look.dx + yaw,
    pitch: (look.dy + pitch).clamp(-BlockCamera.maxPitch, BlockCamera.maxPitch),
  );
  final cells = [for (final b in session.blocks) ...b.cells];
  bool hits(Offset at, int id) {
    final hit = camera.pick(at, cells);
    return hit != null && session.blockIdAt(hit) == id;
  }

  Offset? best;
  for (final id in session.clearableIds()) {
    final block = session.block(id)!;
    if (up && block.direction != Direction3.up) continue;
    for (final c in block.cells) {
      for (final side in Direction3.values) {
        if (session.blockIdAt(side.from(c)) != null) continue;
        final at = camera.project(
          c.$1 + side.dx * 0.5,
          c.$2 + side.dy * 0.5,
          c.$3 + side.dz * 0.5,
        );
        // Well inside its face, so that no neighbour takes the tap.
        if (![
          Offset.zero,
          for (final d in const [Offset(7, 0), Offset(0, 7)]) ...[d, -d],
        ].every((d) => hits(at + d, id))) {
          continue;
        }
        if (best == null || at.dy < best.dy) best = at;
      }
    }
  }
  return best == null ? null : box.localToGlobal(best);
}

/// The same for a flat board. [end] is how long after the last tap to stop.
Future<void> playArrows(
  WidgetTester tester,
  int count, {
  required Duration end,
}) async {
  final session = tester.widget<GameBoard>(find.byType(GameBoard)).session;
  for (var n = 1; n <= count; n++) {
    await tester.tapAt(nextArrow(tester, session));
    await _run(tester, n == count ? end : settled);
  }
  expect(session.mistakes, 0);
}

/// Where to tap for the next free arrow of a flat board.
Offset nextArrow(WidgetTester tester, PlaySession session) {
  final c = session.controller;
  final (row, col) = c.arrows[c.clearableArrowIds().first]!.cells.first;
  final box = tester.renderObject<RenderBox>(
    find.descendant(
      of: find.byType(GameBoard),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.foregroundPainter != null,
      ),
    ),
  );
  final area = session.area;
  final cell = box.size.width / area.cols;
  return box.localToGlobal(
    Offset((col - area.left + 0.5) * cell, (row - area.top + 0.5) * cell),
  );
}

/// Starts the app from the saved game above.
Future<void> loadStoreProgress() async {
  // These files are tests in everything but location, so the analyser's
  // "only in tests" rule does not apply.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(_progress());
  AppStore.instance.clock = () => storeToday;
  await AppStore.instance.init();
  await ThemeController.instance.load();
}

/// Taps make sounds, and there is no player to make them on. It is reached
/// even with the sound switched off.
void muteSounds() {
  for (final channel in const [
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(channel), (_) async => null);
  }
}

/// Each sound player also listens on a channel of its own with a random name,
/// which cannot be mocked ahead of time. Lets that one error pass until the
/// end of the test.
void ignoreMissingPlugins() {
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is! MissingPluginException) report?.call(details);
  };
  addTearDown(() => FlutterError.onError = report);
}
