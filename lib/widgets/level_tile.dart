import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/block_worlds.dart';
import 'coin.dart';

/// A level in a level list, in either mode: a raised key in the colour of the
/// [world] it belongs to, or a padlock.
class LevelTile extends StatelessWidget {
  const LevelTile({
    super.key,
    required this.id,
    required this.size,
    required this.world,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
    this.boss = false,
  });

  final int id;
  final double size;
  final BlockWorld world;
  final bool unlocked;

  /// The furthest board reached — the one to play next.
  final bool isCurrent;
  final int stars;
  final bool boss;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.26);
    final Color top, bottom, edge, ink;
    if (isCurrent) {
      top = Color.lerp(world.bright, Colors.white, 0.25)!;
      bottom = world.bright;
      edge = Color.lerp(world.glow, Colors.black, 0.25)!;
      ink = world.deep;
    } else if (unlocked) {
      top = Color.lerp(world.glow, Colors.white, 0.12)!;
      bottom = Color.lerp(world.glow, Colors.black, 0.18)!;
      edge = Color.lerp(world.glow, Colors.black, 0.62)!;
      ink = Colors.white;
    } else {
      top = AppColors.surfaceHigh.withValues(alpha: 0.55);
      bottom = AppColors.surface.withValues(alpha: 0.55);
      edge = Colors.black.withValues(alpha: 0.35);
      ink = AppColors.muted.withValues(alpha: 0.75);
    }

    final Widget inside = !unlocked
        ? Icon(
            boss ? Icons.workspace_premium_rounded : Icons.lock_rounded,
            size: size * 0.34,
            color: ink,
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (boss)
                Icon(
                  Icons.workspace_premium_rounded,
                  size: size * 0.24,
                  color: ink,
                ),
              SizedBox(
                height: size * 0.38,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$id', style: boldText(size * 0.32, ink)),
                ),
              ),
              if (stars > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        Icons.star_rounded,
                        size: size * 0.19,
                        color: i < stars
                            ? const Color(0xFFFFD75E)
                            : Colors.black.withValues(alpha: 0.35),
                      ),
                  ],
                ),
            ],
          );

    return Semantics(
      button: unlocked,
      label: '$id',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: unlocked ? onTap : null,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: edge,
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: world.bright.withValues(alpha: 0.55),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          padding: EdgeInsets.only(bottom: math.max(3, size * 0.07)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, bottom],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: unlocked ? 0.20 : 0.05),
              ),
            ),
            child: Center(child: inside),
          ),
        ),
      ),
    );
  }
}

/// The name over a group of levels, a line fading out beside it, and how many
/// of its stars have been won.
class LevelsHeading extends StatelessWidget {
  const LevelsHeading({super.key, required this.name, required this.tint, this.stars});

  final String name;
  final Color tint;

  /// Left out while the group is still locked.
  final String? stars;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(name, style: boldText(15, tint, spacing: 1.8)),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tint.withValues(alpha: 0.5),
                    tint.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          if (stars != null) ...[
            const SizedBox(width: 12),
            Icon(Icons.star_rounded, size: 15, color: tint),
            const SizedBox(width: 3),
            Text(stars!, style: boldText(12, tint)),
          ],
        ],
      );
}
