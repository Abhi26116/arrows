import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One level in a level list: its number and stars, or a padlock.
class LevelTile extends StatelessWidget {
  const LevelTile({
    super.key,
    required this.id,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
  });

  final int id;
  final bool unlocked;

  /// The furthest board reached — the one to play next.
  final bool isCurrent;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cleared = stars > 0;
    final Color background;
    final Color border;
    if (isCurrent) {
      background = AppColors.accent.withOpacity(0.16);
      border = AppColors.accent;
    } else if (cleared) {
      background = AppColors.surface;
      border = AppColors.accent.withOpacity(0.35);
    } else if (unlocked) {
      background = AppColors.surface;
      border = AppColors.surfaceHigh;
    } else {
      background = AppColors.surface.withOpacity(0.4);
      border = Colors.transparent;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: isCurrent ? 1.6 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!unlocked)
                Icon(
                  Icons.lock_rounded,
                  color: AppColors.muted.withOpacity(0.7),
                  size: 22,
                )
              else ...[
                Text(
                  '$id',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontVariations: const [FontVariation('wght', 700)],
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Icon(
                      i < stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 12,
                      color: i < stars
                          ? AppColors.accent
                          : AppColors.muted.withOpacity(0.45),
                    );
                  }),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
