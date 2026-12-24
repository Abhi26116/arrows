import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/game_controller.dart';
import '../models/arrow.dart';
import '../models/level.dart';
import '../theme/app_theme.dart';
import 'arrow_glyph.dart';

typedef ArrowTap = void Function(int arrowId);

/// Paints the whole board in one layer — dense boards would otherwise need
/// hundreds of positioned widgets. Taps are mapped from cell coordinates.
class GameBoard extends StatefulWidget {
  const GameBoard({
    super.key,
    required this.session,
    required this.onTap,
    this.showGrid = false,
    this.hintId,
    this.animatingId,
    this.animArrow,
    this.animPath = const [],
    this.blockedId,
    this.blockedNonce = 0,
    this.onAnimComplete,
  });

  final PlaySession session;
  final ArrowTap onTap;
  final bool showGrid;
  final int? hintId;
  final int? animatingId;
  final ArrowPiece? animArrow;
  final List<(int, int)> animPath;
  final int? blockedId;

  /// Bumped on every blocked tap so a repeat tap re-triggers the shake.
  final int blockedNonce;
  final VoidCallback? onAnimComplete;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> with TickerProviderStateMixin {
  late AnimationController _flyController;
  late AnimationController _shakeController;
  late AnimationController _pulseController;

  /// Specks of light where an arrow has just been, and how old they are.
  late AnimationController _sparkController;
  List<_Spark> _sparks = const [];
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _sparkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _flyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          widget.onAnimComplete?.call();
        }
      });
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.hintId != null) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animatingId != null &&
        widget.animatingId != oldWidget.animatingId &&
        widget.animPath.length >= 2) {
      _flyController.forward(from: 0);
      if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
        _sparks = _burst(widget.animArrow);
        _sparkController.forward(from: 0);
      }
    }
    if (widget.blockedId != null &&
        widget.blockedNonce != oldWidget.blockedNonce) {
      _shakeController.forward(from: 0);
    }
    if (widget.hintId != oldWidget.hintId) {
      if (widget.hintId != null) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
      }
    }
  }

  /// A few specks from every cell [arrow] leaves, drifting the way it went.
  List<_Spark> _burst(ArrowPiece? arrow) {
    if (arrow == null) return const [];
    final color = arrow.accent ? AppColors.arrowAccent : AppColors.arrowLine;
    final cells = arrow.cells;
    final each = math.max(3, 16 ~/ cells.length);
    double spread() => _rng.nextDouble() * 2 - 1;
    return [
      for (final (row, col) in cells)
        for (var i = 0; i < each; i++)
          _Spark(
            Offset(col + 0.5 + spread() * 0.3, row + 0.5 + spread() * 0.3),
            Offset(
              spread() * 1.1 + arrow.direction.dCol * 1.3,
              spread() * 1.1 + arrow.direction.dRow * 1.3,
            ),
            Color.lerp(color, Colors.white, _rng.nextDouble() * 0.7)!,
            0.06 + 0.08 * _rng.nextDouble(),
            0.55 + 0.45 * _rng.nextDouble(),
          ),
    ];
  }

  @override
  void dispose() {
    _sparkController.dispose();
    _flyController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  /// Exact cell first; otherwise the nearest arrow within three quarters of a
  /// cell. Late boards have ~20pt cells, so a strict hit test would punish
  /// near-misses with a heart.
  ArrowPiece? _arrowNear(GameController c, Offset p, double cell) {
    final row = (p.dy / cell).floor();
    final col = (p.dx / cell).floor();
    final exact = c.arrowAt(row, col);
    if (exact != null) return exact;

    ArrowPiece? best;
    var bestDistance = cell * 0.75;
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        final near = c.arrowAt(row + dr, col + dc);
        if (near == null) continue;
        final center = Offset((col + dc + 0.5) * cell, (row + dr + 0.5) * cell);
        final distance = (center - p).distance;
        if (distance < bestDistance) {
          bestDistance = distance;
          best = near;
        }
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.session.controller;
    final area = widget.session.area;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = math.min(
          constraints.maxWidth / area.cols,
          constraints.maxHeight / area.rows,
        );
        final board = Size(cell * area.cols, cell * area.rows);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            // Taps count all over the box the board is centred in, so that a
            // near miss past its outermost arrows is still a near miss.
            final corner = Offset(
              (constraints.maxWidth - board.width) / 2 - area.left * cell,
              (constraints.maxHeight - board.height) / 2 - area.top * cell,
            );
            final hit = _arrowNear(c, details.localPosition - corner, cell);
            if (hit != null) widget.onTap(hit.id);
          },
          child: Center(
            child: CustomPaint(
              foregroundPainter: _SparkPainter(
                _sparks,
                area,
                cell,
                _sparkController,
              ),
              size: board,
              painter: _BoardPainter(
                area: area,
                cell: cell,
                arrows: c.arrows.values.toList(),
                captives: c.captives,
                showGrid: widget.showGrid,
                lineColor: AppColors.arrowLine,
                gridColor: AppColors.gridLine,
                accentLineColor: AppColors.arrowAccent,
                hintColor: AppColors.accent,
                blockedColor: AppColors.danger,
                hintId: widget.hintId,
                blockedId: widget.blockedId,
                animArrow: widget.animArrow,
                animSteps: math.max(0, widget.animPath.length - 1),
                fly: _flyController,
                shake: _shakeController,
                pulse: _pulseController,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Measured in cells, so it stays put when the board changes size.
class _Spark {
  const _Spark(this.at, this.drift, this.color, this.size, this.life);

  final Offset at;
  final Offset drift;
  final Color color;
  final double size;

  /// How much of the whole burst it lasts for.
  final double life;
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.sparks, this.area, this.cell, this.time)
      : super(repaint: time);

  final List<_Spark> sparks;
  final BoardArea area;
  final double cell;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    if (!time.isAnimating) return;
    final paint = Paint()..blendMode = BlendMode.plus;
    // Fast at first, then hanging in the air.
    final gone = Curves.easeOutCubic.transform(time.value);
    canvas
      ..save()
      ..translate(-area.left * cell, -area.top * cell);
    for (final s in sparks) {
      final left = 1 - time.value / s.life;
      if (left <= 0) continue;
      final at = (s.at + s.drift * gone) * cell;
      final r = s.size * cell * (0.4 + left);
      canvas
        ..drawCircle(
          at,
          r * 2.1,
          paint..color = s.color.withValues(alpha: 0.22 * left),
        )
        ..drawCircle(at, r, paint..color = s.color.withValues(alpha: left));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.sparks != sparks || old.area != area || old.cell != cell;
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.area,
    required this.cell,
    required this.arrows,
    required this.captives,
    required this.showGrid,
    required this.lineColor,
    required this.accentLineColor,
    required this.gridColor,
    required this.hintColor,
    required this.blockedColor,
    required this.hintId,
    required this.blockedId,
    required this.animArrow,
    required this.animSteps,
    required this.fly,
    required this.shake,
    required this.pulse,
  }) : super(repaint: Listenable.merge([fly, shake, pulse]));

  final BoardArea area;
  final double cell;
  final List<ArrowPiece> arrows;
  final List<Captive> captives;
  final bool showGrid;
  final Color lineColor;
  final Color accentLineColor;
  final Color gridColor;
  final Color hintColor;
  final Color blockedColor;
  final int? hintId;
  final int? blockedId;
  final ArrowPiece? animArrow;
  final int animSteps;
  final Animation<double> fly;
  final Animation<double> shake;
  final Animation<double> pulse;

  /// Dense boards get a thinner bloom budget: the widest blur pass is the
  /// expensive one and it muddies the picture once cells are tiny.
  bool get _bloom => cell >= 18;

  Offset _center(int row, int col) =>
      Offset((col + 0.5) * cell, (row + 0.5) * cell);

  List<Offset> _spine(ArrowPiece arrow, Offset shift) => [
        for (final (r, c) in arrow.cells) _center(r, c) + shift,
      ];

  Path _arrowPath(ArrowPiece arrow, {Offset shift = Offset.zero}) =>
      buildArrowPath(
        spine: _spine(arrow, shift),
        direction: arrow.direction,
        cell: cell,
      );

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular((cell * 0.5).clamp(10.0, 20.0)),
    );

    if (showGrid) {
      canvas.save();
      canvas.clipRRect(frame);
      final grid = Paint()
        ..color = gridColor.withOpacity(0.30)
        ..strokeWidth = 1;
      for (var r = 1; r < area.rows; r++) {
        canvas.drawLine(
            Offset(0, r * cell), Offset(size.width, r * cell), grid);
      }
      for (var c = 1; c < area.cols; c++) {
        canvas.drawLine(
            Offset(c * cell, 0), Offset(c * cell, size.height), grid);
      }
      canvas.restore();

      final border = Paint()
        ..color = gridColor.withOpacity(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawRRect(frame, border);
    }

    // From here on everything goes by its row and column in the level.
    canvas
      ..save()
      ..translate(-area.left * cell, -area.top * cell);
    final stroke = arrowStroke(cell);

    // The quiet arrows go down as two batched paths, one per line colour, so
    // a sixty-arrow board costs a handful of strokes instead of hundreds —
    // and the blurred passes blend once rather than stacking at crossings.
    final plain = Path();
    final accent = Path();
    final solo = <ArrowPiece>[];

    for (final arrow in arrows) {
      final shaking = arrow.id == blockedId && shake.isAnimating;
      if (arrow.id == hintId || shaking) {
        solo.add(arrow);
        continue;
      }
      (arrow.accent ? accent : plain).addPath(_arrowPath(arrow), Offset.zero);
    }

    strokeNeon(canvas, plain,
        color: lineColor, stroke: stroke, bloom: _bloom);
    strokeNeon(canvas, accent,
        color: accentLineColor, stroke: stroke, bloom: _bloom);

    _paintCaptives(canvas);

    for (final arrow in solo) {
      final base = arrow.accent ? accentLineColor : lineColor;
      if (arrow.id == hintId) {
        strokeNeon(
          canvas,
          _arrowPath(arrow),
          color: Color.lerp(base, hintColor, 0.4 + 0.6 * pulse.value)!,
          stroke: stroke,
          bright: true,
        );
        continue;
      }
      // Bumps into the blocker and settles back.
      final t = shake.value;
      final bump =
          math.sin(t * math.pi * 3) * cell * 0.22 * (1 - t).clamp(0.0, 1.0);
      final shift =
          Offset(arrow.direction.dCol * bump, arrow.direction.dRow * bump);
      strokeNeon(
        canvas,
        _arrowPath(arrow, shift: shift),
        color: blockedColor,
        stroke: stroke,
        bright: true,
      );
    }

    _paintFlight(canvas, stroke);
    canvas.restore();
  }

  /// An animal is penned while any arrow still stands on the ring of cells
  /// around it, and loose once that ring is clear. Freed animals take the
  /// hint colour and ride the same pulse the hint does, so clearing the last
  /// arrow beside one reads as having let it out.
  void _paintCaptives(Canvas canvas) {
    if (captives.isEmpty) return;
    final taken = <(int, int)>{
      for (final arrow in arrows) ...arrow.cells,
    };

    for (final captive in captives) {
      final penned = captive.isPennedBy(taken);
      final centre = Offset(
        (captive.col + captive.span / 2) * cell,
        (captive.row + captive.span / 2) * cell,
      );
      final icon = switch (captive.kind) {
        CaptiveKind.paw => Icons.pets_rounded,
        CaptiveKind.bunny => Icons.cruelty_free_rounded,
      };
      drawNeonGlyph(
        canvas,
        icon,
        center: centre,
        size: cell * captive.span * 0.78,
        color: penned
            ? lineColor
            : Color.lerp(hintColor, Colors.white, 0.25 * pulse.value)!,
        opacity: penned ? 0.45 : 1,
        bloom: _bloom,
      );
    }
  }

  /// A cleared arrow slides out along its own track, tip first, so a bent
  /// body follows the corners it was drawn with instead of sliding sideways.
  void _paintFlight(Canvas canvas, double stroke) {
    final flying = animArrow;
    if (flying == null || !fly.isAnimating || animSteps <= 0) return;

    final u = Offset(
      flying.direction.dCol.toDouble(),
      flying.direction.dRow.toDouble(),
    );
    final home = _spine(flying, Offset.zero);
    // Single-cell arrows have no body length of their own; give them the stub
    // the static drawing shows so they do not vanish on the way out.
    final bodyLen = math.max((home.length - 1) * cell, cell * 0.5);
    final travel = animSteps * cell + bodyLen;
    final steps = (travel / cell).ceil();
    final track = <Offset>[
      for (var i = steps; i >= 1; i--) home.first + u * (cell * i),
      ...home,
      // A single-cell arrow has no track behind its tip to slide along, so
      // the slice would come back empty on the very first frame.
      if (home.length == 1) home.first - u * bodyLen,
    ];

    final t = Curves.easeIn.transform(fly.value);
    final tipArc = steps * cell - travel * t;
    final slice = slicePolyline(track, tipArc, tipArc + bodyLen);
    if (slice.length < 2) return;

    final opacity = t < 0.8 ? 1.0 : (1 - (t - 0.8) / 0.2).clamp(0.0, 1.0);
    strokeNeon(
      canvas,
      buildArrowPath(
        spine: slice,
        direction: flying.direction,
        cell: cell,
      ),
      color: flying.accent ? accentLineColor : lineColor,
      stroke: stroke,
      opacity: opacity,
      bright: true,
    );
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
