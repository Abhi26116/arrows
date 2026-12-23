import 'dart:math' as math;
import 'dart:ui';

import '../models/block_arrow.dart';

/// A point or direction in the lattice. A cell's centre sits on its integer
/// coordinates, so the cell fills half a unit to each side of them.
typedef Vec3 = (double x, double y, double z);

/// Turns the shape and projects it onto the screen.
///
/// The camera stands still and the shape turns in front of it like an object
/// on a turntable: [yaw] spins it, [pitch] tips it toward the player. It never
/// rolls, so "up" stays up however it is turned.
class BlockCamera {
  BlockCamera({
    required this.yaw,
    required this.pitch,
    required this.centre,
    required this.distance,
    required this.focal,
    required this.origin,
  }) : _sinYaw = math.sin(yaw),
       _cosYaw = math.cos(yaw),
       _sinPitch = math.sin(pitch),
       _cosPitch = math.cos(pitch);

  /// Frames [level] in [size] so that no turn can push a corner out of it.
  factory BlockCamera.fit(
    BlockLevel level,
    Size size, {
    required double yaw,
    required double pitch,
  }) {
    final hx = level.sizeX / 2, hy = level.sizeY / 2, hz = level.sizeZ / 2;
    // Turning sweeps the shape round its upright axis, so its width is the
    // diagonal of its footprint. Tipping can stand it on its full diagonal.
    final across = math.sqrt(hx * hx + hz * hz);
    final around = math.sqrt(across * across + hy * hy);
    final distance = math.max(9.0, around * 4);
    // How large the farthest corner can look, per unit of focal length: in any
    // direction at all, and then to the side only. Sideways it is as far out
    // as the footprint allows, unless leaning toward the eye makes a corner
    // look larger from less far out.
    final reach = math.sqrt(distance * distance - around * around);
    final tallest = around / reach;
    final widest = across < around * reach / distance
        ? across / (distance - hy)
        : tallest;
    final focal = [
      (size.width / 2 - 10) / widest,
      (size.height / 2 - 6) / tallest,
      math.max(_maxCell, size.shortestSide * 0.14) * distance,
    ].reduce(math.min);
    return BlockCamera(
      yaw: yaw,
      pitch: pitch,
      centre: (hx - 0.5, hy - 0.5, hz - 0.5),
      distance: distance,
      focal: math.max(1, focal),
      origin: size.center(Offset.zero),
    );
  }

  /// Largest a cell is drawn on a phone, in logical pixels; a tablet gets a
  /// share of its width. Without a cap the three-block first level would fill
  /// the screen.
  static const double _maxCell = 84;

  /// Short of straight up or down, where a sideways drag would only spin the
  /// picture, yet steep enough to look right down any shaft.
  static const double maxPitch = 88 * math.pi / 180;

  /// Depths are clamped here so nothing divides by zero on its way past the
  /// eye. [tooClose] drops a cube before it gets that near.
  static const double _near = 1;

  final double yaw;
  final double pitch;
  final Vec3 centre;
  final double distance;
  final double focal;
  final Offset origin;
  final double _sinYaw, _cosYaw, _sinPitch, _cosPitch;

  /// Where the player's eye is, in lattice coordinates.
  late final Vec3 eye = (
    centre.$1 - _sinYaw * _cosPitch * distance,
    centre.$2 + _sinPitch * distance,
    centre.$3 + _cosYaw * _cosPitch * distance,
  );

  /// [v] as seen by the player: x right, y up, z toward the eye.
  Vec3 turn(Vec3 v) {
    final x = v.$1 * _cosYaw + v.$3 * _sinYaw;
    final z = v.$3 * _cosYaw - v.$1 * _sinYaw;
    return (
      x,
      v.$2 * _cosPitch - z * _sinPitch,
      v.$2 * _sinPitch + z * _cosPitch,
    );
  }

  /// How far in front of the eye [p] is.
  double depthOf(Vec3 p) =>
      distance -
      turn((p.$1 - centre.$1, p.$2 - centre.$2, p.$3 - centre.$3)).$3;

  bool tooClose(Vec3 p) => depthOf(p) < 2 * _near;

  Offset project(double px, double py, double pz) {
    final x0 = px - centre.$1, y0 = py - centre.$2, z0 = pz - centre.$3;
    final x = x0 * _cosYaw + z0 * _sinYaw;
    final z = z0 * _cosYaw - x0 * _sinYaw;
    final y = y0 * _cosPitch - z * _sinPitch;
    final depth = distance - (y0 * _sinPitch + z * _cosPitch);
    final scale = focal / math.max(_near, depth);
    return Offset(origin.dx + x * scale, origin.dy - y * scale);
  }

  /// Direction from the eye through screen point [at], in lattice coordinates.
  Vec3 _rayThrough(Offset at) {
    final x = (at.dx - origin.dx) / focal;
    final y = -(at.dy - origin.dy) / focal;
    // The view direction is (x, y, -1); turn it back into the lattice.
    final z = y * -_sinPitch - _cosPitch;
    final up = y * _cosPitch - _sinPitch;
    return (x * _cosYaw - z * _sinYaw, up, x * _sinYaw + z * _cosYaw);
  }

  /// The nearest of [cells] under screen point [at], or null.
  Cell3? pick(Offset at, Iterable<Cell3> cells) {
    final ray = _rayThrough(at);
    Cell3? best;
    var bestAt = double.infinity;
    for (final cell in cells) {
      final t = _enter(ray, cell);
      if (t != null && t < bestAt) {
        bestAt = t;
        best = cell;
      }
    }
    return best;
  }

  /// Distance along [ray] at which it enters [cell], or null if it misses.
  double? _enter(Vec3 ray, Cell3 cell) {
    var near = 0.0;
    var far = double.infinity;
    bool clip(double from, double dir, int c) {
      if (dir.abs() < 1e-9) return (from - c).abs() <= 0.5;
      final a = (c - 0.5 - from) / dir;
      final b = (c + 0.5 - from) / dir;
      near = math.max(near, math.min(a, b));
      far = math.min(far, math.max(a, b));
      return near <= far;
    }

    return clip(eye.$1, ray.$1, cell.$1) &&
            clip(eye.$2, ray.$2, cell.$2) &&
            clip(eye.$3, ray.$3, cell.$3)
        ? near
        : null;
  }
}

/// One cell-sized cube to be drawn, possibly part-way through a slide.
class LatticeCube {
  const LatticeCube(this.position, {this.slidingAxis});

  final Vec3 position;

  /// The axis it is moving along, or null while it sits on the lattice.
  final int? slidingAxis;

  double along(int axis) => switch (axis) {
    0 => position.$1,
    1 => position.$2,
    _ => position.$3,
  };
}

double _axisOf(Vec3 v, int axis) =>
    axis == 0 ? v.$1 : (axis == 1 ? v.$2 : v.$3);

/// Orders [cubes] so that drawing them one after another hides what it should:
/// a cube always comes after everything it covers.
///
/// Flutter's canvas has no depth buffer, but cubes on a lattice do not need
/// one. Any two of them are separated by a plane between two cells, and the
/// one on the eye's side is in front. Sorting by distance from the eye one
/// axis at a time follows from that — as long as an axis something is sliding
/// along is compared last, since that is the only one on which a moving cube
/// can sit across a plane.
List<T> backToFront<T extends LatticeCube>(List<T> cubes, Vec3 eye) {
  final sliding = <int>{
    for (final c in cubes)
      if (c.slidingAxis != null) c.slidingAxis!,
  };
  if (sliding.length > 1) return _backToFrontPairwise(cubes, eye);

  final axes = [
    for (var a = 0; a < 3; a++)
      if (!sliding.contains(a)) a,
    ...sliding,
  ];
  return [...cubes]..sort((a, b) {
    for (final axis in axes) {
      final from = _axisOf(eye, axis);
      final da = (a.along(axis) - from).abs();
      final db = (b.along(axis) - from).abs();
      if ((da - db).abs() > 1e-6) return db.compareTo(da);
    }
    return 0;
  });
}

/// Whether [a] has to be drawn before [b]: true when some plane between them
/// shows that [a] cannot cover [b], and none shows the opposite.
bool drawsBefore(LatticeCube a, LatticeCube b, Vec3 eye) {
  var aFirst = false;
  var bFirst = false;
  for (var axis = 0; axis < 3; axis++) {
    final pa = a.along(axis), pb = b.along(axis);
    if ((pa - pb).abs() < 1 - 1e-6) continue;
    final from = _axisOf(eye, axis);
    // The gap between the two cubes on this axis, and which side is which.
    final low = math.min(pa, pb) + 0.5;
    final high = math.max(pa, pb) - 0.5;
    // Seen from above the gap the lower cube is the hidden one, and from
    // below it the upper one. An eye level with the gap sees both.
    final lowerHidden = from >= low - 1e-6;
    final upperHidden = from <= high + 1e-6;
    if (pa < pb ? lowerHidden : upperHidden) aFirst = true;
    if (pa < pb ? upperHidden : lowerHidden) bFirst = true;
  }
  return aFirst && !bFirst;
}

/// The general case, for when blocks are sliding along different axes at once:
/// compares every pair and emits a cube once everything behind it is out.
List<T> _backToFrontPairwise<T extends LatticeCube>(List<T> cubes, Vec3 eye) {
  final n = cubes.length;
  final waitingOn = List.filled(n, 0);
  final covers = List.generate(n, (_) => <int>[]);
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      if (drawsBefore(cubes[i], cubes[j], eye)) {
        covers[i].add(j);
        waitingOn[j]++;
      } else if (drawsBefore(cubes[j], cubes[i], eye)) {
        covers[j].add(i);
        waitingOn[i]++;
      }
    }
  }
  double far(int i) {
    final (x, y, z) = cubes[i].position;
    final dx = x - eye.$1, dy = y - eye.$2, dz = z - eye.$3;
    return dx * dx + dy * dy + dz * dz;
  }

  final out = <T>[];
  final done = List.filled(n, false);
  final ready = [
    for (var i = 0; i < n; i++)
      if (waitingOn[i] == 0) i,
  ];
  while (out.length < n) {
    int next;
    if (ready.isNotEmpty) {
      next = ready.removeLast();
      if (done[next]) continue;
    } else {
      // Three cubes in flight can, for a frame, each cover the next. Nothing
      // draws that correctly in one pass; the farthest first is close enough.
      next = [
        for (var i = 0; i < n; i++)
          if (!done[i]) i,
      ].reduce((a, b) => far(a) >= far(b) ? a : b);
    }
    done[next] = true;
    out.add(cubes[next]);
    for (final j in covers[next]) {
      if (--waitingOn[j] == 0 && !done[j]) ready.add(j);
    }
  }
  return out;
}
