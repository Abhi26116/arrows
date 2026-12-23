import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../logic/block_puzzle.dart';
import '../logic/game_controller.dart' show MoveResult;
import '../models/block_arrow.dart';
import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import 'block_camera.dart';
import 'block_effects.dart';
import 'block_painter.dart';

/// The 3D board: drag anywhere to turn it, tap a block to send it off.
///
/// It owns the view and every animation. The rules stay with the caller —
/// [onTapBlock] makes the move and hands back what happened, and the board
/// plays it out. Several blocks can be on their way at once, so a player who
/// can see the order never has to wait for the last one to land.
class BlockBoard extends StatefulWidget {
  const BlockBoard({
    super.key,
    required this.session,
    required this.onTapBlock,
    required this.onSettled,
    this.hintId,
    this.world,
    this.look,
  });

  final BlockSession session;
  final BlockMove Function(int blockId) onTapBlock;

  /// Called when the last block in motion has finished moving.
  final VoidCallback onSettled;
  final int? hintId;

  /// Lights the turntable under the shape. There is none without it.
  final BlockWorld? world;

  /// Told the angle the shape is seen from, yaw and pitch, as it changes.
  final ValueNotifier<Offset>? look;

  @override
  State<BlockBoard> createState() => BlockBoardState();
}

/// A block in motion: leaving, or bumping into what is in its way.
class _Slide {
  _Slide.leaving(this.block, this.distance)
    : blockerId = null,
      length = const Duration(milliseconds: 520);

  _Slide.bump(this.block, this.distance, this.blockerId)
    : length = Duration(milliseconds: 300 + (60 * distance).round());

  final BlockArrow block;
  final double distance;
  final int? blockerId;
  final Duration length;
  double t = 0;

  bool get leaving => blockerId == null;

  double get offset => leaving
      // Starts gently and picks up speed, so the eye can follow which block
      // it was before it goes.
      ? distance * t * t
      : distance * math.sin(math.pi * math.pow(t, 0.8));
}

class BlockBoardState extends State<BlockBoard>
    with SingleTickerProviderStateMixin {
  static const double _homeYaw = -0.62;
  static const double _homePitch = 0.5;

  /// Radians per logical pixel dragged. A swipe across a phone is half a turn.
  static const double _turnPerPixel = 0.0092;

  /// Farthest a near miss may land from a block and still count.
  static const double _tapSlack = 16;

  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier(0);
  Duration _last = Duration.zero;
  Size _size = Size.zero;

  double _yaw = _homeYaw;
  double _pitch = _homePitch;
  Offset _spin = Offset.zero;
  ({double yaw0, double pitch0, double yaw1, double pitch1, double t})? _turn;

  final List<_Slide> _slides = [];
  final BlockSparks _sparks = BlockSparks();

  /// Seconds since the shape started to come together, or null once it stands.
  double? _building = 0;
  double _pulse = 0;
  bool _calm = false;

  @override
  void initState() {
    super.initState();
    // Swing into place, which shows from the first moment that this is a
    // solid thing and not a picture.
    _yaw = _homeYaw - 1.1;
    _turnTo(_homeYaw, _homePitch);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(BlockBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      _slides.clear();
      _sparks.clear();
      _building = 0;
      _yaw = _homeYaw - 1.1;
      _turnTo(_homeYaw, _homePitch);
    }
    if (widget.hintId != null) _wake();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  // —— What the screen can ask for ——

  /// Back to the angle the level opened at.
  void resetView() => _turnTo(_homeYaw, _homePitch);

  /// Of [ids], the block easiest to point out: one already in view if there is
  /// one. Turns the shape when there is not, so that whichever is returned is
  /// on screen and can be tapped.
  int? reveal(List<int> ids) {
    if (ids.isEmpty || _size.isEmpty) return ids.firstOrNull;
    final here = _camera(_size);
    int? best;
    var most = 0.0;
    for (final id in ids) {
      final seen = visibility(widget.session, id, here);
      if (seen > most) {
        most = seen;
        best = id;
      }
    }
    if (best != null && most >= 0.5) return best;

    final id = best ?? ids.first;
    final view = bestView(widget.session, id, _size, from: _yaw);
    _turnTo(view.yaw, view.pitch);
    return id;
  }

  /// How much of block [id] can be seen and tapped through [camera], counted
  /// in face-on cell faces.
  @visibleForTesting
  static double visibility(BlockSession session, int id, BlockCamera camera) {
    final block = session.block(id);
    if (block == null) return 0;
    final cells = [for (final b in session.blocks) ...b.cells];
    var seen = 0.0;
    for (final cell in block.cells) {
      for (final side in Direction3.values) {
        final out = camera.turn((
          side.dx.toDouble(),
          side.dy.toDouble(),
          side.dz.toDouble(),
        )).$3;
        if (out < 0.15 || session.blockIdAt(side.from(cell)) != null) continue;
        final at = camera.project(
          cell.$1 + side.dx * 0.5,
          cell.$2 + side.dy * 0.5,
          cell.$3 + side.dz * 0.5,
        );
        final hit = camera.pick(at, cells);
        if (hit != null && session.blockIdAt(hit) == id) seen += out;
      }
    }
    return seen;
  }

  /// The angle that shows block [id] best, favouring those nearest [from].
  @visibleForTesting
  static ({double yaw, double pitch, double seen}) bestView(
    BlockSession session,
    int id,
    Size size, {
    double from = _homeYaw,
  }) {
    var best = (yaw: from, pitch: _homePitch, seen: 0.0);
    var bestScore = double.negativeInfinity;
    void look(double yaw, double pitch) {
      final seen = visibility(
        session,
        id,
        BlockCamera.fit(session.level, size, yaw: yaw, pitch: pitch),
      );
      if (seen == 0) return;
      final score = seen - 0.15 * (yaw - from).abs() - 0.1 * pitch.abs();
      if (score > bestScore) {
        bestScore = score;
        best = (yaw: yaw, pitch: pitch, seen: seen);
      }
    }

    // Easy angles first. A block at the bottom of a shaft may only show from
    // almost straight above it, which the finer sweep is there to find.
    for (var i = -6; i < 6; i++) {
      for (final pitch in const [-0.9, -0.45, 0.0, 0.45, 0.9]) {
        look(from + i * math.pi / 6, pitch);
      }
    }
    if (best.seen > 0) return best;
    for (var i = -36; i < 36; i++) {
      for (var j = -11; j <= 11; j++) {
        look(from + i * math.pi / 36, BlockCamera.maxPitch * j / 11);
      }
    }
    return best;
  }

  // —— Animation ——

  void _turnTo(double yaw, double pitch) {
    _spin = Offset.zero;
    // The short way round.
    final delta = (yaw - _yaw + math.pi) % (2 * math.pi) - math.pi;
    _turn = (
      yaw0: _yaw,
      pitch0: _pitch,
      yaw1: _yaw + delta,
      pitch1: pitch,
      t: 0,
    );
    _wake();
  }

  /// How long the shape takes to come together, and how far a layer falls.
  static const double _layerDelay = 0.075, _layerFall = 0.42, _fallFrom = 6;

  /// How far above its place [block] is, [since] seconds after the shape
  /// started to come together. The layers come down one after another from the
  /// bottom, so a block never passes one that is under it.
  @visibleForTesting
  static double liftAt(BlockArrow block, double since) {
    var low = block.tip.$2;
    if (block.direction == Direction3.up) low -= block.length - 1;
    final t = ((since - low * _layerDelay) / _layerFall).clamp(0.0, 1.0);
    return _fallFrom * (1 - Curves.easeOutCubic.transform(t));
  }

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  /// Set once this phone has shown that it cannot draw the full look smoothly.
  /// It holds for every board after that, so that it only stutters once.
  static bool _slowPhone = false;
  int _lateFrames = 0;

  void _watchPace(double frame) {
    if (_slowPhone) return;
    // Longer than one frame at 60 a second, and clearly not just a hiccup:
    // late frames have to outnumber the ones on time by a good dozen.
    _lateFrames = math.max(0, _lateFrames + (frame > 0.024 ? 1 : -1));
    if (_lateFrames > 14) setState(() => _slowPhone = true);
  }

  void _tick(Duration now) {
    final frame = (now - _last).inMicroseconds / 1e6;
    if (_last != Duration.zero) _watchPace(frame);
    final dt = math.min(frame, 0.05);
    _last = now;

    if (_building != null) {
      final since = _building! + dt;
      final whole = widget.session.level.sizeY * _layerDelay + _layerFall;
      _building = _calm || since > whole ? null : since;
    }
    if (!_sparks.isEmpty) _sparks.tick(dt);

    final turn = _turn;
    if (turn != null) {
      final t = _calm ? 1.0 : math.min(1.0, turn.t + dt / 0.65);
      final eased = Curves.easeInOutCubic.transform(t);
      _yaw = turn.yaw0 + (turn.yaw1 - turn.yaw0) * eased;
      _pitch = turn.pitch0 + (turn.pitch1 - turn.pitch0) * eased;
      _turn = t >= 1
          ? null
          : (
              yaw0: turn.yaw0,
              pitch0: turn.pitch0,
              yaw1: turn.yaw1,
              pitch1: turn.pitch1,
              t: t,
            );
    } else if (_spin != Offset.zero) {
      _rotate(_spin * dt);
      _spin *= math.exp(-4.5 * dt);
      if (_spin.distance < 12) _spin = Offset.zero;
    }

    if (_slides.isNotEmpty) {
      for (final s in _slides) {
        s.t = math.min(1, s.t + dt * 1e6 / s.length.inMicroseconds);
      }
      _slides.removeWhere((s) => s.t >= 1);
      if (_slides.isEmpty) widget.onSettled();
    }

    final hinting = widget.hintId != null && !_calm;
    _pulse = hinting ? _pulse + dt : 0;

    if (_turn == null &&
        _spin == Offset.zero &&
        _slides.isEmpty &&
        _sparks.isEmpty &&
        _building == null &&
        !hinting) {
      _ticker.stop();
    }
    _show();
  }

  void _show() {
    widget.look?.value = Offset(_yaw, _pitch);
    _frame.value++;
  }

  // —— Touch ——

  void _rotate(Offset pixels) {
    _yaw += pixels.dx * _turnPerPixel;
    _pitch = (_pitch + pixels.dy * _turnPerPixel).clamp(
      -BlockCamera.maxPitch,
      BlockCamera.maxPitch,
    );
  }

  void _grab() {
    _turn = null;
    _spin = Offset.zero;
  }

  void _drag(DragUpdateDetails details) {
    _grab();
    _rotate(details.delta);
    _show();
  }

  void _release(DragEndDetails details) {
    if (_calm) return;
    final v = details.velocity.pixelsPerSecond;
    if (v.distance < 60) return;
    _spin = v * math.min(1, 1800 / v.distance);
    _wake();
  }

  void _tap(TapUpDetails details) {
    // The first tap on a shape that is still turning only stops it.
    if (_spin.distance > 200) {
      _grab();
      return;
    }
    final id = _blockAt(details.localPosition);
    if (id == null || _slides.any((s) => s.block.id == id)) return;
    final block = widget.session.block(id)!;
    final move = widget.onTapBlock(id);
    // Someone who is already playing does not need to watch it being built.
    _building = null;
    switch (move.result) {
      case MoveResult.cleared:
        if (!_calm) {
          _sparks.puff(block, AppColors.blockColor(block.direction.axis));
        }
        // Out past the edge of the box, and a little further to fade.
        _slides.add(_Slide.leaving(block, move.gap + block.length + 2.5));
        _wake();
      case MoveResult.blocked:
        // Up to the block in the way. When the two already touch there is no
        // room to move, so it leans in just enough to show it tried.
        _slides.add(_Slide.bump(block, move.gap + 0.14, move.blockerId));
        if (!_calm) {
          _sparks.clash(block, move.gap.toDouble(), AppColors.danger);
        }
        _wake();
      case MoveResult.invalid:
        break;
    }
    _frame.value++;
  }

  /// The block under [at], or the closest one a finger that just missed could
  /// have meant.
  int? _blockAt(Offset at) {
    final session = widget.session;
    final camera = _camera(_size);
    final cells = [for (final b in session.blocks) ...b.cells];
    for (final radius in const [0.0, _tapSlack / 2, _tapSlack]) {
      for (var i = 0; i < (radius == 0 ? 1 : 8); i++) {
        final hit = camera.pick(
          at + Offset.fromDirection(i * math.pi / 4, radius),
          cells,
        );
        if (hit != null) return session.blockIdAt(hit);
      }
    }
    return null;
  }

  // —— Drawing ——

  BlockCamera _camera(Size size) =>
      BlockCamera.fit(widget.session.level, size, yaw: _yaw, pitch: _pitch);

  List<BlockPose> _poses() {
    final moving = {for (final s in _slides) s.block.id: s};
    final struck = {
      for (final s in _slides)
        if (!s.leaving) s.blockerId!: s,
    };
    // A hinted block lights up in the accent colour, which no block wears, and
    // keeps nudging the way it would leave: movement is easier to spot among
    // seventy blocks than any colour. With animations off it just stays lit.
    final beat = _calm ? 1.0 : 0.5 - 0.5 * math.cos(_pulse * 2 * math.pi);
    return [
      for (final block in widget.session.blocks)
        if (moving[block.id] case final s?)
          BlockPose(
            block,
            slide: s.offset,
            tint: AppColors.danger,
            tintAmount: 0.85,
          )
        else if (struck[block.id] case final s?)
          BlockPose(
            block,
            tint: Colors.white,
            tintAmount: 0.6 * math.sin(math.pi * s.t),
          )
        else if (block.id == widget.hintId)
          BlockPose(
            block,
            slide: _calm ? null : 0.2 * beat,
            tint: AppColors.accent,
            tintAmount: 0.6 + 0.4 * beat,
          )
        else if (_building != null)
          () {
            final lift = liftAt(block, _building!);
            return BlockPose(
              block,
              lift: lift,
              opacity: (1.4 - 1.4 * lift / _fallFrom).clamp(0.0, 1.0),
            );
          }()
        else
          BlockPose(block),
      for (final s in _slides)
        if (s.leaving)
          BlockPose(
            s.block,
            slide: s.offset,
            opacity: s.t < 0.55 ? 1 : 1 - (s.t - 0.55) / 0.45,
          ),
    ];
  }

  void _paintBehind(Canvas canvas, BlockCamera camera) {
    final world = widget.world;
    if (world == null) return;
    final session = widget.session;
    paintTurntable(canvas, camera, session.level, session.blocks, world);
  }

  void _paintInFront(Canvas canvas, BlockCamera camera) {
    for (final s in _slides) {
      if (!s.leaving || _calm) continue;
      paintTrail(
        canvas,
        camera,
        s.block,
        s.offset,
        1 - s.t * s.t,
        AppColors.blockColor(s.block.direction.axis),
      );
    }
    final hinted = widget.hintId == null
        ? null
        : widget.session.block(widget.hintId!);
    if (hinted != null) {
      final beat = _calm ? 1.0 : 0.5 - 0.5 * math.cos(_pulse * 2 * math.pi);
      paintHalo(canvas, camera, hinted, AppColors.accent, 0.45 + 0.55 * beat);
    }
    if (!_sparks.isEmpty) _sparks.paint(canvas, camera);
  }

  @override
  Widget build(BuildContext context) {
    // Turning should start as soon as the finger clearly moves. The stock
    // slop for a drag is twice the one for a scroll, which on a small shape
    // reads as lag.
    final media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return MediaQuery(
          data: media.copyWith(
            gestureSettings: const DeviceGestureSettings(touchSlop: 9),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) {
              if (_spin.distance <= 200) _spin = Offset.zero;
            },
            onTapUp: _tap,
            onPanUpdate: _drag,
            onPanEnd: _release,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: BlockPainter(
                  poses: _poses,
                  view: _camera,
                  behind: _paintBehind,
                  inFront: _paintInFront,
                  plain: _slowPhone,
                  repaint: _frame,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
