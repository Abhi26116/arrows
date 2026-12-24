import 'dart:math' as math;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../logic/rewards.dart';
import '../theme/app_theme.dart';

/// The gold everything about coins and rewards is painted in, whatever the
/// theme: a coin should look like a coin.
class Gold {
  Gold._();
  static const light = Color(0xFFFFE9A6);
  static const main = Color(0xFFFFC93C);
  static const deep = Color(0xFFB8770B);
  static const ink = Color(0xFF3B2500);
}

/// Bold text in the app's face.
TextStyle boldText(double size, Color color, {double spacing = 0}) => TextStyle(
      fontFamily: 'DMSans',
      fontVariations: const [FontVariation('wght', 700)],
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: spacing,
      color: color,
    );

/// A gold coin with the game's arrow struck into it.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _CoinPainter());
}

class _CoinPainter extends CustomPainter {
  const _CoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final paint = Paint();
    canvas.drawCircle(c, r, paint..color = Gold.deep);
    canvas.drawCircle(
      c.translate(0, -r * 0.07),
      r * 0.93,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Gold.light, Gold.main, Color(0xFFF0A41C)],
        ).createShader(Offset.zero & size),
    );
    paint.shader = null;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawCircle(
      c.translate(0, -r * 0.07),
      r * 0.72,
      line
        ..strokeWidth = r * 0.09
        ..color = Gold.deep.withValues(alpha: 0.55),
    );
    final up = c.translate(0, -r * 0.07);
    canvas.drawPath(
      Path()
        ..moveTo(up.dx, up.dy + r * 0.38)
        ..lineTo(up.dx, up.dy - r * 0.36)
        ..moveTo(up.dx - r * 0.30, up.dy - r * 0.07)
        ..lineTo(up.dx, up.dy - r * 0.38)
        ..lineTo(up.dx + r * 0.30, up.dy - r * 0.07),
      line
        ..strokeWidth = r * 0.20
        ..color = Gold.deep,
    );
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

/// A number that runs up or down to its new value instead of jumping there.
class RollingNumber extends StatelessWidget {
  const RollingNumber(this.value, {super.key, required this.style, this.from});

  final int value;
  final int? from;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: (from ?? value).toDouble(),
        end: value.toDouble(),
      ),
      duration: Duration(milliseconds: calm ? 0 : 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${v.round()}', style: style),
    );
  }
}

/// How many coins there are. Tapping it leads to where they can be spent.
class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.coins, this.onTap});

  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: AppLocalizations.of(context).coinsCount(coins),
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.fromLTRB(8, 0, 14, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Gold.main.withValues(alpha: 0.12),
              border: Border.all(color: Gold.main.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(size: 25),
                const SizedBox(width: 7),
                RollingNumber(coins, style: boldText(16, Gold.light)),
              ],
            ),
          ),
        ),
      );
}

/// What a prize holds, in pictures: a coin and how many, a bulb and how many.
class PrizeRow extends StatelessWidget {
  const PrizeRow(this.prize, {super.key, this.size = 22, this.color});

  final Prize prize;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = boldText(size * 0.8, color ?? Gold.light);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prize.coins > 0) ...[
          CoinIcon(size: size),
          SizedBox(width: size * 0.25),
          Text('${prize.coins}', style: text),
        ],
        if (prize.coins > 0 && prize.hints > 0) SizedBox(width: size * 0.5),
        if (prize.hints > 0) ...[
          Icon(Icons.lightbulb_rounded, size: size, color: AppColors.accentSoft),
          SizedBox(width: size * 0.12),
          Text('${prize.hints}', style: text),
        ],
      ],
    );
  }
}

/// Gives a little under the finger, so that a card feels like a button.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.child, this.label});

  final VoidCallback? onTap;
  final Widget child;

  /// What a screen reader says in place of everything inside.
  final String? label;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onTap != null && _down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: widget.onTap != null,
        label: widget.label,
        excludeSemantics: widget.label != null,
        onTap: widget.label == null ? null : widget.onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: AnimatedScale(
            scale: _down ? 0.965 : 1,
            duration: const Duration(milliseconds: 110),
            child: widget.child,
          ),
        ),
      );
}

/// The card of the home screen and its relatives: lit from one corner in
/// [tint], with an edge that catches the light.
class GlowCard extends StatelessWidget {
  const GlowCard({
    super.key,
    required this.tint,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.strength = 1,
    this.radius = 24,
    this.height,
  });

  final Color tint;
  final Widget child;
  final EdgeInsets padding;

  /// How strongly the card is lit, from 0 to 1.
  final double strength;
  final double radius;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final base = AppColors.surface;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(base, tint, 0.34 * strength)!,
            Color.lerp(base, tint, 0.10 * strength)!,
          ],
        ),
        border: Border.all(
          color: Color.lerp(
            AppColors.surfaceHigh,
            tint,
            0.55 * strength,
          )!,
          width: 1.2,
        ),
      ),
      child: child,
    );
  }
}

/// A sheet of light that now and then sweeps across its child, to point at the
/// one button that matters most.
class Shine extends StatefulWidget {
  const Shine({super.key, required this.child, this.radius = 18});

  final Widget child;
  final double radius;

  @override
  State<Shine> createState() => _ShineState();
}

class _ShineState extends State<Shine> with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.radius),
                  child: CustomPaint(painter: _ShinePainter(_time)),
                ),
              ),
            ),
          ),
        ],
      );
}

class _ShinePainter extends CustomPainter {
  _ShinePainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    // Across in the first fifth of the time, then a long rest.
    final t = time.value / 0.2;
    if (t >= 1) return;
    final w = math.max(40.0, size.width * 0.22);
    final x = -w * 1.6 + (size.width + w * 3.2) * t;
    canvas.drawPath(
      Path()
        ..moveTo(x, size.height)
        ..lineTo(x + w, size.height)
        ..lineTo(x + w + size.height * 0.5, 0)
        ..lineTo(x + size.height * 0.5, 0)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
  }

  @override
  bool shouldRepaint(_ShinePainter old) => false;
}
