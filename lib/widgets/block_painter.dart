import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/block_arrow.dart';
import '../theme/app_theme.dart';
import 'block_camera.dart';

/// How one block is drawn this frame.
class BlockPose {
  const BlockPose(
    this.block, {
    this.slide,
    this.lift = 0,
    this.opacity = 1,
    this.tint,
    this.tintAmount = 0,
  });

  final BlockArrow block;

  /// Cells travelled along its arrow, or null while it sits still. A block
  /// that moves no longer hides the sides of its neighbours.
  final double? slide;

  /// Cells above its place, while the shape is still being put together. Used
  /// by every block at once or by none.
  final double lift;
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
    required this.corners,
    required this.beside,
  });

  final BlockPose pose;

  /// Position in the block's body, 0 being the tip.
  final int index;

  /// Bit per [Direction3] index: that side is covered and is not drawn.
  final int hidden;

  /// Four bits per [Direction3] index of a side: the edges of it, toward +u,
  /// -u, +v and -v, along which another block stands up and throws a shadow.
  final int corners;

  /// The same, for edges that have another cell next to them, level with this
  /// one or standing up from it.
  final int beside;
}

/// How much work goes into each block.
enum BlockDetail {
  /// Flat rims and no shadows in the corners, for phones that cannot keep up.
  plain,

  /// Everything but the finest touches, which are lost anyway on a board of
  /// many small blocks.
  shaded,
  full,
}

/// Draws the blocks of a 3D level.
///
/// Every cube is up to three flat faces, projected by hand and drawn back to
/// front. The light is all gradients: a bright and a dark rim round each face,
/// a sheen across it, and a shadow in every inside corner. Nothing is blurred
/// and there are no layers, which keeps it cheap enough for the phones this
/// game has to run on.
class BlockPainter extends CustomPainter {
  BlockPainter({
    required this.poses,
    required this.view,
    this.behind,
    this.inFront,
    this.plain = false,
    required super.repaint,
  });

  /// Read on every paint, so an animation only has to signal a repaint.
  final List<BlockPose> Function() poses;
  final BlockCamera Function(Size size) view;

  /// Whatever else is on the board, drawn before the blocks and after them.
  final void Function(Canvas canvas, BlockCamera camera)? behind;
  final void Function(Canvas canvas, BlockCamera camera)? inFront;

  /// Draw as little as still looks right, whatever the size of the board.
  final bool plain;

  /// Cubes in sight past which a board counts as one of many small blocks.
  static const int _crowd = 70;

  /// Half the width of a block. Just under half a cell, which leaves a dark
  /// seam between neighbours.
  static const double _half = 0.47;

  /// Where a face stops being bevel and starts being face.
  static const double _bevel = 0.06;

  /// How far a face reaches where the block goes on into the next cell.
  static const double _join = 0.54;
  static const double _corner = 0.15;

  /// Light from over the player's left shoulder, in view coordinates.
  static final Vec3 _light = _unit((-0.4, 0.75, 0.95));

  static Vec3 _unit(Vec3 v) {
    final n = math.sqrt(v.$1 * v.$1 + v.$2 * v.$2 + v.$3 * v.$3);
    return (v.$1 / n, v.$2 / n, v.$3 / n);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final camera = view(size);
    behind?.call(canvas, camera);
    final light = [for (final d in Direction3.values) _brightness(camera, d)];
    final tones = _Tones(light);

    final cubes = _cubes(camera);
    final detail = plain
        ? BlockDetail.plain
        : cubes.length > _crowd
        ? BlockDetail.shaded
        : BlockDetail.full;
    final brush = _Brush(canvas, camera, fine: detail == BlockDetail.full);
    for (final cube in backToFront(cubes, camera.eye)) {
      _paintCube(brush, cube, tones, detail);
    }
    inFront?.call(canvas, camera);
  }

  /// How squarely the light falls on [face]: 0 for turned away, 1 for full on.
  static double _brightness(BlockCamera camera, Direction3 face) {
    final (x, y, z) = camera.turn((
      face.dx.toDouble(),
      face.dy.toDouble(),
      face.dz.toDouble(),
    ));
    return math.max(0, x * _light.$1 + y * _light.$2 + z * _light.$3);
  }

  List<_Cube> _cubes(BlockCamera camera) {
    final all = poses();
    // Where every block that is not sliding is, and how far up.
    final still = <Cell3, double>{
      for (final p in all)
        if (p.slide == null)
          for (final c in p.block.cells) c: p.lift,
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
          cell.$2 + dir.dy * slide + pose.lift,
          cell.$3 + dir.dz * slide,
        );
        if (camera.tooClose(at)) continue;
        var hidden = 0;
        var corners = 0;
        var beside = 0;
        for (final side in Direction3.values) {
          final along = side.axis == dir.axis;
          final joined = along && (side == dir ? i > 0 : i < block.length - 1);
          final out = side.from(cell);
          final covered = pose.slide == null && still[out] == pose.lift;
          if (joined || covered || !_faces(camera, at, side)) {
            hidden |= 1 << side.index;
          } else if (pose.slide == null) {
            final (u, v) = _frame(side, dir);
            var bit = 1 << (4 * side.index);
            for (final d in [u, u.opposite, v, v.opposite]) {
              if (still[d.from(out)] == pose.lift) corners |= bit;
              if (still[d.from(cell)] == pose.lift) beside |= bit;
              bit <<= 1;
            }
            beside |= corners;
          } else if (!along) {
            // On its own out there, but still in one piece.
            if (i > 0) beside |= 1 << (4 * side.index);
            if (i < block.length - 1) beside |= 2 << (4 * side.index);
          }
        }
        if (hidden == 0x3f) continue;
        out.add(
          _Cube(
            at,
            slidingAxis: pose.slide != null
                ? dir.axis
                : pose.lift != 0
                ? 1
                : null,
            pose: pose,
            index: i,
            hidden: hidden,
            corners: corners,
            beside: beside,
          ),
        );
      }
    }
    return out;
  }

  /// The directions a [side] of a block pointing along [dir] is drawn in: u
  /// runs toward the tip, v across. On the two ends there is no "toward the
  /// tip", so any upright pair of axes does.
  static (Direction3 u, Direction3 v) _frame(Direction3 side, Direction3 dir) {
    final u = side.axis == dir.axis ? _across[dir.axis] : dir;
    return (u, Direction3.values[(3 - side.axis - u.axis) * 2]);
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

  void _paintCube(_Brush brush, _Cube cube, _Tones tones, BlockDetail detail) {
    final pose = cube.pose;
    final block = pose.block;
    final dir = block.direction;
    final joinedAhead = cube.index > 0;
    final joinedBehind = cube.index < block.length - 1;
    final opacity = pose.opacity;

    for (final side in Direction3.values) {
      if (cube.hidden & (1 << side.index) != 0) continue;
      final onEnd = side.axis == dir.axis;
      final (u, v) = _frame(side, dir);
      brush.face(cube.position, side, u, v);
      final tone = tones.of(dir.axis, side, pose);

      // Runs a little past the join, so that no line shows where the cells of
      // a long block meet.
      final u1 = !onEnd && joinedAhead ? _join : _half;
      final u0 = !onEnd && joinedBehind ? -_join : -_half;
      final roundStart = onEnd || !joinedBehind;
      final roundEnd = onEnd || !joinedAhead;

      // Closes the seam to the next block, which would otherwise be a slit
      // with bits of whatever is behind showing through.
      final corners = cube.corners >> (4 * side.index) & 0xf;
      brush.seam(
        cube.beside >> (4 * side.index) & 0xf,
        corners,
        _seam,
        opacity,
        joinedAhead: !onEnd && joinedAhead,
        joinedBehind: !onEnd && joinedBehind,
        facing: [
          for (final d in [u, u.opposite, v, v.opposite])
            _faces(brush.camera, cube.position, d),
        ],
      );

      // The light runs across the whole side of the block, not across each of
      // its cells, or a long bar would look like a row of short ones.
      final centre = onEnd ? 0.0 : (2 * cube.index - block.length + 1) / 2;
      final reach = onEnd ? 0.5 : block.length / 2;
      brush.lightAcross(centre, reach, _light);

      brush.panel(
        u0,
        -_half,
        u1,
        _half,
        _corner + 0.03,
        detail == BlockDetail.plain ? tone.rimDark : tone.rimLit,
        tone.rimDark,
        opacity,
        roundStart: roundStart,
        roundEnd: roundEnd,
      );
      brush.panel(
        !onEnd && joinedBehind ? u0 : u0 + _bevel,
        -_half + _bevel,
        !onEnd && joinedAhead ? u1 : u1 - _bevel,
        _half - _bevel,
        _corner,
        tone.lit,
        tone.dark,
        opacity,
        roundStart: roundStart,
        roundEnd: roundEnd,
      );

      if (corners != 0 && detail != BlockDetail.plain) {
        brush.shadeCorners(corners, opacity);
      }
      // The glint that makes it look wet: in the corner the light comes from,
      // once for each block.
      if (detail == BlockDetail.full && brush.glintHere(roundStart, roundEnd)) {
        brush.glint(0.18 + 0.5 * tones.light(side), opacity);
      }

      final shapes = onEnd
          ? (side == dir ? _headMark : _tailMark)
          : _arrowPart(tip: !joinedAhead, tail: !joinedBehind);
      // Cut into the face: the far lip of the groove catches the light.
      if (detail == BlockDetail.full) {
        brush.glyph(shapes, tone.lip, opacity, lip: true);
      }
      brush.glyph(shapes, tone.ink, opacity);
    }
  }

  static const _seam = Color(0xFF05060A);

  /// An axis at right angles to each axis, for the end faces.
  static const _across = [Direction3.front, Direction3.right, Direction3.right];

  // —— Glyphs, in face units ——

  static final _headMark = [_disc(0.17), _ring(0.24, 0.31)];
  static final _tailMark = [
    _stroke((-0.16, -0.16), (0.16, 0.16), 0.055),
    _stroke((-0.16, 0.16), (0.16, -0.16), 0.055),
  ];

  static final _parts = <int, List<_Shape>>{};

  /// Where the shaft of an arrow is cut off when it goes on in the next cell:
  /// under the edge of that cell's face.
  static const double _past = 0.56;

  /// The stretch of arrow on one cell: the whole of it on a single block, or
  /// the head, the shaft or the tail of a longer one.
  static List<_Shape> _arrowPart({required bool tip, required bool tail}) {
    return _parts.putIfAbsent((tip ? 1 : 0) + (tail ? 2 : 0), () {
      const r = 0.065;
      return [
        _stroke(
          (tail ? -0.27 : -_past, 0),
          (tip ? 0.27 : _past, 0),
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
  for (var i = 0; i < 16; i++)
    (r * math.cos(i * math.pi / 8), r * math.sin(i * math.pi / 8)),
];

/// Drawn as one outline that goes round the outside, steps in, and comes back
/// round the inside.
_Shape _ring(double inner, double outer) => [
  for (var i = 0; i <= 20; i++)
    (outer * math.cos(i * math.pi / 10), outer * math.sin(i * math.pi / 10)),
  for (var i = 20; i >= 0; i--)
    (inner * math.cos(i * math.pi / 10), inner * math.sin(i * math.pi / 10)),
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
    for (var i = 0; i <= 5; i++)
      if (!flat || i == 0 || i == 5)
        (
          at.$1 + r * math.cos(from + i * math.pi / 5),
          at.$2 + r * math.sin(from + i * math.pi / 5),
        ),
  ];
  return [
    ...cap(b, angle - math.pi / 2, flatEnd),
    ...cap(a, angle + math.pi / 2, flatStart),
  ];
}

/// The colours of one side of a block.
class _Tone {
  _Tone(Color base, double light)
    : lit = _mix(base, 0.30 + 0.80 * light),
      dark = _mix(base, 0.02 + 0.72 * light),
      rimLit = _mix(base, 0.62 + 0.95 * light),
      rimDark = _mix(base, -0.30 + 0.45 * light),
      ink = _mix(base, -0.86),
      lip = _mix(base, 0.75 + 0.75 * light);

  final Color lit, dark, rimLit, rimDark, ink, lip;

  /// [base] at 0.5, toward white above it and toward a deep shade of itself
  /// below. Mixing with plain black instead turns every colour to mud.
  static Color _mix(Color base, double level) {
    if (level >= 0.5) {
      return Color.lerp(base, Colors.white, math.min(1, level - 0.5) * 0.75)!;
    }
    final hsl = HSLColor.fromColor(base);
    final deep = hsl
        .withSaturation(math.min(1, hsl.saturation * 0.9))
        .withLightness(hsl.lightness * 0.20)
        .toColor();
    return Color.lerp(base, deep, math.min(1, (0.5 - level) / 1.3))!;
  }
}

/// Every [_Tone] a frame needs, worked out once.
class _Tones {
  _Tones(this._light);

  final List<double> _light;

  double light(Direction3 side) => _light[side.index];
  final List<_Tone?> _plain = List.filled(18, null);

  _Tone of(int axis, Direction3 side, BlockPose pose) {
    final light = _light[side.index];
    final tint = pose.tint;
    if (tint != null && pose.tintAmount > 0) {
      return _Tone(
        Color.lerp(AppColors.blockColor(axis), tint, pose.tintAmount)!,
        // Strong light bleaches a colour, and this one is there to be noticed.
        light * (1 - 0.75 * pose.tintAmount),
      );
    }
    return _plain[axis * 6 + side.index] ??= _Tone(
      AppColors.blockColor(axis),
      light,
    );
  }
}

/// Fills shapes lying on one face of a cube.
class _Brush {
  _Brush(this.canvas, this.camera, {required this.fine});

  final Canvas canvas;
  final BlockCamera camera;
  final bool fine;
  final Paint _paint = Paint();

  /// The six directions of the lattice as the player sees them.
  late final List<Vec3> _axes = [
    for (final d in Direction3.values)
      camera.turn((d.dx.toDouble(), d.dy.toDouble(), d.dz.toDouble())),
  ];

  /// The middle of the face and its two directions, as the player sees them.
  late Vec3 _o, _u, _v;

  /// Where the light enters the face and where it leaves it.
  late Offset _from, _to;

  /// Which way is up out of a groove, in face units.
  late double _lipU, _lipV;

  /// The corner of the face nearest the light, as signs.
  late double _nearU, _nearV;

  void face(Vec3 cube, Direction3 side, Direction3 u, Direction3 v) {
    const h = BlockPainter._half;
    final (x, y, z) = camera.centre;
    _o = camera.turn((
      cube.$1 + side.dx * h - x,
      cube.$2 + side.dy * h - y,
      cube.$3 + side.dz * h - z,
    ));
    _u = _axes[u.index];
    _v = _axes[v.index];
  }

  /// [BlockCamera.project] for a point of the face. A face is flat, so its
  /// middle and its two directions only have to be turned once; a frame asks
  /// for some twenty thousand points, and this is most of its work.
  Offset _at(double u, double v) {
    final depth = camera.distance - (_o.$3 + _u.$3 * u + _v.$3 * v);
    final scale = camera.focal / math.max(1, depth);
    return Offset(
      camera.origin.dx + (_o.$1 + _u.$1 * u + _v.$1 * v) * scale,
      camera.origin.dy - (_o.$2 + _u.$2 * u + _v.$2 * v) * scale,
    );
  }

  /// A quarter of a circle, from pointing along u to pointing along v.
  static List<_P> _quarter(int steps) => [
    for (var i = 0; i <= steps; i++)
      (math.cos(i * math.pi / 2 / steps), math.sin(i * math.pi / 2 / steps)),
  ];
  static final _smooth = _quarter(4), _coarse = _quarter(2);

  /// The corners of a small block are a few pixels across; nobody can tell.
  late final List<_P> _arc = fine ? _smooth : _coarse;

  /// Sets up the sheen for a side whose middle is at [centre] along u and which
  /// runs [reach] to both sides of it.
  void lightAcross(double centre, double reach, Vec3 light) {
    double along(Vec3 d) => d.$1 * light.$1 + d.$2 * light.$2 + d.$3 * light.$3;

    var gu = along(_u), gv = along(_v);
    final n = math.sqrt(gu * gu + gv * gv);
    if (n < 1e-6) {
      gu = 0;
      gv = 1;
    } else {
      gu /= n;
      gv /= n;
    }
    _from = _at(centre + gu * reach, gv * 0.5);
    _to = _at(centre - gu * reach, -gv * 0.5);
    _nearU = gu < 0 ? -1 : 1;
    _nearV = gv < 0 ? -1 : 1;
    _lipU = -gu * 0.03;
    _lipV = -gv * 0.03;
  }

  /// Whether this cell is the end of the block nearest the light.
  bool glintHere(bool startsHere, bool endsHere) =>
      _nearU < 0 ? startsHere : endsHere;

  /// A curved streak following the corner nearest the light, thick in the
  /// middle and running out to nothing.
  void glint(double strength, double opacity) {
    const r = 0.13, inset = 0.345;
    final cu = _nearU * (inset - r), cv = _nearV * (inset - r);
    final outer = <Offset>[], inner = <Offset>[];
    void add(double u, double v, double nu, double nv, double thick) {
      outer.add(_at(cu + u + nu * thick, cv + v + nv * thick));
      inner.add(_at(cu + u - nu * thick, cv + v - nv * thick));
    }

    add(_nearU * r, -_nearV * 0.16, _nearU, 0, 0.004);
    for (final (c, s) in _arc) {
      final nu = _nearU * c, nv = _nearV * s;
      add(nu * r, nv * r, nu, nv, 0.012 + 0.040 * c * s);
    }
    add(-_nearU * 0.16, _nearV * r, 0, _nearV, 0.004);
    canvas.drawPath(
      Path()..addPolygon([...outer, ...inner.reversed], true),
      _paint..color = Colors.white.withValues(alpha: strength * opacity),
    );
  }

  /// The dark a block stands in. Square where it meets a neighbour, one on an
  /// edge in [beside] (+u, -u, +v, -v), so that no gap opens between them, and
  /// rounded off like the block where there is nothing.
  ///
  /// Where the neighbour stands up from this face, an edge in [corners], it
  /// goes on to the foot of it: there is air between the two blocks, and light
  /// from behind the shape would show through.
  ///
  /// An edge with nothing next to it stands out a little past the block, which
  /// is what outlines it. Where the block goes on into the next cell the corner
  /// of that outline is cut off: it would stick out over the other cell.
  ///
  /// [facing] says which of the sides beyond the four edges can be seen too.
  /// The corner between two of those is in the middle of the picture and not
  /// on its outline, and rounding it off would leave a hole.
  void seam(
    int beside,
    int corners,
    Color color,
    double opacity, {
    required bool joinedAhead,
    required bool joinedBehind,
    required List<bool> facing,
  }) {
    final points = <Offset>[];
    void corner(int uEdge, int vEdge, double su, double sv, bool joined) {
      final uBit = 1 << uEdge, vBit = 1 << vEdge;
      final u = corners & uBit != 0 ? 0.54 : 0.505;
      final v = corners & vBit != 0 ? 0.54 : 0.505;
      if (beside & (uBit | vBit) == 0 && !(facing[uEdge] && facing[vEdge])) {
        _round(points, su * u, sv * v, su, sv, 0.17);
      } else if (joined && beside & vBit == 0) {
        final along = _at(su * u, sv * 0.47), across = _at(su * 0.487, sv * v);
        points.addAll(su * sv > 0 ? [along, across] : [across, along]);
      } else {
        points.add(_at(su * u, sv * v));
      }
    }

    corner(0, 2, 1, 1, joinedAhead);
    corner(1, 2, -1, 1, joinedBehind);
    corner(1, 3, -1, -1, joinedBehind);
    corner(0, 3, 1, -1, joinedAhead);
    canvas.drawPath(
      Path()..addPolygon(points, true),
      _paint..color = color.withValues(alpha: opacity),
    );
  }

  /// Adds the quarter circle that rounds off the corner at ([u], [v]), always
  /// walked the same way round the outline. [su] and [sv] say which corner.
  void _round(
    List<Offset> points,
    double u,
    double v,
    double su,
    double sv,
    double r,
  ) {
    final cu = u - su * r, cv = v - sv * r;
    for (final (c, s) in _arc) {
      points.add(
        su * sv > 0
            ? _at(cu + su * r * c, cv + sv * r * s)
            : _at(cu + su * r * s, cv + sv * r * c),
      );
    }
  }

  /// A rectangle with some of its corners rounded: +u+v, -u+v, -u-v and +u-v.
  Path _outline(
    double u0,
    double v0,
    double u1,
    double v1,
    double r,
    bool round1,
    bool round2,
    bool round3,
    bool round4,
  ) {
    final points = <Offset>[];
    void corner(double u, double v, double su, double sv, bool round) {
      if (!round) {
        points.add(_at(u, v));
        return;
      }
      _round(points, u, v, su, sv, r);
    }

    corner(u1, v1, 1, 1, round1);
    corner(u0, v1, -1, 1, round2);
    corner(u0, v0, -1, -1, round3);
    corner(u1, v0, 1, -1, round4);
    return Path()..addPolygon(points, true);
  }

  void panel(
    double u0,
    double v0,
    double u1,
    double v1,
    double r,
    Color lit,
    Color dark,
    double opacity, {
    required bool roundStart,
    required bool roundEnd,
  }) {
    _shaded(
      _outline(u0, v0, u1, v1, r, roundEnd, roundStart, roundStart, roundEnd),
      _from,
      _to,
      lit,
      dark,
      opacity,
    );
  }

  void _shaded(
    Path path,
    Offset from,
    Offset to,
    Color a,
    Color b,
    double opacity,
  ) {
    if (a == b) {
      canvas.drawPath(path, _paint..color = a.withValues(alpha: opacity));
      return;
    }
    canvas.drawPath(
      path,
      _paint
        ..color = Colors.black.withValues(alpha: opacity)
        ..shader = ui.Gradient.linear(from, to, [a, b]),
    );
    _paint.shader = null;
  }

  /// Darkens the edges in [mask] (+u, -u, +v, -v), where a neighbour stands
  /// up against this face and keeps the light out.
  void shadeCorners(int mask, double opacity) {
    const h = 0.505, reach = 0.36;
    const dark = Color(0x8C000008), clear = Color(0x00000008);
    void edge(
      double au,
      double av,
      double bu,
      double bv,
      double iu,
      double iv,
    ) {
      final path = Path()
        ..addPolygon([
          _at(au, av),
          _at(bu, bv),
          _at(bu + iu, bv + iv),
          _at(au + iu, av + iv),
        ], true);
      _shaded(
        path,
        _at((au + bu) / 2, (av + bv) / 2),
        _at((au + bu) / 2 + iu, (av + bv) / 2 + iv),
        dark,
        clear,
        opacity,
      );
    }

    if (mask & 1 != 0) edge(h, -h, h, h, -reach, 0);
    if (mask & 2 != 0) edge(-h, -h, -h, h, reach, 0);
    if (mask & 4 != 0) edge(-h, h, h, h, 0, -reach);
    if (mask & 8 != 0) edge(-h, -h, h, -h, 0, reach);
  }

  void glyph(
    List<_Shape> shapes,
    Color color,
    double opacity, {
    bool lip = false,
  }) {
    final du = lip ? _lipU : 0.0, dv = lip ? _lipV : 0.0;
    final path = Path();
    for (final shape in shapes) {
      path.addPolygon([
        // Not along the shaft where it is cut, or the lip would lie across it.
        for (final (u, v) in shape) _at(u.abs() > 0.5 ? u : u + du, v + dv),
      ], true);
    }
    canvas.drawPath(path, _paint..color = color.withValues(alpha: opacity));
  }
}
