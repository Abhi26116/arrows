import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

const _white = Color(0xFFFFFFFF);

/// The cube of the app icon, seen along its diagonal. The corner nearest to the
/// viewer at the bottom stands on [foot] and an edge is [unit] long.
///
/// tool/app_icon.dart draws the icon and the launch images with it, and the
/// splash takes it apart, so they are always one and the same.
class LogoCube {
  const LogoCube(this.foot, this.unit);

  /// The cube with its middle at [centre].
  LogoCube.around(Offset centre, double unit)
    : this(centre + Offset(0, unit * height / 2), unit);

  static const pink = Color(0xFFFF2F6E);
  static const violet = Color(0xFF7A45FF);
  static const amber = Color(0xFFFF9D0A);
  static const outline = Color(0xFF0B0A1C);

  /// How long an edge is in the launch image, which the splash starts from.
  static const double launchUnit = 78;

  final Offset foot;
  final double unit;

  /// How far a step along each edge goes on the canvas.
  static final double across = math.cos(math.pi / 6);
  static const double slope = 0.52;
  static const double upright = 1.02;

  /// From the lowest corner to the highest, in edges.
  static const double height = upright + 2 * slope;

  /// x runs to the back right, z to the back left and y up.
  Offset at(double x, double y, double z) =>
      foot + Offset((x - z) * across, -(x + z) * slope - y * upright) * unit;

  Path get hull => Path()
    ..addPolygon([
      at(0, 0, 0),
      at(1, 0, 0),
      at(1, 1, 0),
      at(1, 1, 1),
      at(0, 1, 1),
      at(0, 0, 1),
    ], true);

  void paint(Canvas canvas) {
    canvas.drawPath(hull, Paint()..color = outline);
    canvas.drawPath(
      hull,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = unit * 0.10,
    );
    _eachFace(canvas, (face) => face.paint(canvas));
  }

  /// The cube in one colour, for icons the phone tints itself: the arrows and
  /// the gaps between the faces are holes.
  void paintFlat(Canvas canvas) {
    canvas.saveLayer(null, Paint());
    _eachFace(canvas, (face) {
      canvas.drawRRect(LogoFace._tile, Paint()..color = _white);
      canvas.drawPath(
        face._arrow,
        LogoFace._stroke..blendMode = BlendMode.clear,
      );
    });
    canvas.restore();
  }

  /// Runs [draw] for each visible face with the canvas bent so that the face
  /// is the square from 0 to 1.
  void _eachFace(Canvas canvas, void Function(LogoFace) draw) {
    final right = at(1, 0, 0) - foot;
    final left = at(0, 0, 1) - foot;
    final down = foot - at(0, 1, 0);
    for (final (face, corner, u, v) in [
      (LogoFace.violet, at(0, 1, 0), right, down),
      (LogoFace.pink, at(0, 1, 1), -left, down),
      (LogoFace.amber, at(0, 1, 1), right, -left),
    ]) {
      canvas.save();
      canvas.transform(bend(corner, u, v));
      draw(face);
      canvas.restore();
    }
  }

  /// Puts the square from 0 to 1 at [corner], with its sides along [u] and [v].
  static Float64List bend(Offset corner, Offset u, Offset v) =>
      Float64List.fromList([
        u.dx, u.dy, 0, 0, //
        v.dx, v.dy, 0, 0, //
        0, 0, 1, 0, //
        corner.dx, corner.dy, 0, 1, //
      ]);
}

/// One face of the [LogoCube], drawn in the square from 0 to 1.
enum LogoFace {
  violet(LogoCube.violet, LogoCube.outline, 0.10, 0),
  pink(LogoCube.pink, LogoCube.pink, 0, math.pi),
  // Runs corner to corner, where there is more room.
  amber(LogoCube.amber, _white, 0.16, -math.pi / 4, reach: 0.37);

  const LogoFace(
    this._base,
    this._mix,
    this._much,
    this._turn, {
    this.reach = 0.27,
  });

  final Color _base, _mix;
  final double _much;

  /// The way the arrow points.
  final double _turn;

  /// Half the length of the arrow.
  final double reach;

  Color get color => Color.lerp(_base, _mix, _much)!;

  void paint(Canvas canvas) {
    final color = this.color;
    canvas.drawRRect(
      _tile,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0.35, 1), [
          Color.lerp(color, _white, 0.26)!,
          Color.lerp(color, const Color(0xFF2A0050), 0.10)!,
        ]),
    );
    // A lit rim at the top, a shaded one at the bottom.
    canvas.drawRRect(
      _tile.deflate(0.022),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.045
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xCCFFFFFF), Color(0x00FFFFFF), Color(0x33200040)],
          const [0, 0.45, 1],
        ),
    );
    canvas.drawPath(_arrow, _stroke);
  }

  static final _tile = RRect.fromRectAndRadius(
    const Rect.fromLTRB(0.055, 0.055, 0.945, 0.945),
    const Radius.circular(0.17),
  );

  static Paint get _stroke => Paint()
    ..color = _white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.17
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Path get _arrow {
    const wing = 0.22;
    final path = Path()
      ..moveTo(-reach, 0)
      ..lineTo(reach, 0)
      ..moveTo(reach - wing, -wing)
      ..lineTo(reach, 0)
      ..lineTo(reach - wing, wing);
    final turned = Matrix4.translationValues(0.5, 0.5, 0)..rotateZ(_turn);
    return path.transform(turned.storage);
  }
}
