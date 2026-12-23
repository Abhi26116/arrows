import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../theme/app_theme.dart';

/// Paper falling behind the win panel: two bursts from the lower corners, then
/// gone. Shows nothing when the player has animations turned off.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.colors});

  final List<Color> colors;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!calm && _time.value == 0) _time.forward();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ConfettiPainter(_time, widget.colors),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.time, this.colors) : super(repaint: time);

  final Animation<double> time;
  final List<Color> colors;

  static const _count = 110;
  static final List<List<double>> _seeds = () {
    final rng = math.Random(11);
    return [
      for (var i = 0; i < _count; i++)
        [for (var k = 0; k < 6; k++) rng.nextDouble()],
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (time.value == 0 || time.value == 1) return;
    final t = time.value * 3.2;
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final s = _seeds[i];
      final fromLeft = i.isEven;
      final since = t - 0.35 * s[5];
      if (since <= 0) continue;
      // Up and inward, slowed by the air, then drifting down.
      final up = size.height * (0.75 + 0.75 * s[0]);
      final across = size.width * (0.15 + 1.05 * s[1]) * (fromLeft ? 1 : -1);
      final slowed = (1 - math.exp(-2.4 * since)) / 2.4;
      final x =
          (fromLeft ? -10 : size.width + 10) +
          across * slowed * 1.9 +
          10 * math.sin(since * 4 + s[2] * 6);
      final y =
          size.height * 0.92 -
          up * slowed * 2.0 +
          size.height * 0.16 * since * since;
      if (y > size.height + 20) continue;
      final fade = ((3.0 - t) / 0.7).clamp(0.0, 1.0);
      final turn = since * (3 + 5 * s[3]) + s[4] * 6;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(turn);
      // Tumbling: the short side opens and closes.
      final w = 5.0 + 5 * s[3], h = (4 + 7 * s[2]) * math.cos(turn * 1.7).abs();
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w, height: h + 1),
            const Radius.circular(1.5),
          ),
          paint..color = colors[i % colors.length].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => true;
}

/// Three stars that land one after another, each with a chime.
class WinStars extends StatefulWidget {
  const WinStars({super.key, required this.stars});

  final int stars;

  @override
  State<WinStars> createState() => _WinStarsState();
}

class _WinStarsState extends State<WinStars>
    with SingleTickerProviderStateMixin {
  static const _wait = 320, _each = 260, _land = 420;
  static const _whole = _wait + 2 * _each + _land;

  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _whole),
  )..addListener(_chime);
  int _landed = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_time.value > 0) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _landed = 3;
      _time.value = 1;
    } else {
      _time.forward();
    }
  }

  void _chime() {
    final now = _time.value * _whole;
    while (_landed < widget.stars && now >= _wait + _landed * _each + 120) {
      _landed++;
      SoundService.instance.play(Sfx.star);
      SoundService.instance.hapticLight();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    builder: (context, _) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            // The middle one stands higher and larger.
            padding: EdgeInsets.only(
              left: 4,
              right: 4,
              bottom: i == 1 ? 10 : 0,
            ),
            child: _star(i, i == 1 ? 54 : 44),
          ),
      ],
    ),
  );

  Widget _star(int i, double size) {
    final on = i < widget.stars;
    final t = ((_time.value * _whole - _wait - i * _each) / _land).clamp(
      0.0,
      1.0,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.star_outline_rounded,
          size: size,
          color: AppColors.muted.withValues(alpha: 0.6),
        ),
        if (on && t > 0)
          Transform.scale(
            scale: 2.2 - 1.2 * Curves.easeOutBack.transform(t),
            child: Icon(
              Icons.star_rounded,
              size: size,
              color: AppColors.accent.withValues(alpha: math.min(1, t * 3)),
              shadows: [
                Shadow(
                  color: AppColors.accent.withValues(alpha: 0.7 * t),
                  blurRadius: 18,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "×5" over the board while blocks are leaving one after another.
class ComboBadge extends StatelessWidget {
  const ComboBadge({super.key, required this.count, required this.color});

  final int count;
  final Color color;

  /// Two in a row happens all the time and is not worth pointing out.
  static const int from = 3;

  @override
  Widget build(BuildContext context) {
    if (count < from) return const SizedBox.shrink();
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(count),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        builder: (context, t, child) {
          final pop = Curves.elasticOut.transform((t * 1.8).clamp(0.0, 1.0));
          return Opacity(
            opacity: ((1 - t) * 3.5).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: calm ? 1 : 0.6 + 0.4 * pop,
              child: child,
            ),
          );
        },
        child: Text(
          '×$count',
          style: TextStyle(
            fontFamily: 'DMSans',
            fontVariations: const [FontVariation('wght', 800)],
            fontWeight: FontWeight.w800,
            // Grows with the streak, up to a point.
            fontSize: 30.0 + 2 * math.min(count, 12),
            color: Color.lerp(color, Colors.white, 0.55),
            shadows: [
              Shadow(color: color, blurRadius: 22),
              const Shadow(color: Color(0x99000000), offset: Offset(0, 2)),
            ],
          ),
        ),
      ),
    );
  }
}
