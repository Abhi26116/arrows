import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../models/block_arrow.dart';
import '../theme/block_worlds.dart';
import 'block_camera.dart';
import 'block_effects.dart';
import 'block_painter.dart';

/// A 3D level turning slowly on its table, to look at and not to play.
class ShapePreview extends StatefulWidget {
  const ShapePreview({super.key, required this.level, required this.world});

  final BlockLevel level;
  final BlockWorld world;

  @override
  State<ShapePreview> createState() => _ShapePreviewState();
}

class _ShapePreviewState extends State<ShapePreview>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _yaw = ValueNotifier(-0.62);
  late final Ticker _ticker = createTicker((now) {
    _yaw.value = -0.62 + now.inMicroseconds / 1e6 * 0.35;
  });
  late List<BlockPose> _poses = _still();

  List<BlockPose> _still() => [
    for (final block in widget.level.blocks) BlockPose(block),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (calm && _ticker.isActive) _ticker.stop();
    if (!calm && !_ticker.isActive) _ticker.start();
  }

  @override
  void didUpdateWidget(ShapePreview old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level) _poses = _still();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _yaw.dispose();
    super.dispose();
  }

  /// Fitted to a little less than there is, so that the table has room below.
  BlockCamera _camera(Size size) => BlockCamera.fit(
    widget.level,
    Size(size.width, size.height * 0.84),
    yaw: _yaw.value % (2 * math.pi),
    pitch: 0.42,
  );

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: BlockPainter(
        poses: () => _poses,
        view: _camera,
        behind: (canvas, camera) => paintTurntable(
          canvas,
          camera,
          widget.level,
          widget.level.blocks,
          widget.world,
        ),
        repaint: _yaw,
      ),
    ),
  );
}
