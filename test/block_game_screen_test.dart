import 'dart:io';
import 'dart:math';

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/logic/game_controller.dart';
import 'package:arrows_game/models/block_arrow.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/block_levels_screen.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/theme/app_theme.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/block_camera.dart';
import 'package:arrows_game/widgets/block_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {Locale? locale}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  theme: AppTheme.dark,
  home: home,
);

/// Longer than any slide, turn or spin takes. A shown hint pulses for ever,
/// so pumpAndSettle would not come back.
Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 90; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Where to tap to hit block [id] at the angle a level opens on, or null if it
/// is out of sight from there.
Offset? _whereIs(WidgetTester tester, BlockSession session, int id) {
  final rect = tester.getRect(find.byType(BlockBoard));
  final camera = BlockCamera.fit(
    session.level,
    rect.size,
    yaw: -0.62,
    pitch: 0.5,
  );
  final cells = [for (final b in session.blocks) ...b.cells];
  for (final c in session.block(id)!.cells) {
    for (final side in Direction3.values) {
      if (session.blockIdAt(side.from(c)) != null) continue;
      final at = camera.project(
        c.$1 + side.dx * 0.5,
        c.$2 + side.dy * 0.5,
        c.$3 + side.dz * 0.5,
      );
      final hit = camera.pick(at, cells);
      if (hit != null && session.blockIdAt(hit) == id) return rect.topLeft + at;
    }
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => SharedPreferences.setMockInitialValues({}));
  setUp(() async {
    await AppStore.instance.init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool('seen_how_to', true);
    await prefs.setBool('settings_sound', false);
    await prefs.setBool('settings_haptics', false);
  });

  void phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('a blocked block costs a heart and stays', (tester) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 1)));
    await _rest(tester);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));

    final session = BlockSession(BlockCatalog.byId(1));
    await tester.tapAt(_whereIs(tester, session, 0)!);
    await tester.pump();
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
    await _rest(tester);
    expect(find.text('0/3'), findsOneWidget);
  });

  testWidgets('clearing the shape wins, saves stars and opens the next level', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 1)));
    await _rest(tester);

    final session = BlockSession(BlockCatalog.byId(1));
    // Quicker than the animation: a tap must not have to wait for the block
    // before it to land.
    for (final id in [1, 2, 0]) {
      await tester.tapAt(_whereIs(tester, session, id)!);
      await tester.pump(const Duration(milliseconds: 40));
      expect(session.tap(id).result, MoveResult.cleared);
    }
    expect(find.text('3/3'), findsOneWidget);
    await _rest(tester);

    expect(find.text('CLEARED'), findsOneWidget);
    expect(AppStore.instance.starsFor3d(1), 3);
    expect(AppStore.instance.maxUnlocked3d, 2);
    // The 2D campaign is a separate count.
    expect(AppStore.instance.maxUnlocked, 1);
    expect(AppStore.instance.totalStars, 0);

    await tester.tap(find.text('Next'));
    await _rest(tester);
    expect(find.text('3D · LEVEL 2'), findsOneWidget);
  });

  testWidgets('three misses end the board and Retry brings it back', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 1)));
    await _rest(tester);
    final at = _whereIs(tester, BlockSession(BlockCatalog.byId(1)), 0)!;
    for (var i = 0; i < 3; i++) {
      await tester.tapAt(at);
      await _rest(tester);
    }
    expect(find.text('OUT OF HEARTS'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await _rest(tester);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
    expect(find.text('0/3'), findsOneWidget);
  });

  testWidgets('a drag turns the shape and never counts as a tap', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 4)));
    await _rest(tester);

    final session = BlockSession(BlockCatalog.byId(4));
    final centre = tester.getCenter(find.byType(BlockBoard));
    await tester.dragFrom(centre, const Offset(160, 0));
    await _rest(tester);
    expect(find.text('0/${session.total}'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));

    // Turned that far, a block that was in plain sight is no longer where it
    // was; the reset button puts it back.
    final id = session.clearableIds().firstWhere(
      (id) => _whereIs(tester, session, id) != null,
    );
    await tester.tap(find.byIcon(Icons.threed_rotation_rounded));
    await _rest(tester);
    await tester.tapAt(_whereIs(tester, session, id)!);
    await _rest(tester);
    expect(find.text('1/${session.total}'), findsOneWidget);
  });

  testWidgets('the first hint is free and shows a block that can be cleared', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 10)));
    await _rest(tester);
    await tester.tap(find.byIcon(Icons.lightbulb_outline_rounded));
    await tester.pump();
    final board = tester.widget<BlockBoard>(find.byType(BlockBoard));
    expect(board.hintId, isNotNull);
    expect(board.session.preview(board.hintId!).result, MoveResult.cleared);

    // Asking again while it is still showing does not use another one up.
    await tester.tap(find.byIcon(Icons.lightbulb_outline_rounded));
    await _rest(tester);
    expect(find.text('Out of hints'), findsNothing);
  });

  testWidgets('a hint out of sight turns the shape until it can be tapped', (
    tester,
  ) async {
    phone(tester);
    // Only the block at the back is free, and the plate hides it.
    final level = BlockLevel(
      id: 99,
      sizeX: 3,
      sizeY: 3,
      sizeZ: 2,
      label: 'Hidden',
      blocks: [
        BlockArrow(id: 0, tip: (1, 1, 0), direction: Direction3.back),
        for (var i = 0; i < 9; i++)
          BlockArrow(
            id: i + 1,
            tip: (i % 3, i ~/ 3, 1),
            direction: Direction3.front,
          ),
      ],
    );
    final session = BlockSession(level);
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox.square(
            dimension: 380,
            child: BlockBoard(
              session: session,
              onTapBlock: session.tap,
              onSettled: () {},
            ),
          ),
        ),
      ),
    );
    await _rest(tester);
    final state = tester.state<BlockBoardState>(find.byType(BlockBoard));
    expect(state.reveal([0]), 0);
    await _rest(tester);
    // It faces the player now, in the middle of the board or near it.
    await tester.tapAt(tester.getCenter(find.byType(BlockBoard)));
    expect(session.block(0), isNull);
    await _rest(tester);
  });

  testWidgets('3D levels open one at a time', (tester) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockLevelsScreen()));
    await tester.pump();
    // Once on its key and once on the card above the list.
    expect(find.text('LEVEL 1'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
    await AppStore.instance.completeLevel3d(1, stars: 2);
    await tester.pump();
    expect(find.text('LEVEL 2'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('3'), findsNothing);
    expect(find.text('2/30'), findsOneWidget);
  });

  testWidgets('the level list opens where the player is and never ends', (
    tester,
  ) async {
    phone(tester);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('max_unlocked_level_3d', 4567);
    await tester.pumpWidget(_app(const BlockLevelsScreen()));
    await tester.pump();
    expect(find.text('WORLD 457'), findsOneWidget);
    expect(find.text('4567'), findsOneWidget);
    await tester.fling(find.text('WORLD 457'), const Offset(0, -400), 6000);
    await _rest(tester);
    expect(find.text('WORLD 457'), findsNothing);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
  });

  testWidgets('there is always a next level', (tester) async {
    phone(tester);
    // The last of the fixed ones used to be the end.
    for (final id in const [10, 250]) {
      final session = BlockSession(BlockCatalog.byId(id));
      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(id),
          child: _app(BlockGameScreen(levelId: id)),
        ),
      );
      await _rest(tester);
      final board = tester.widget<BlockBoard>(find.byType(BlockBoard));
      while (!session.isWon) {
        final free = session.clearableIds().first;
        session.tap(free);
        expect(board.onTapBlock(free).result, MoveResult.cleared);
      }
      board.onSettled();
      await _rest(tester);
      expect(find.text('CLEARED'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await _rest(tester);
      expect(find.text('3D · LEVEL ${id + 1}'), findsOneWidget);
    }
  });

  testWidgets('a streak is counted out loud until a miss ends it', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 10)));
    await _rest(tester);
    final board = tester.widget<BlockBoard>(find.byType(BlockBoard));
    for (var i = 0; i < 4; i++) {
      board.onTapBlock(board.session.clearableIds().first);
    }
    await tester.pump();
    expect(find.text('×4'), findsOneWidget);
    board.onTapBlock(
      board.session.blocks
          .firstWhere(
            (b) => board.session.preview(b.id).result == MoveResult.blocked,
          )
          .id,
    );
    await tester.pump();
    expect(find.text('×4'), findsNothing);
    await _rest(tester);
  });

  testWidgets('with animations off nothing flies about', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
        child: _app(const BlockGameScreen(levelId: 1)),
      ),
    );
    await tester.pump();
    final board = tester.widget<BlockBoard>(find.byType(BlockBoard));
    final session = BlockSession(BlockCatalog.byId(1));
    for (final id in [1, 2, 0]) {
      session.tap(id);
      board.onTapBlock(id);
    }
    board.onSettled();
    await _rest(tester);
    expect(find.text('CLEARED'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a phone that cannot keep up gets the lighter look', (
    tester,
  ) async {
    phone(tester);
    bool plain() => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(BlockBoard),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter)
        .whereType<BlockPainter>()
        .single
        .plain;

    await tester.pumpWidget(_app(const BlockGameScreen(levelId: 40)));
    await _rest(tester);
    // One hiccup is not a slow phone.
    await tester.pump(const Duration(milliseconds: 400));
    expect(plain(), isFalse);

    tester.state<BlockBoardState>(find.byType(BlockBoard)).resetView();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 33));
      tester.state<BlockBoardState>(find.byType(BlockBoard)).resetView();
    }
    expect(plain(), isTrue);
    await _rest(tester);
  });

  test('no theme colours a block like its neighbours or like a hint', () {
    double apart(Color a, Color b) => sqrt(
      pow((a.r - b.r) * 255, 2) +
          pow((a.g - b.g) * 255, 2) +
          pow((a.b - b.b) * 255, 2),
    );
    for (final theme in GameThemes.all) {
      final colours = [
        for (var axis = 0; axis < 3; axis++) theme.blockColor(axis),
        theme.accent,
      ];
      for (var i = 0; i < colours.length; i++) {
        for (var j = i + 1; j < colours.length; j++) {
          expect(
            apart(colours[i], colours[j]),
            greaterThan(50),
            reason: '${theme.id}: $i and $j',
          );
        }
      }
    }
  });

  test('resetting progress clears both modes', () async {
    await AppStore.instance.completeLevel3d(1, stars: 3);
    await AppStore.instance.completeLevel(1, stars: 3);
    await AppStore.instance.resetProgress();
    expect(AppStore.instance.maxUnlocked3d, 1);
    expect(AppStore.instance.totalStars3d, 0);
    expect(AppStore.instance.totalStars, 0);
  });

  testWidgets('Home and the 3D board fit small phones in every language', (
    tester,
  ) async {
    // The stand-in font tests use is far wider than the real one.
    final font = File('assets/fonts/DMSans.ttf').readAsBytesSync();
    await (FontLoader(
      'DMSans',
    )..addFont(Future.value(font.buffer.asByteData()))).load();

    // An overflow is an exception, which fails the test by itself.
    for (final locale in AppLocalizations.supportedLocales) {
      phone(tester, const Size(360, 640));
      await tester.pumpWidget(_app(const HomeScreen(), locale: locale));
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text(lookupAppLocalizations(locale).nav3d),
        findsOneWidget,
      );

      phone(tester, const Size(320, 568));
      await tester.pumpWidget(_app(const BlockLevelsScreen(), locale: locale));
      await tester.pump();
      for (final level in const [1, 2, 3, 10, 333]) {
        await tester.pumpWidget(
          _app(
            BlockGameScreen(key: ValueKey('$locale$level'), levelId: level),
            locale: locale,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        // The longest tip must not squeeze the shape.
        expect(
          tester.getSize(find.byType(BlockBoard)).height,
          greaterThan(320 * 0.9),
          reason: '$locale level $level',
        );
      }
    }
  });
}
