// Draws the app icon: the game's cube on its lit ring, one arrow running out
// of each face.
//
//   flutter test tool/app_icon.dart
//   python3 tool/generate_icons.py          # every size, from what this drew
//   python3 tool/generate_store_assets.py   # the Play icon
//
// Writes the icon itself to assets/icon/app_icon.png and the layers of the
// Android adaptive icon to tool/icon/. All of them are 1024 pixels wide.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;

const _pink = Color(0xFFFF2F6E);
const _violet = Color(0xFF7A45FF);
const _amber = Color(0xFFFF9D0A);
const _outline = Color(0xFF0B0A1C);
const _white = Color(0xFFFFFFFF);

/// The cube on the canvas, seen along its diagonal. The corner nearest to the
/// viewer at the bottom stands on [foot] and an edge is [unit] long.
class _Cube {
  const _Cube(this.foot, this.unit);

  final Offset foot;
  final double unit;

  static final _across = math.cos(math.pi / 6);
  static const _slope = 0.52;
  static const _upright = 1.02;

  /// From the lowest corner to the highest, in edges.
  static const height = _upright + 2 * _slope;

  /// x runs to the back right, z to the back left and y up.
  Offset at(double x, double y, double z) =>
      foot +
      Offset((x - z) * _across, -(x + z) * _slope - y * _upright) * unit;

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
    canvas.drawPath(hull, Paint()..color = _outline);
    canvas.drawPath(
      hull,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = unit * 0.10,
    );
    _eachFace(canvas, (color, turn) {
      _tile(canvas, color);
      canvas.drawPath(_arrow(turn), _stroke(_white));
    });
  }

  /// The cube in one colour, for icons the phone tints itself: the arrows and
  /// the gaps between the faces are holes.
  void paintFlat(Canvas canvas) {
    canvas.saveLayer(null, Paint());
    _eachFace(canvas, (_, turn) {
      canvas.drawRRect(_face, Paint()..color = _white);
      canvas.drawPath(
        _arrow(turn),
        _stroke(_white)..blendMode = BlendMode.clear,
      );
    });
    canvas.restore();
  }

  /// Runs [draw] for each visible face with the canvas bent so that the face
  /// is the square from 0 to 1, and with the way its arrow points.
  void _eachFace(Canvas canvas, void Function(Color, double) draw) {
    final right = at(1, 0, 0) - foot;
    final left = at(0, 0, 1) - foot;
    final down = foot - at(0, 1, 0);
    for (final (corner, u, v, color, turn) in [
      (at(0, 1, 0), right, down, Color.lerp(_violet, _outline, 0.10)!, 0.0),
      (at(0, 1, 1), -left, down, _pink, math.pi),
      (
        at(0, 1, 1),
        right,
        -left,
        Color.lerp(_amber, _white, 0.16)!,
        -math.pi / 4,
      ),
    ]) {
      canvas.save();
      canvas.transform(
        Float64List.fromList([
          u.dx, u.dy, 0, 0, //
          v.dx, v.dy, 0, 0, //
          0, 0, 1, 0, //
          corner.dx, corner.dy, 0, 1, //
        ]),
      );
      draw(color, turn);
      canvas.restore();
    }
  }

  static final _face = RRect.fromRectAndRadius(
    const Rect.fromLTRB(0.055, 0.055, 0.945, 0.945),
    const Radius.circular(0.17),
  );

  static void _tile(Canvas canvas, Color color) {
    canvas.drawRRect(
      _face,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0.35, 1), [
          Color.lerp(color, _white, 0.26)!,
          Color.lerp(color, const Color(0xFF2A0050), 0.10)!,
        ]),
    );
    // A lit rim at the top, a shaded one at the bottom.
    canvas.drawRRect(
      _face.deflate(0.022),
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
  }

  static Paint _stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.17
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Path _arrow(double turn) {
    // The top one runs corner to corner, where there is more room.
    final reach = turn == -math.pi / 4 ? 0.37 : 0.27;
    const wing = 0.22;
    final path = Path()
      ..moveTo(-reach, 0)
      ..lineTo(reach, 0)
      ..moveTo(reach - wing, -wing)
      ..lineTo(reach, 0)
      ..lineTo(reach - wing, wing);
    final turned = Matrix4.translationValues(0.5, 0.5, 0)..rotateZ(turn);
    return path.transform(turned.storage);
  }
}

/// The light, the ring and the cube's shadow, in a frame of [_size]. [bleed] is
/// how far the light carries on past the frame on every side, and [ring] how
/// wide the ring is.
void _backdrop(Canvas canvas, {double bleed = 0, double ring = 0.89}) {
  const n = _size;
  final all = (Offset.zero & const Size(n, n)).inflate(bleed);
  canvas.drawRect(
    all,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(n * 0.1, 0),
        const Offset(n * 0.9, n),
        const [Color(0xFF14C3F0), Color(0xFF2563EB), Color(0xFF4A1FC0)],
        const [0, 0.5, 1],
      ),
  );
  const glow = Color(0xFF9AF0FF);
  canvas.drawRect(
    all,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(n * 0.5, n * 0.4),
        n * 0.62,
        [
          glow.withValues(alpha: 0.60),
          glow.withValues(alpha: 0.21),
          glow.withValues(alpha: 0),
        ],
        const [0, 0.5, 1],
      ),
  );

  const centre = Offset(n * 0.5, n * 0.765);
  void oval(double width, double line, double alpha, {double blur = 0}) {
    canvas.drawOval(
      Rect.fromCenter(center: centre, width: n * width, height: n * width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = n * line
        ..color = const Color(0xFF7DE8FF).withValues(alpha: alpha)
        ..maskFilter =
            blur == 0 ? null : MaskFilter.blur(BlurStyle.normal, n * blur),
    );
  }

  oval(ring, 0.05, 0.35, blur: 0.022);
  oval(ring, 0.013, 1);
  oval(ring * 0.86, 0.006, 0.45);

  canvas.drawOval(
    Rect.fromCenter(
      center: const Offset(n * 0.5, n * 0.80),
      width: n * 0.76,
      height: n * 0.30,
    ),
    Paint()
      ..color = const Color(0x99040418)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, n * 0.03),
  );
}

/// A cube in the middle of the canvas, [edge] of its width to an edge.
_Cube _centred(double edge) => _Cube(
      Offset(_size / 2, _size * (0.5 + edge * _Cube.height / 2)),
      _size * edge,
    );

Future<void> _write(String path, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image =
      await recorder.endRecording().toImage(_size.toInt(), _size.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test('icon', () async {
    await _write('assets/icon/app_icon.png', (canvas) {
      _backdrop(canvas);
      const _Cube(Offset(_size * 0.5, _size * 0.895), _size * 0.405)
          .paint(canvas);
    });

    // An adaptive layer is 108dp wide, of which the phone shows the middle 72
    // through a mask of its own shape, often a circle.
    await _write('tool/icon/background.png', (canvas) {
      canvas.translate(_size / 6, _size / 6);
      canvas.scale(2 / 3);
      _backdrop(canvas, bleed: _size / 4, ring: 0.76);
    });
    // ic_launcher.xml insets these two, which leaves them about those 72dp.
    await _write('tool/icon/foreground.png', _centred(0.37).paint);
    await _write('tool/icon/monochrome.png', _centred(0.34).paintFlat);
  });
}
