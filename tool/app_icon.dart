// Draws the app icon: the game's cube on its lit ring, one arrow running out
// of each face.
//
//   flutter test tool/app_icon.dart
//   python3 tool/generate_icons.py          # every size, from what this drew
//   python3 tool/generate_store_assets.py   # the Play icon
//
// Writes the icon itself to assets/icon/app_icon.png and the layers of the
// Android adaptive icon to tool/icon/. All of them are 1024 pixels wide.
//
// Also writes the cube the phone shows while the app starts, straight into the
// iOS and Android projects. The splash begins with the same cube in the same
// place.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:arrows_game/widgets/logo_cube.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;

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
        ..maskFilter = blur == 0
            ? null
            : MaskFilter.blur(BlurStyle.normal, n * blur),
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
LogoCube _centred(double edge) => LogoCube(
  Offset(_size / 2, _size * (0.5 + edge * LogoCube.height / 2)),
  _size * edge,
);

Future<void> _write(
  String path,
  void Function(Canvas) draw, {
  double size = _size,
}) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

/// The launch image is this wide, in points. Android 12 shows a picture of 288
/// and cuts it to a circle of 192; launch_logo_round.xml adds the rest.
const _launch = 180.0;

const _ios = 'ios/Runner/Assets.xcassets/LaunchImage.imageset';
const _android = 'android/app/src/main/res';

void main() {
  test('icon', () async {
    await _write('assets/icon/app_icon.png', (canvas) {
      _backdrop(canvas);
      const LogoCube(
        Offset(_size * 0.5, _size * 0.895),
        _size * 0.405,
      ).paint(canvas);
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

  test('launch images', () async {
    for (final (path, scale) in [
      ('$_ios/LaunchImage.png', 1.0),
      ('$_ios/LaunchImage@2x.png', 2.0),
      ('$_ios/LaunchImage@3x.png', 3.0),
      ('$_android/drawable-mdpi/launch_logo.png', 1.0),
      ('$_android/drawable-hdpi/launch_logo.png', 1.5),
      ('$_android/drawable-xhdpi/launch_logo.png', 2.0),
      ('$_android/drawable-xxhdpi/launch_logo.png', 3.0),
      ('$_android/drawable-xxxhdpi/launch_logo.png', 4.0),
    ]) {
      final size = _launch * scale;
      await _write(
        path,
        LogoCube.around(
          Offset(size / 2, size / 2),
          LogoCube.launchUnit * scale,
        ).paint,
        size: size,
      );
    }
  });
}
