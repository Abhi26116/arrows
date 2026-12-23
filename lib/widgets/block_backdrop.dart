import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../logic/seeded_random.dart';
import '../theme/block_worlds.dart';

/// The space a 3D shape hangs in.
///
/// Two layers: the light, which is painted once, and the things drifting in
/// it, which turn with the shape. [look] is where the player is looking from,
/// yaw and pitch; nothing repaints while it stands still, so a player who is
/// thinking costs no battery.
class BlockBackdrop extends StatelessWidget {
  const BlockBackdrop({
    super.key,
    required this.world,
    required this.look,
    required this.child,
  });

  final BlockWorld world;
  final ValueNotifier<Offset> look;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _LightPainter(world))),
        RepaintBoundary(
          child: CustomPaint(painter: _DriftPainter(world, look)),
        ),
        child,
      ],
    );
  }
}

class _LightPainter extends CustomPainter {
  _LightPainter(this.world);

  final BlockWorld world;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.linear(
          all.topCenter,
          all.bottomCenter,
          [world.deep, world.floor, world.deep],
          const [0, 0.62, 1],
        ),
    );
    void light(Offset at, double radius, Color color, double strength) {
      canvas.drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.radial(
            at,
            radius,
            [
              color.withValues(alpha: strength),
              color.withValues(alpha: strength * 0.35),
              color.withValues(alpha: 0),
            ],
            const [0, 0.45, 1],
          ),
      );
    }

    final reach = size.longestSide;
    light(
      size.center(Offset(0, -size.height * 0.02)),
      reach * 0.52,
      world.glow,
      0.62,
    );
    light(
      Offset(size.width * 1.05, size.height * 0.02),
      reach * 0.5,
      world.far,
      0.42,
    );
    light(
      Offset(-size.width * 0.05, size.height * 1.02),
      reach * 0.55,
      world.far,
      0.36,
    );
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.world != world;
}

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.world, this.look) : super(repaint: look);

  final BlockWorld world;
  final ValueNotifier<Offset> look;

  static const _count = 220;

  /// Points on a sphere round the player, spread evenly by the golden angle
  /// and then nudged so that no pattern shows.
  static final List<(double x, double y, double z, double size)> _points = () {
    final rng = SeededRandom(3);
    return [
      for (var i = 0; i < _count; i++)
        () {
          final y = (1 - 2 * (i + 0.5) / _count) * 0.96;
          final r = math.sqrt(1 - y * y);
          final a = i * 2.399963 + rng.nextDouble() * 0.7;
          return (r * math.cos(a), y, r * math.sin(a), rng.nextDouble());
        }(),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    // Far things turn less than near ones, which is what gives the depth.
    final yaw = look.value.dx * 0.45;
    final pitch = look.value.dy * 0.35;
    final sy = math.sin(yaw), cy = math.cos(yaw);
    final sp = math.sin(pitch), cp = math.cos(pitch);
    final focal = size.longestSide * 0.55;
    final paint = Paint()..strokeCap = StrokeCap.round;

    for (final (px, py, pz, s) in _points) {
      final x = px * cy + pz * sy;
      final z0 = pz * cy - px * sy;
      final y = py * cp - z0 * sp;
      final z = py * sp + z0 * cp;
      if (z > -0.12) continue;
      final at = Offset(
        size.width / 2 + x / -z * focal,
        size.height / 2 - y / -z * focal,
      );
      if (!(Offset.zero & size).inflate(24).contains(at)) continue;
      final color = Color.lerp(world.bright, Colors.white, s * 0.6)!;
      final alpha = 0.16 + 0.42 * s * s;
      paint
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill
        ..strokeWidth = 1.2;
      switch (world.drift) {
        case Drift.stars:
          canvas.drawCircle(at, 0.8 + 1.7 * s * s, paint);
          if (s > 0.86) {
            final arm = 5 + 5 * (s - 0.86) * 7;
            canvas.drawLine(at - Offset(arm, 0), at + Offset(arm, 0), paint);
            canvas.drawLine(at - Offset(0, arm), at + Offset(0, arm), paint);
          }
        case Drift.bubbles:
          final r = 2 + 11 * s * s;
          canvas.drawCircle(
            at,
            r,
            paint..color = color.withValues(alpha: 0.07),
          );
          canvas.drawCircle(
            at,
            r,
            paint
              ..style = PaintingStyle.stroke
              ..color = color.withValues(alpha: alpha * 0.7),
          );
        case Drift.cubes:
          _cube(canvas, at, 3 + 8 * s, yaw * 2 + s * 6, paint);
        case Drift.shards:
          final r = 2.5 + 7 * s;
          final turn = yaw * 2 + s * 6;
          canvas.drawPath(
            Path()..addPolygon([
              for (var i = 0; i < 3; i++)
                at + Offset.fromDirection(turn + i * 2 * math.pi / 3, r),
            ], true),
            paint..color = color.withValues(alpha: alpha * 0.6),
          );
        case Drift.planets:
          final r = 1.5 + 6 * s * s;
          canvas.drawCircle(at, r, paint);
          if (s > 0.55) {
            canvas
              ..save()
              ..translate(at.dx, at.dy)
              ..rotate(-0.45)
              ..drawOval(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: r * 4.2,
                  height: r * 1.1,
                ),
                paint..style = PaintingStyle.stroke,
              )
              ..restore();
          }
      }
    }
  }

  /// A little wire cube seen from above, turned by [turn].
  static void _cube(Canvas canvas, Offset at, double r, double turn, Paint p) {
    final top = [
      for (var i = 0; i < 4; i++)
        at +
            Offset(
              r * math.cos(turn + i * math.pi / 2),
              r * 0.45 * math.sin(turn + i * math.pi / 2) - r * 0.6,
            ),
    ];
    final drop = Offset(0, r * 1.2);
    final path = Path()
      ..addPolygon(top, true)
      ..addPolygon([for (final t in top) t + drop], true);
    for (final t in top) {
      path
        ..moveTo(t.dx, t.dy)
        ..lineTo(t.dx, t.dy + drop.dy);
    }
    canvas.drawPath(path, p..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_DriftPainter old) =>
      old.world != world || old.look != look;
}
