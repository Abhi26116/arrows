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
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/main.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/daily_history_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/theme/app_theme.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/game_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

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

/// 30fps, which is what the App Store expects.
const _frame = Duration(microseconds: 1000000 ~/ 30);

/// The time between two taps. The flat board takes no tap while an arrow is
/// still flying, for 320ms.
const _move = 12;

/// In the order they are shown. Together, less the dissolves between them,
/// they have to stay under the 30 seconds a preview may last.
final _scenes = <String, Future<void> Function(_Film)>{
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

  testWidgets('record $_scene', timeout: const Timeout(Duration(minutes: 10)),
      (tester) async {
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
    tester.view.physicalSize = size * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);

    final film = _Film(tester, ratio);
    await scene(film);
    await film.finish();
    // Whatever is still moving goes with the screen it was on.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}

/// The camera: puts screens up, plays them, and hands every frame to ffmpeg.
class _Film {
  _Film(this.tester, this.ratio);

  final WidgetTester tester;
  final double ratio;

  final _canvas = GlobalKey();
  final _overlay = ValueNotifier<_Over>(const _Over());
  Process? _encoder;
  late Future<String> _complaints;
  var _screens = 0;
  var _frames = 0;

  /// Shows [screen] and lets its first [skip] frames pass unfilmed.
  Future<void> open(Widget screen, {int skip = 0}) async {
    _screens++;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _canvas,
        child: MaterialApp(
          key: ValueKey(_screens),
          theme: AppTheme.dark,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => Stack(
            fit: StackFit.expand,
            children: [
              // The wrapper the real app installs — without it the iPad
              // recording would show a phone-sized interface.
              TabletScale(child: child!),
              IgnorePointer(child: _Overlay(_overlay)),
            ],
          ),
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < skip; i++) {
      await tester.pump(_frame);
    }
  }

  /// Fades the caption to [text], or away.
  void say(String? text) =>
      _overlay.value = _overlay.value.copy(text: text, clear: text == null);

  /// Films [frames] frames. [each] runs before every one with how far along
  /// it is, and [speed] makes the time between them longer.
  Future<void> roll(
    int frames, {
    double speed = 1,
    FutureOr<void> Function(double t)? each,
  }) async {
    for (var i = 1; i <= frames; i++) {
      await each?.call(i / frames);
      await tester.pump(_frame * speed);
      _overlay.value = _overlay.value.older(_frame);
      await tester.pump();
      await _shoot();
    }
  }

  Future<void> _touch(Offset at, {bool held = false}) async =>
      _overlay.value = _overlay.value.copy(touch: at, held: held);

  /// Sends [count] blocks off, one after another.
  Future<void> tapBlocks(int count) async {
    final session = tester.widget<BlockBoard>(find.byType(BlockBoard)).session;
    for (var n = 0; n < count; n++) {
      final at = nextBlock(tester, session);
      if (at == null) fail('No block in reach');
      await tester.tapAt(at);
      await _touch(at);
      await roll(_move);
    }
    expect(session.mistakes, 0);
  }

  /// Sends [count] arrows off, or all but [leave], in [frames] frames each.
  Future<void> tapArrows(int? count, {int leave = 0, int frames = _move}) async {
    final session = tester.widget<GameBoard>(find.byType(GameBoard)).session;
    var n = 0;
    while (count == null
        ? session.controller.arrows.length > leave
        : n++ < count) {
      final before = session.controller.arrows.length;
      final at = nextArrow(tester, session);
      await tester.tapAt(at);
      if (frames == _move) await _touch(at);
      // The flight begins with the first frame after the tap.
      await tester.pump();
      await roll(frames, speed: _move / frames);
      if (session.controller.arrows.length != before - 1) {
        fail('The tap at $at did nothing, $before arrows left');
      }
    }
    expect(session.mistakes, 0);
  }

  /// Drags a finger across the shape by [way].
  Future<void> drag(Offset way, int frames) async {
    final board = tester.getRect(find.byType(BlockBoard));
    // Beside the shape's middle, and far enough in to have room either way.
    final from = board.center + Offset(-way.dx / 2, board.height * 0.24);
    final finger = await tester.startGesture(from);
    var at = from;
    await roll(
      frames,
      each: (t) async {
        final next = from + way * Curves.easeInOut.transform(t);
        await finger.moveBy(next - at, timeStamp: _frame * _frames);
        at = next;
        await _touch(at, held: true);
      },
    );
    await finger.up();
    await _touch(at);
  }

  Future<void> _shoot() async {
    final boundary =
        _canvas.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // Reading the picture back and the pipe both need real time to run in.
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = await image.toByteData();
      final encoder = _encoder ??= await _start(image.width, image.height);
      image.dispose();
      encoder.stdin.add(data!.buffer.asUint8List());
      await encoder.stdin.flush();
    });
    _frames++;
  }

  /// Without loss: the joined film is compressed once, at the end.
  Future<Process> _start(int width, int height) async {
    final process = await Process.start('ffmpeg', [
      ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...['-s', '${width}x$height', '-r', '30', '-i', '-'],
      ...['-c:v', 'libx264rgb', '-qp', '0', '-preset', 'ultrafast', _out],
    ]);
    _complaints = process.stderr.transform(utf8.decoder).join();
    return process;
  }

  Future<void> finish() async {
    await tester.runAsync(() async {
      await _encoder!.stdin.close();
      final code = await _encoder!.exitCode;
      if (code != 0) fail('ffmpeg: ${await _complaints}');
    });
    // ignore: avoid_print
    print('$_device $_scene: $_frames frames');
  }
}

/// What lies over the app: the caption, and where the finger is.
@immutable
class _Over {
  const _Over({
    this.text,
    this.shown = 0,
    this.leaving = false,
    this.touch,
    this.touchAge = 0,
    this.held = false,
  });

  final String? text;

  /// How far the caption has faded in, 0 to 1.
  final double shown;
  final bool leaving;
  final Offset? touch;

  /// Seconds since the finger came down, or since it let go.
  final double touchAge;
  final bool held;

  _Over copy({String? text, bool clear = false, Offset? touch, bool? held}) =>
      _Over(
        text: text ?? this.text,
        shown: shown,
        leaving: clear || (leaving && text == null),
        touch: touch ?? this.touch,
        touchAge: touch == null ? touchAge : 0,
        held: held ?? this.held,
      );

  _Over older(Duration by) {
    final s = by.inMicroseconds / Duration.microsecondsPerSecond;
    return _Over(
      text: text,
      shown: (shown + (leaving ? -s : s) / 0.3).clamp(0.0, 1.0),
      leaving: leaving,
      touch: touch,
      touchAge: held ? 0 : touchAge + s,
      held: held,
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay(this.over);

  final ValueNotifier<_Over> over;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Type scales with the shorter side, as the app itself does on a tablet.
    final unit = TabletScale.scaleFor(size) * (size.width < 600 ? 1 : 1.2);
    // A tablet has the width to say it in one line, and a shape that comes
    // much closer to the bottom edge.
    final oneLine = size.width >= 600;
    return ValueListenableBuilder<_Over>(
      valueListenable: over,
      builder: (context, now, _) => Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _TouchPainter(now, unit)),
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

/// A ring where the finger is, spreading and fading once it has let go.
class _TouchPainter extends CustomPainter {
  const _TouchPainter(this.now, this.unit);

  final _Over now;
  final double unit;

  static const _fade = 0.32;

  @override
  void paint(Canvas canvas, Size size) {
    final at = now.touch;
    if (at == null || now.touchAge >= _fade) return;
    final gone = now.touchAge / _fade;
    final radius = (20 + 16 * gone) * unit;
    canvas.drawCircle(
      at,
      radius,
      Paint()..color = Colors.white.withValues(alpha: 0.34 * (1 - gone)),
    );
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * unit
        ..color = Colors.white.withValues(alpha: 0.95 * (1 - gone)),
    );
  }

  @override
  bool shouldRepaint(_TouchPainter old) => old.now != now;
}
