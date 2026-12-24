import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'coin.dart';
import 'logo_cube.dart';

/// A newer version is on the store. True if the player wants it now.
Future<bool> showUpdate(BuildContext context, {String? from, String? to}) {
  final l = AppLocalizations.of(context);
  return _show(
    context,
    title: l.updateTitle,
    body: l.updateBody,
    yes: l.updateNow,
    icon: Icons.download_rounded,
    from: from,
    to: to,
  );
}

/// The update is downloaded. True if the game may restart now.
Future<bool> showUpdateReady(BuildContext context) {
  final l = AppLocalizations.of(context);
  return _show(
    context,
    title: l.updateReadyTitle,
    body: l.updateReadyBody,
    yes: l.updateRestart,
    icon: Icons.restart_alt_rounded,
  );
}

Future<bool> _show(
  BuildContext context, {
  required String title,
  required String body,
  required String yes,
  required IconData icon,
  String? from,
  String? to,
}) async {
  final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: Duration(milliseconds: calm ? 120 : 380),
    transitionBuilder: (_, animation, __, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: calm
          ? child
          : ScaleTransition(
              scale: Tween(begin: 0.82, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              ),
              child: child,
            ),
    ),
    pageBuilder: (context, _, __) => SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 176, child: _Cube(calm: calm)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: boldText(22, AppColors.ink),
                        ),
                        if (from != null && to != null) ...[
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Versions(from: from, to: to),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context, true),
                          icon: Icon(icon),
                          label: Text(yes),
                        ),
                        const SizedBox(height: 2),
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(
                            AppLocalizations.of(context).updateLater,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return answer ?? false;
}

/// The version on the phone, and the one it would become.
class _Versions extends StatelessWidget {
  const _Versions({required this.from, required this.to});

  final String from, to;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(from, style: boldText(14, AppColors.muted)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.muted,
              ),
            ),
            Text(to, style: boldText(14, AppColors.accentSoft)),
          ],
        ),
      );
}

/// The cube of the icon on its ring, in the light of the splash. It hovers.
class _Cube extends StatefulWidget {
  const _Cube({required this.calm});

  final bool calm;

  @override
  State<_Cube> createState() => _CubeState();
}

class _CubeState extends State<_Cube> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.calm) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(painter: _CubePainter(_c)),
      );
}

class _CubePainter extends CustomPainter {
  _CubePainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static const _cyan = Color(0xFF7DE8FF);

  @override
  void paint(Canvas canvas, Size size) {
    const unit = 56.0;
    final turn = clock.value * 2 * math.pi;
    final lift = 4 + 4 * math.sin(turn);
    final middle = size.center(const Offset(0, -2));
    final all = Offset.zero & size;
    canvas
      ..clipRect(all)
      ..drawRect(
        all,
        Paint()
          ..shader = ui.Gradient.linear(
            all.topLeft,
            all.bottomRight,
            const [Color(0xFF12A5DE), Color(0xFF2456DC), Color(0xFF3F1BAE)],
            const [0, 0.5, 1],
          ),
      );

    final rays = Path();
    final far = size.longestSide;
    for (var n = 0; n < 10; n++) {
      final angle = (n + clock.value) * math.pi / 5;
      rays
        ..moveTo(middle.dx, middle.dy)
        ..lineTo(
          middle.dx + far * math.cos(angle - 0.12),
          middle.dy + far * math.sin(angle - 0.12),
        )
        ..lineTo(
          middle.dx + far * math.cos(angle + 0.12),
          middle.dy + far * math.sin(angle + 0.12),
        )
        ..close();
    }
    canvas
      ..drawPath(
        rays,
        Paint()
          ..shader = ui.Gradient.radial(middle, far * 0.7, [
            _cyan.withValues(alpha: 0.26),
            _cyan.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(
        middle,
        unit * 2,
        Paint()
          ..shader = ui.Gradient.radial(middle, unit * 2, const [
            Color(0x999AF0FF),
            Color(0x009AF0FF),
          ]),
      );

    final foot = middle + const Offset(0, unit * LogoCube.height / 2);
    final ring = foot - const Offset(0, unit * 0.30);
    Rect oval(double by) => Rect.fromCenter(
          center: ring,
          width: unit * 2.3 * by,
          height: unit * 1.15 * by,
        );
    canvas.drawOval(
      oval(0.8),
      Paint()..color = const Color(0x4D040418),
    );
    final line = Paint()..style = PaintingStyle.stroke;
    // One wave after the other runs out from the ring.
    for (final late in const [0.0, 0.5]) {
      final p = (clock.value * 2 + late) % 1;
      canvas.drawOval(
        oval(1 + 0.9 * p),
        line
          ..strokeWidth = 1.5
          ..color = _cyan.withValues(alpha: 0.5 * (1 - p)),
      );
    }
    for (final (by, width, alpha) in const [
      (1.0, 9.0, 0.16),
      (1.0, 2.2, 1.0),
      (0.86, 1.0, 0.45),
    ]) {
      canvas.drawOval(
        oval(by),
        line
          ..strokeWidth = width
          ..color = _cyan.withValues(alpha: alpha),
      );
    }
    LogoCube(foot - Offset(0, lift), unit).paint(canvas);
  }

  @override
  bool shouldRepaint(_CubePainter old) => old.clock != clock;
}
