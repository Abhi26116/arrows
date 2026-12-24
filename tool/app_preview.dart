// Records one scene of the App Store app preview. tool/app_preview.sh is what
// you actually run: it records every scene for both devices, side by side, and
// joins them.
//
//   flutter test tool/app_preview.dart --dart-define=SCREENSHOT_MODE=true \
//     --dart-define=DEVICE=iphone --dart-define=SCENE=cube \
//     --dart-define=OUT=/path/to/cube.mkv
//
// Nothing here is faked: it drives the screens the app ships, taps pieces the
// game reports as free, turns the shape by dragging it, and films whatever the
// widget tree draws. Only the captions and the rings that show the taps are
// laid over it. The one thing sped up is the middle of the flat board.

import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/main.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/daily_history_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_film.dart';
import 'store_fonts.dart';
import 'store_play.dart';

const _device = String.fromEnvironment('DEVICE', defaultValue: 'iphone');
const _scene = String.fromEnvironment('SCENE');
const _out = String.fromEnvironment('OUT');

/// Real device sizes, so each preview is laid out exactly as that device would
/// lay it out. The pixel ratios then land each recording on the App Store's
/// preview size: 886x1920 for a 6.5"/6.7" iPhone and 1200x1600 for a 12.9"
/// iPad, which comes out a pixel tall and is cropped when it is joined.
const _sizes = <String, (Size, double)>{
  'iphone': (Size(443, 960), 2.0),
  'ipad': (Size(1024, 1366), 1200 / 1024),
};

/// In the order they are shown. Together, less the dissolves between them,
/// they have to stay under the 30 seconds a preview may last.
final _scenes = <String, Future<void> Function(Film)>{
  // The 3D board, from the moment it comes together: taps, a turn, more taps.
  'cube': (film) async {
    await film.open(const BlockGameScreen(levelId: 10), skip: 12);
    film.say('Take the cube\napart');
    await film.roll(36);
    await film.tapBlocks(3);
    film.say(null);
    await film.tapBlocks(1);
    await film.drag(const Offset(-150, 0), 20);
    await film.roll(9);
    await film.tapBlocks(4);
    await film.drag(const Offset(120, -36), 18);
    await film.roll(9);
    await film.tapBlocks(4);
  },

  // The flat board, all the way to the win.
  'board': (film) async {
    await film.open(GameScreen(customLevel: LevelCatalog.byId(40)), skip: 10);
    film.say('Tap the arrow\nwith a clear path');
    await film.roll(14);
    await film.tapArrows(4);
    film.say(null);
    await film.tapArrows(2);
    await film.tapArrows(null, leave: 3, frames: 2);
    await film.tapArrows(3);
    await film.roll(66);
  },

  // A level each from different worlds, as they come together.
  'shapes': (film) async {
    film.say('3D levels that\nnever run out');
    for (final id in const [47, 28, 106, 55, 35]) {
      await film.tester.runAsync(() => BlockCatalog.prepare(id));
      await film.open(BlockGameScreen(levelId: id), skip: 16);
      await film.roll(24);
    }
  },

  // Only themes that are free or bought with coins: anything that takes a
  // purchase would have to say so on screen.
  'themes': (film) async {
    film.say('Neon themes\nto collect');
    for (final id in const ['ocean', 'candy', 'jungle', 'ember', 'electric']) {
      expect(GameThemes.byId(id).premium, isFalse);
      await AppStore.instance.buyTheme(id, 0);
      await ThemeController.instance.setTheme(id);
      await film.open(GameScreen(customLevel: LevelCatalog.byId(30)), skip: 30);
      await film.roll(15);
    }
  },

  'streak': (film) async {
    await film.open(const DailyHistoryScreen(), skip: 20);
    film.say('Keep your\nstreak burning');
    await film.roll(54);
  },

  'home': (film) async {
    await film.tester.runAsync(() => BlockCatalog.prepare(storeLevel3d));
    await film.open(const HomeScreen(), skip: 70);
    film.say('Something new\nevery day');
    await film.roll(84);
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('record $_scene', timeout: const Timeout(Duration(minutes: 10)), (
    tester,
  ) async {
    final scene = _scenes[_scene];
    if (scene == null) fail('SCENE must be one of ${_scenes.keys.join(", ")}');
    if (!_sizes.containsKey(_device)) {
      fail('DEVICE must be one of ${_sizes.keys.join(", ")}');
    }
    if (_out.isEmpty) fail('Pass --dart-define=OUT=<file.mkv>');

    muteSounds();
    ignoreMissingPlugins();
    await loadStoreFonts();
    await loadStoreProgress();

    final (size, ratio) = _sizes[_device]!;
    final film = Film(
      tester,
      size,
      ratio,
      _out,
      (app, overlay) => Stack(
        fit: StackFit.expand,
        children: [
          // The wrapper the real app installs — without it the iPad recording
          // would show a phone-sized interface.
          TabletScale(child: app),
          IgnorePointer(child: _Overlay(overlay)),
        ],
      ),
    );
    await scene(film);
    await film.finish();
  });
}

class _Overlay extends StatelessWidget {
  const _Overlay(this.over);

  final ValueNotifier<FilmOverlay> over;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Type scales with the shorter side, as the app itself does on a tablet.
    final unit = TabletScale.scaleFor(size) * (size.width < 600 ? 1 : 1.2);
    // A tablet has the width to say it in one line, and a shape that comes
    // much closer to the bottom edge.
    final oneLine = size.width >= 600;
    return ValueListenableBuilder<FilmOverlay>(
      valueListenable: over,
      builder: (context, now, _) => Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: TouchPainter(now, unit)),
          if (now.text case final text? when now.shown > 0)
            Opacity(
              opacity: Curves.easeOut.transform(now.shown),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  height: (oneLine ? 170 : 300) * unit,
                  alignment: Alignment.bottomCenter,
                  padding: EdgeInsets.only(bottom: (oneLine ? 34 : 54) * unit),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000008),
                        Color(0xD9000008),
                        Color(0xF5000008),
                      ],
                      stops: [0, 0.48, 1],
                    ),
                  ),
                  child: Transform.translate(
                    offset: Offset(0, 14 * unit * (1 - now.shown)),
                    child: Text(
                      oneLine ? text.replaceAll('\n', ' ') : text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontVariations: const [FontVariation('wght', 800)],
                        fontWeight: FontWeight.w800,
                        fontSize: 40 * unit,
                        height: 1.08,
                        letterSpacing: -1.1 * unit,
                        color: Colors.white,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
