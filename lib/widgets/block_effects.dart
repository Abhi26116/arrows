import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/block_arrow.dart';
import '../theme/block_worlds.dart';
import 'block_camera.dart';

/// A speck of light in the lattice, thrown off by a block.
class _Spark {
  _Spark(this.at, this.speed, this.color, this.life, this.size);

  Vec3 at;
  Vec3 speed;
  final Color color;
  final double life;
  final double size;
  double age = 0;
}

/// The sparks on a 3D board. They live in the lattice, so they turn with the
/// shape and look like part of it.
class BlockSparks {
  final List<_Spark> _all = [];
  final math.Random _rng = math.Random();

  /// Enough for a few blocks at once; past that the oldest go early.
  static const int _most = 160;

  bool get isEmpty => _all.isEmpty;

  void clear() => _all.clear();

  /// Where a block has just come free: a puff from every cell it left, drifting
  /// the way it went.
  void puff(BlockArrow block, Color color) {
    final each = math.max(4, 14 ~/ block.length);
    for (final cell in block.cells) {
      _burst(cell, block.direction, color, each, speed: 2.6, push: 1.8);
    }
  }

  /// Where a block ran into another.
  void clash(BlockArrow block, double gap, Color color) {
    final d = block.direction;
    _burst(
      block.tip,
      d.opposite,
      color,
      12,
      speed: 3.4,
      push: 1.2,
      ahead: gap + 0.5,
    );
  }

  void _burst(
    Cell3 cell,
    Direction3 dir,
    Color color,
    int count, {
    required double speed,
    required double push,
    double ahead = 0,
  }) {
    double spread() => _rng.nextDouble() * 2 - 1;
    final forward = dir.opposite;
    for (var i = 0; i < count; i++) {
      _all.add(
        _Spark(
          (
            cell.$1 + spread() * 0.4 + forward.dx * ahead,
            cell.$2 + spread() * 0.4 + forward.dy * ahead,
            cell.$3 + spread() * 0.4 + forward.dz * ahead,
          ),
          (
            spread() * speed + dir.dx * push,
            spread() * speed + dir.dy * push + 0.8,
            spread() * speed + dir.dz * push,
          ),
          Color.lerp(color, Colors.white, _rng.nextDouble() * 0.7)!,
          0.35 + 0.45 * _rng.nextDouble(),
          0.05 + 0.08 * _rng.nextDouble(),
        ),
      );
    }
    if (_all.length > _most) _all.removeRange(0, _all.length - _most);
  }

  void tick(double dt) {
    final drag = math.exp(-2.6 * dt);
    for (final s in _all) {
      s.age += dt;
      s.at = (
        s.at.$1 + s.speed.$1 * dt,
        s.at.$2 + s.speed.$2 * dt,
        s.at.$3 + s.speed.$3 * dt,
      );
      s.speed = (
        s.speed.$1 * drag,
        s.speed.$2 * drag - 3.2 * dt,
        s.speed.$3 * drag,
      );
    }
    _all.removeWhere((s) => s.age >= s.life);
  }

  void paint(Canvas canvas, BlockCamera camera) {
    final paint = Paint()..blendMode = BlendMode.plus;
    for (final s in _all) {
      if (camera.tooClose(s.at)) continue;
      final left = 1 - s.age / s.life;
      final at = camera.project(s.at.$1, s.at.$2, s.at.$3);
      final r = s.size * camera.focal / camera.depthOf(s.at) * (0.4 + left);
      // A soft edge drawn as a second, fainter disc: a blur would cost more
      // than the rest of the board together.
      canvas.drawCircle(
        at,
        r * 2.1,
        paint..color = s.color.withValues(alpha: 0.22 * left),
      );
      canvas.drawCircle(at, r, paint..color = s.color.withValues(alpha: left));
    }
  }
}

/// The streak of light behind a block on its way out: from where its tail was,
/// up to where its tail is.
void paintTrail(
  Canvas canvas,
  BlockCamera camera,
  BlockArrow block,
  double travelled,
  double strength,
  Color color,
) {
  final d = block.direction;
  final tail = block.cells.last;
  Vec3 along(double by) =>
      (tail.$1 + d.dx * by, tail.$2 + d.dy * by, tail.$3 + d.dz * by);
  final from = along(math.max(-0.4, travelled - 4.5));
  final to = along(travelled - 0.45);
  if (travelled < 0.3 || camera.tooClose(from) || camera.tooClose(to)) return;
  final a = camera.project(from.$1, from.$2, from.$3);
  final b = camera.project(to.$1, to.$2, to.$3);
  if ((a - b).distance < 1) return;
  final side = Offset.fromDirection((b - a).direction + math.pi / 2);
  final ra = 0.10 * camera.focal / camera.depthOf(from);
  final rb = 0.40 * camera.focal / camera.depthOf(to);
  canvas.drawPath(
    Path()..addPolygon([
      a - side * ra,
      a + side * ra,
      b + side * rb,
      b - side * rb,
    ], true),
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.linear(a, b, [
        color.withValues(alpha: 0),
        color.withValues(alpha: 0.75 * strength),
      ]),
  );
}

/// A soft light round a hinted block, weakest in the middle so as not to wash
/// out its colour. Drawn over the shape, so it shows even where most of the
/// block is behind another.
void paintHalo(
  Canvas canvas,
  BlockCamera camera,
  BlockArrow block,
  Color color,
  double strength,
) {
  final a = block.cells.first, b = block.cells.last;
  final middle = ((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2, (a.$3 + b.$3) / 2);
  final at = camera.project(middle.$1, middle.$2, middle.$3);
  final r = (1.1 + 0.4 * block.length) * camera.focal / camera.depthOf(middle);
  canvas.drawCircle(
    at,
    r,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(at, r, [
        color.withValues(alpha: 0.08 * strength),
        color.withValues(alpha: 0.40 * strength),
        color.withValues(alpha: 0),
      ], const [0, 0.5, 1]),
  );
}

/// The turntable the shape floats over: a pool of light with a lit rim, and
/// the shadow of whatever is left of the shape.
///
/// It lies between the player and the shape when looked at from below, so it
/// fades away as the view tips under it.
void paintTurntable(
  Canvas canvas,
  BlockCamera camera,
  BlockLevel level,
  Iterable<BlockArrow> blocks,
  BlockWorld world, {
  double strength = 1,
}) {
  final seen = ((camera.pitch + 0.02) / 0.22).clamp(0.0, 1.0) * strength;
  if (seen == 0) return;
  const floor = -1.05;
  final (cx, _, cz) = camera.centre;
  final radius =
      0.5 * math.sqrt(level.sizeX * level.sizeX + level.sizeZ * level.sizeZ) +
      0.35;

  Offset at(double angle, double r) =>
      camera.project(cx + r * math.cos(angle), floor, cz + r * math.sin(angle));
  Path disc(double r) => Path()
    ..addPolygon([for (var i = 0; i < 56; i++) at(i * math.pi / 28, r)], true);

  // The middle of the circle as drawn, which perspective moves off the middle
  // of the circle as it is.
  final rim = disc(radius);
  final box = rim.getBounds();
  if (box.width < 1 || box.height < 1) return;
  canvas
    ..save()
    ..clipPath(rim)
    ..translate(box.center.dx, box.center.dy)
    ..scale(1, box.height / box.width);
  final r = box.width / 2;
  canvas
    ..drawCircle(
      Offset.zero,
      r * 1.05,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          r,
          [
            world.bright.withValues(alpha: 0.42 * seen),
            world.glow.withValues(alpha: 0.30 * seen),
            world.glow.withValues(alpha: 0.10 * seen),
          ],
          const [0, 0.55, 1],
        ),
    )
    ..restore();

  final shadow = Path()..fillType = PathFillType.nonZero;
  final under = {
    for (final b in blocks)
      for (final (x, _, z) in b.cells) (x, z),
  };
  for (final (x, z) in under) {
    shadow.addPolygon([
      camera.project(x - 0.5, floor, z - 0.5),
      camera.project(x + 0.5, floor, z - 0.5),
      camera.project(x + 0.5, floor, z + 0.5),
      camera.project(x - 0.5, floor, z + 0.5),
    ], true);
  }
  canvas.drawPath(
    shadow,
    Paint()..color = Colors.black.withValues(alpha: 0.34 * seen),
  );

  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      rim,
      line
        ..strokeWidth = 7
        ..color = world.bright.withValues(alpha: 0.16 * seen),
    )
    ..drawPath(
      rim,
      line
        ..strokeWidth = 2
        ..color = world.bright.withValues(alpha: 0.85 * seen),
    )
    ..drawPath(
      disc(radius * 0.86),
      line
        ..strokeWidth = 1
        ..color = world.bright.withValues(alpha: 0.28 * seen),
    );
  // Marks round the edge, so the table can be seen to turn.
  final marks = Path();
  for (var i = 0; i < 24; i++) {
    final a = at(i * math.pi / 12, radius * 0.90);
    final b = at(i * math.pi / 12, radius * (i % 6 == 0 ? 0.97 : 0.93));
    marks
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);
  }
  canvas.drawPath(
    marks,
    line
      ..strokeWidth = 1.6
      ..color = world.bright.withValues(alpha: 0.55 * seen),
  );
}
