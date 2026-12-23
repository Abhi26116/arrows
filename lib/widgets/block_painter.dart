import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/block_arrow.dart';
import '../theme/app_theme.dart';
import 'block_camera.dart';

/// How one block is drawn this frame.
class BlockPose {
  const BlockPose(
    this.block, {
    this.slide,
    this.opacity = 1,
    this.tint,
    this.tintAmount = 0,
  });

  final BlockArrow block;

  /// Cells travelled along its arrow, or null while it sits still. A block
  /// that moves no longer hides the sides of its neighbours.
  final double? slide;
  final double opacity;
  final Color? tint;
  final double tintAmount;
}

/// One cell of a block, ready to be put in drawing order.
class _Cube extends LatticeCube {
  const _Cube(
    super.position, {
    super.slidingAxis,
    required this.pose,
    required this.index,
    required this.hidden,
  });

  final BlockPose pose;

  /// Position in the block's body, 0 being the tip.
  final int index;

  /// Bit per [Direction3] index: that side is covered and is not drawn.
  final int hidden;
}

/// Draws the blocks of a 3D level.
///
/// Every cube is up to three flat faces, projected by hand and drawn back to
/// front, so a frame is a couple of hundred small filled polygons with no
/// blurs or layers — cheap enough for the phones this game has to run on.
class BlockPainter extends CustomPainter {
  BlockPainter({
    required this.poses,
    required this.view,
    required super.repaint,
  });

  /// Read on every paint, so an animation only has to signal a repaint.
  final List<BlockPose> Function() poses;
  final BlockCamera Function(Size size) view;

  /// Half the width of a block. Just under half a cell, which leaves a dark
  /// seam between neighbours.
  static const double _half = 0.47;

  /// Where a face stops being bevel and starts being face.
  static const double _bevel = 0.055;
  static const double _corner = 0.13;

  /// Light from over the player's left shoulder, in view coordinates.
  static final Vec3 _light = _unit((-0.4, 0.75, 0.95));

  static Vec3 _unit(Vec3 v) {
    final n = math.sqrt(v.$1 * v.$1 + v.$2 * v.$2 + v.$3 * v.$3);
    return (v.$1 / n, v.$2 / n, v.$3 / n);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final camera = view(size);
    final light = [for (final d in Direction3.values) _brightness(camera, d)];

    final brush = _Brush(canvas, camera);
    for (final cube in backToFront(_cubes(camera), camera.eye)) {
      _paintCube(brush, cube, light);
    }
  }

  static double _brightness(BlockCamera camera, Direction3 face) {
    final (x, y, z) = camera.turn((
      face.dx.toDouble(),
      face.dy.toDouble(),
      face.dz.toDouble(),
    ));
    final facing = x * _light.$1 + y * _light.$2 + z * _light.$3;
    return math.min(1, 0.56 + 0.56 * math.max(0, facing));
  }

  List<_Cube> _cubes(BlockCamera camera) {
    final all = poses();
    final still = <Cell3>{
      for (final p in all)
        if (p.slide == null) ...p.block.cells,
    };
    final out = <_Cube>[];
    for (final pose in all) {
      final block = pose.block;
      final dir = block.direction;
      final slide = pose.slide ?? 0;
      for (var i = 0; i < block.length; i++) {
        final cell = block.cells[i];
        final at = (
          cell.$1 + dir.dx * slide,
          cell.$2 + dir.dy * slide,
          cell.$3 + dir.dz * slide,
        );
        if (camera.tooClose(at)) continue;
        var hidden = 0;
        for (final side in Direction3.values) {
          final along = side.axis == dir.axis;
          final joined = along && (side == dir ? i > 0 : i < block.length - 1);
          final covered = pose.slide == null && still.contains(side.from(cell));
          if (joined || covered || !_faces(camera, at, side)) {
            hidden |= 1 << side.index;
          }
        }
        if (hidden == 0x3f) continue;
        out.add(
          _Cube(
            at,
            slidingAxis: pose.slide == null ? null : dir.axis,
            pose: pose,
            index: i,
            hidden: hidden,
          ),
        );
      }
    }
    return out;
  }

  /// Whether the [side] of a cube at [at] is turned toward the eye.
  static bool _faces(BlockCamera camera, Vec3 at, Direction3 side) {
    final (eye, centre) = switch (side.axis) {
      0 => (camera.eye.$1, at.$1),
      1 => (camera.eye.$2, at.$2),
      _ => (camera.eye.$3, at.$3),
    };
    return (eye - centre) * side.sign > _half;
  }

  void _paintCube(_Brush brush, _Cube cube, List<double> light) {
    final pose = cube.pose;
    final block = pose.block;
    final dir = block.direction;
    final joinedAhead = cube.index > 0;
    final joinedBehind = cube.index < block.length - 1;

    var base = AppColors.blockColor(dir.axis);
    if (pose.tint != null) {
      base = Color.lerp(base, pose.tint, pose.tintAmount)!;
    }

    for (final side in Direction3.values) {
      if (cube.hidden & (1 << side.index) != 0) continue;
      final onEnd = side.axis == dir.axis;
      // Faces are drawn in the block's own frame: u runs toward the tip, v
      // across. On the two ends there is no "toward the tip", so any upright
      // pair of axes does.
      final u = onEnd ? _across[dir.axis] : dir;
      final v = Direction3.values[(3 - side.axis - u.axis) * 2];
      brush.face(cube.position, side, u, v);

      // Runs a hair past the join, so that no line shows where the cells of a
      // long block meet.
      final u1 = !onEnd && joinedAhead ? 0.52 : _half;
      final u0 = !onEnd && joinedBehind ? -0.52 : -_half;
      final shade = light[side.index];
      final bevel = Color.lerp(Colors.black, base, shade * 0.62)!;
      final face = Color.lerp(Colors.black, base, shade)!;
      // Closes the seam to the next block, which would otherwise be a slit
      // with bits of whatever is behind showing through.
      brush.quad(
        -0.505,
        -0.505,
        0.505,
        0.505,
        AppColors.bgBottom.withValues(alpha: pose.opacity),
      );
      brush.quad(u0, -_half, u1, _half, bevel.withValues(alpha: pose.opacity));
      brush.panel(
        !onEnd && joinedBehind ? u0 : u0 + _bevel,
        -_half + _bevel,
        !onEnd && joinedAhead ? u1 : u1 - _bevel,
        _half - _bevel,
        face.withValues(alpha: pose.opacity),
        roundStart: onEnd || !joinedBehind,
        roundEnd: onEnd || !joinedAhead,
      );

      final ink = AppColors.bgBottom.withValues(alpha: 0.86 * pose.opacity);
      if (!onEnd) {
        brush.glyph(_arrowPart(tip: !joinedAhead, tail: !joinedBehind), ink);
      } else {
        brush.glyph(side == dir ? _headMark : _tailMark, ink);
      }
    }
  }

  /// An axis at right angles to each axis, for the end faces.
  static const _across = [Direction3.front, Direction3.right, Direction3.right];

  // —— Glyphs, in face units ——

  static final _headMark = [_disc(0.17), _ring(0.24, 0.31)];
  static final _tailMark = [
    _stroke((-0.16, -0.16), (0.16, 0.16), 0.055),
    _stroke((-0.16, 0.16), (0.16, -0.16), 0.055),
  ];

  static final _parts = <int, List<_Shape>>{};

  /// The stretch of arrow on one cell: the whole of it on a single block, or
  /// the head, the shaft or the tail of a longer one.
  static List<_Shape> _arrowPart({required bool tip, required bool tail}) {
    return _parts.putIfAbsent((tip ? 1 : 0) + (tail ? 2 : 0), () {
      const r = 0.065;
      return [
        _stroke(
          (tail ? -0.27 : -0.54, 0),
          (tip ? 0.27 : 0.54, 0),
          r,
          flatStart: !tail,
          flatEnd: !tip,
        ),
        if (tip) ...[
          _stroke((0.27, 0), (0.05, 0.22), r),
          _stroke((0.27, 0), (0.05, -0.22), r),
        ] else ...[
          // A small head on every body cell, so the way it points is clear
          // even when the real one is hidden behind another block.
          [(0.21, 0), (-0.11, 0.2), (-0.11, -0.2)],
        ],
      ];
    });
  }

  @override
  bool shouldRepaint(covariant BlockPainter old) => true;
}

typedef _P = (double u, double v);

/// Outlines that make up one filled path. Two outlines wound opposite ways
/// leave a hole.
typedef _Shape = List<_P>;

_Shape _disc(double r) => [
  for (var i = 0; i < 20; i++)
    (r * math.cos(i * math.pi / 10), r * math.sin(i * math.pi / 10)),
];

/// Drawn as one outline that goes round the outside, steps in, and comes back
/// round the inside.
_Shape _ring(double inner, double outer) => [
  for (var i = 0; i <= 28; i++)
    (outer * math.cos(i * math.pi / 14), outer * math.sin(i * math.pi / 14)),
  for (var i = 28; i >= 0; i--)
    (inner * math.cos(i * math.pi / 14), inner * math.sin(i * math.pi / 14)),
];

/// A thick line from [a] to [b] with round ends.
_Shape _stroke(
  _P a,
  _P b,
  double r, {
  bool flatStart = false,
  bool flatEnd = false,
}) {
  final angle = math.atan2(b.$2 - a.$2, b.$1 - a.$1);
  List<_P> cap(_P at, double from, bool flat) => [
    for (var i = 0; i <= 8; i++)
      if (!flat || i == 0 || i == 8)
        (
          at.$1 + r * math.cos(from + i * math.pi / 8),
          at.$2 + r * math.sin(from + i * math.pi / 8),
        ),
  ];
  return [
    ...cap(b, angle - math.pi / 2, flatEnd),
    ...cap(a, angle + math.pi / 2, flatStart),
  ];
}

/// Fills shapes lying on one face of a cube.
class _Brush {
  _Brush(this.canvas, this.camera);

  final Canvas canvas;
  final BlockCamera camera;
  final Paint _paint = Paint();

  late Vec3 _o;
  late Direction3 _u, _v;

  void face(Vec3 cube, Direction3 side, Direction3 u, Direction3 v) {
    const h = BlockPainter._half;
    _o = (cube.$1 + side.dx * h, cube.$2 + side.dy * h, cube.$3 + side.dz * h);
    _u = u;
    _v = v;
  }

  Offset _at(double u, double v) => camera.project(
    _o.$1 + _u.dx * u + _v.dx * v,
    _o.$2 + _u.dy * u + _v.dy * v,
    _o.$3 + _u.dz * u + _v.dz * v,
  );

  void quad(double u0, double v0, double u1, double v1, Color color) {
    canvas.drawPath(
      Path()..addPolygon([
        _at(u0, v0),
        _at(u1, v0),
        _at(u1, v1),
        _at(u0, v1),
      ], true),
      _paint..color = color,
    );
  }

  void panel(
    double u0,
    double v0,
    double u1,
    double v1,
    Color color, {
    required bool roundStart,
    required bool roundEnd,
  }) {
    const r = BlockPainter._corner;
    final points = <Offset>[];
    void corner(double u, double v, double su, double sv, bool round) {
      if (!round) {
        points.add(_at(u, v));
        return;
      }
      // Quarter circle, always walked the same way round the outline.
      final start = math.atan2(sv, su) - math.pi / 4;
      for (var i = 0; i <= 5; i++) {
        final a = start + i * math.pi / 10;
        points.add(
          _at(u - su * r + r * math.cos(a), v - sv * r + r * math.sin(a)),
        );
      }
    }

    corner(u1, v1, 1, 1, roundEnd);
    corner(u0, v1, -1, 1, roundStart);
    corner(u0, v0, -1, -1, roundStart);
    corner(u1, v0, 1, -1, roundEnd);
    canvas.drawPath(Path()..addPolygon(points, true), _paint..color = color);
  }

  void glyph(List<_Shape> shapes, Color color) {
    final path = Path();
    for (final shape in shapes) {
      path.addPolygon([for (final (u, v) in shape) _at(u, v)], true);
    }
    canvas.drawPath(path, _paint..color = color);
  }
}
