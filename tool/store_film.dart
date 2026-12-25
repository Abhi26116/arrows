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

  /// What the game played and at which frame, a line each.
  final _heard = StringBuffer();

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

  /// The game plays the sound in [file] now.
  void hear(String file) => _heard.writeln('$_frames $file');

  /// Fades the caption to [text], or away.
  void say(String? text) =>
      _overlay.value = _overlay.value.copy(text: text, clear: text == null);

  /// Puts the caption [text] there from one frame to the next.
  void cut(String text) =>
      _overlay.value = _overlay.value.copy(text: text, shown: 1);

  /// Lets [frames] frames go by without filming them.
  Future<void> pass(int frames) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(filmFrame);
    }
  }

  /// Goes up close to [what], from the next frame on.
  Future<void> closeUp(Finder what) async {
    _overlay.value = _overlay.value.copy(focus: tester.getCenter(what));
    await tester.pump();
  }

  /// Goes back, over the frames that follow, until all of it is in view.
  void pullBack() => _overlay.value = _overlay.value.copy(backing: true);

  /// The pieces that were tapped too early, on purpose.
  final _early = <int>{};

  /// Taps a block that cannot leave yet, which costs a heart.
  Future<void> tapWrongBlock(int frames) async {
    final session = tester.widget<BlockBoard>(find.byType(BlockBoard)).session;
    final block = findBlock(tester, session, wrong: true, not: _early);
    if (block == null) fail('No block to get wrong');
    _early.add(block.id);
    await tester.tapAt(block.at);
    await _touch(block.at);
    await roll(frames);
    expect(session.mistakes, _early.length);
  }

  /// The same for a flat board: the longest arrow that is not free.
  Future<void> tapWrongArrow(int frames) async {
    final session = tester.widget<GameBoard>(find.byType(GameBoard)).session;
    final c = session.controller;
    final free = c.clearableArrowIds();
    final id =
        [
          for (final id in c.arrows.keys)
            if (!free.contains(id) && !_early.contains(id)) id,
        ].reduce((a, b) {
          final (longA, longB) = (
            c.arrows[a]!.cells.length,
            c.arrows[b]!.cells.length,
          );
          return longB > longA ? b : a;
        });
    _early.add(id);
    final at = nextArrow(tester, session, id: id);
    await tester.tapAt(at);
    await _touch(at);
    await roll(frames);
    expect(session.mistakes, _early.length);
  }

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

  /// Takes the whole shape apart, a block every [move] frames and the first
  /// [rush] twice as fast. Turns it after every [turnAfter] of them, and
  /// whenever there is none in reach. Goes back from a close-up after [close].
  Future<void> solveBlocks({
    int move = 9,
    int turnAfter = 14,
    int rush = 0,
    int close = 0,
  }) async {
    final session = tester.widget<BlockBoard>(find.byType(BlockBoard)).session;
    var sinceTurn = 0;
    var sent = 0;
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
      // With a rush the clip opens on a block that is already on its way.
      if (sent == 0 && rush > 0) await pass(5);
      await roll(sent < rush ? (move / 2).ceil() : move);
      sinceTurn++;
      if (++sent == close) pullBack();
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
    expect(mistakes, _early.length);
    final run = tester.widget<ComboBadge>(find.byType(ComboBadge)).count;
    expect(run, pieces, reason: 'filming was too slow, film fewer at once');
  }

  /// Sends [count] arrows off, or all but [leave], in [frames] frames each.
  /// Goes back from a close-up after [close] of them.
  Future<void> tapArrows(
    int? count, {
    int leave = 0,
    int close = 0,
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
      if (session.cleared == close) pullBack();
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
      if (_heard.isNotEmpty) {
        await File('$out.sounds').writeAsString('$_heard');
      }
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
    this.focus,
    this.near = 0,
    this.backing = false,
  });

  final String? text;

  /// How far the caption has faded in, 0 to 1.
  final double shown;
  final bool leaving;
  final Offset? touch;

  /// Seconds since the finger came down, or since it let go.
  final double touchAge;
  final bool held;

  /// What the camera went up close to, and how close it still is, 1 to 0.
  final Offset? focus;
  final double near;
  final bool backing;

  FilmOverlay copy({
    String? text,
    double? shown,
    bool clear = false,
    Offset? touch,
    bool? held,
    Offset? focus,
    bool? backing,
  }) => FilmOverlay(
    text: text ?? this.text,
    shown: shown ?? this.shown,
    leaving: clear || (leaving && text == null),
    touch: touch ?? this.touch,
    touchAge: touch == null ? touchAge : 0,
    held: held ?? this.held,
    focus: focus ?? this.focus,
    near: focus == null ? near : 1,
    backing: backing ?? (focus == null && this.backing),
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
      focus: focus,
      near: backing ? (near - s / 0.55).clamp(0.0, 1.0) : near,
      backing: backing,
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
