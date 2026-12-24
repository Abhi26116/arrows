// The camera behind tool/app_preview.dart and tool/shorts.dart: it drives the
// screens the app ships and films whatever they draw, frame by frame.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/block_puzzle.dart';
import 'package:arrows_game/theme/app_theme.dart';
import 'package:arrows_game/widgets/block_board.dart';
import 'package:arrows_game/widgets/celebration.dart';
import 'package:arrows_game/widgets/game_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_play.dart';

/// 30fps, which is what the App Store expects.
const filmFrame = Duration(microseconds: 1000000 ~/ 30);

/// How far [BlockBoard] turns for every point dragged.
const _turnPerPixel = 0.0092;

/// The frames between two taps. The flat board takes no tap while an arrow is
/// still flying, for 320ms.
const filmMove = 12;

/// The camera: puts screens up, plays them, and hands every frame to ffmpeg.
class Film {
  Film(this.tester, this.size, this.ratio, this.out, this.dress) {
    tester.view.physicalSize = size * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
  }

  final WidgetTester tester;
  final Size size;
  final double ratio;

  /// The file to write, without loss: it is compressed once, at the end.
  final String out;

  /// Puts whatever belongs round and over the app.
  final Widget Function(Widget app, ValueNotifier<FilmOverlay> overlay) dress;

  final _canvas = GlobalKey();
  final _overlay = ValueNotifier<FilmOverlay>(const FilmOverlay());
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
          builder: (context, child) => dress(child!, _overlay),
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < skip; i++) {
      await tester.pump(filmFrame);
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
      await tester.pump(filmFrame * speed);
      _overlay.value = _overlay.value.older(filmFrame);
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
      await roll(filmMove);
    }
    expect(session.mistakes, 0);
  }

  /// Takes the whole shape apart, a block every [move] frames. Turns it after
  /// every [turnAfter] of them, and whenever there is none in reach.
  Future<void> solveBlocks({int move = 9, int turnAfter = 14}) async {
    final session = tester.widget<BlockBoard>(find.byType(BlockBoard)).session;
    var sinceTurn = 0;
    while (!session.isWon) {
      final at = sinceTurn < turnAfter ? nextBlock(tester, session) : null;
      if (at == null) {
        await drag(_wayToTurn(session), 13);
        await roll(3);
        sinceTurn = 0;
        continue;
      }
      await tester.tapAt(at);
      await _touch(at);
      await roll(move);
      sinceTurn++;
    }
    _expectOneRun(session.total, session.mistakes);
  }

  /// The shortest drag that brings a free block into reach, the same way round
  /// every time.
  Offset _wayToTurn(BlockSession session) {
    final box = tester.renderObject<RenderBox>(find.byType(BlockBoard));
    final scale =
        tester.getRect(find.byType(BlockBoard)).width / box.size.width;
    for (final pitch in const [0.0, 0.5, -0.5, -1.2]) {
      for (var yaw = -1.2; yaw > -6; yaw -= 0.4) {
        if (nextBlock(tester, session, yaw: yaw, pitch: pitch) == null) {
          continue;
        }
        return Offset(yaw, pitch) / _turnPerPixel * scale;
      }
    }
    fail('Stuck with ${session.remaining} blocks left');
  }

  /// The game ends a run of taps after a pause, and it goes by the real clock,
  /// which filming can fall behind. A clip where the count starts over in the
  /// middle shows something no player would see at that speed.
  void _expectOneRun(int pieces, int mistakes) {
    expect(mistakes, 0);
    final run = tester.widget<ComboBadge>(find.byType(ComboBadge)).count;
    expect(run, pieces, reason: 'filming was too slow, film fewer at once');
  }

  /// Sends [count] arrows off, or all but [leave], in [frames] frames each.
  Future<void> tapArrows(
    int? count, {
    int leave = 0,
    int frames = filmMove,
  }) async {
    final session = tester.widget<GameBoard>(find.byType(GameBoard)).session;
    var n = 0;
    while (count == null
        ? session.controller.arrows.length > leave
        : n++ < count) {
      final before = session.controller.arrows.length;
      final at = nextArrow(tester, session);
      await tester.tapAt(at);
      if (frames >= 6) await _touch(at);
      // The flight begins with the first frame after the tap.
      await tester.pump();
      await roll(frames, speed: filmMove / frames);
      if (session.controller.arrows.length != before - 1) {
        fail('The tap at $at did nothing, $before arrows left');
      }
    }
    _expectOneRun(session.cleared, session.mistakes);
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
        await finger.moveBy(next - at, timeStamp: filmFrame * _frames);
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

  Future<Process> _start(int width, int height) async {
    final process = await Process.start('ffmpeg', [
      ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...['-s', '${width}x$height', '-r', '30', '-i', '-'],
      ...['-c:v', 'libx264rgb', '-qp', '0', '-preset', 'ultrafast', out],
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
    print('$out: $_frames frames');
    // Whatever is still moving goes with the screen it was on.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }
}

/// What lies over the app: the caption, and where the finger is.
@immutable
class FilmOverlay {
  const FilmOverlay({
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

  FilmOverlay copy({
    String? text,
    bool clear = false,
    Offset? touch,
    bool? held,
  }) => FilmOverlay(
    text: text ?? this.text,
    shown: shown,
    leaving: clear || (leaving && text == null),
    touch: touch ?? this.touch,
    touchAge: touch == null ? touchAge : 0,
    held: held ?? this.held,
  );

  FilmOverlay older(Duration by) {
    final s = by.inMicroseconds / Duration.microsecondsPerSecond;
    return FilmOverlay(
      text: text,
      shown: (shown + (leaving ? -s : s) / 0.3).clamp(0.0, 1.0),
      leaving: leaving,
      touch: touch,
      touchAge: held ? 0 : touchAge + s,
      held: held,
    );
  }
}

/// A ring where the finger is, spreading and fading once it has let go.
class TouchPainter extends CustomPainter {
  const TouchPainter(this.now, this.unit);

  final FilmOverlay now;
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
  bool shouldRepaint(TouchPainter old) => old.now != now;
}
