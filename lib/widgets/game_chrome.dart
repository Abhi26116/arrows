import 'package:flutter/material.dart';
import 'package:arrows_game/l10n/app_localizations.dart';

import '../config/app_config.dart';
import '../logic/game_controller.dart';
import '../services/ads_service.dart';
import '../services/iap_service.dart';
import '../theme/app_theme.dart';
import 'app_chrome.dart';
import 'celebration.dart';
import 'reward_panels.dart';

// What a board is played inside of, whichever kind of board it is: the 2D and
// the 3D screen share the hearts, the hint button and every panel and question
// here, so the two modes stay one game.

/// Shows [child] in the card that drops in over a finished board. It can only
/// be left through one of its own buttons, unless it is [dismissible].
///
/// [behind] is drawn between the board and the card.
Future<void> showGamePanel(
  BuildContext context,
  Widget child, {
  Widget? behind,
  bool dismissible = false,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'panel',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, anim, secondary) {
      final card = ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.surfaceHigh),
              ),
              // Only a very short screen, or very large text, has to scroll.
              child: SingleChildScrollView(child: child),
            ),
          ),
        ),
      );
      if (behind == null) return card;
      return Stack(
        fit: StackFit.expand,
        children: [IgnorePointer(child: behind), card],
      );
    },
  );
}

class WinPanel extends StatelessWidget {
  const WinPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.mistakes,
    required this.hints,
    required this.stars,
    required this.hasNext,
    required this.onReplay,
    required this.onNext,
    this.coins = 0,
    this.onShare,
  });

  final String title;
  final String subtitle;
  final int mistakes;
  final int hints;
  final int stars;

  /// Whether the main button goes on to another board or just closes this one.
  final bool hasNext;
  final VoidCallback onReplay;
  final VoidCallback onNext;

  /// What the win paid.
  final int coins;

  /// Offers to pass the result on, when there is something to say about it.
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: 'DMSans',
              fontVariations: const [FontVariation('wght', 700)],
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 8),
        Text(
          l.gameMissHint(mistakes, hints),
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
        WinStars(stars: stars),
        WinCoins(coins: coins),
        if (onShare != null) ...[
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(l.share),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onReplay,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: BorderSide(color: AppColors.surfaceHigh),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(l.gameReplay),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: onNext,
                child: Text(hasNext ? l.gameNext : l.gameDone),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class OutOfHeartsPanel extends StatelessWidget {
  const OutOfHeartsPanel({
    super.key,
    required this.cleared,
    required this.total,
    required this.onExtraHeart,
    required this.onQuit,
    required this.onRetry,
  });

  final int cleared;
  final int total;
  final VoidCallback onExtraHeart;
  final VoidCallback onQuit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.favorite_rounded, color: AppColors.danger, size: 34),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l.gameOutOfHearts,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: 'DMSans',
              fontVariations: const [FontVariation('wght', 700)],
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.gameArrowsCleared(cleared, total),
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onExtraHeart,
            icon: const Icon(Icons.favorite_rounded, size: 18),
            label: Text(l.gameExtraHeart),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onQuit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: BorderSide(color: AppColors.surfaceHigh),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(l.gameQuit),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: BorderSide(color: AppColors.surfaceHigh),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(l.gameRetry),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Asked before a board in progress is abandoned. Returns whether to leave.
Future<bool> confirmLeave(BuildContext context) {
  final l = AppLocalizations.of(context);
  return _confirm(
    context,
    title: l.gameLeaveTitle,
    body: l.gameLeaveBody,
    action: l.gameLeave,
    actionColor: AppColors.danger,
  );
}

/// Asked before a board in progress starts over.
Future<bool> confirmRestart(BuildContext context) {
  final l = AppLocalizations.of(context);
  return _confirm(
    context,
    title: l.gameRestartTitle,
    body: l.gameRestartBody,
    action: l.gameRestart,
    actionColor: AppColors.accent,
  );
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Color actionColor,
}) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'DMSans',
          fontVariations: const [FontVariation('wght', 700)],
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      content: Text(body, style: TextStyle(color: AppColors.muted)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            l.gameKeepPlaying,
            style: TextStyle(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action, style: TextStyle(color: actionColor)),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Out of hints: watch an ad for one, or buy a pack. Returns whether a hint
/// was earned right here — a purchase lands later, through the store, and
/// the player taps Hint again once it has.
Future<bool> refillHints(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final pack = IapService.instance.product(AppConfig.iapHints15);
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.lightbulb_rounded,
              color: AppColors.accentSoft,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              l.hintOutTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DMSans',
                fontVariations: const [FontVariation('wght', 700)],
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.hintOutBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, 'ad'),
              icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
              label: Text(l.hintOutWatch),
            ),
            if (pack != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, 'buy'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  side: BorderSide(color: AppColors.surfaceHigh),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(l.hintOutBuy(15, pack.price)),
              ),
            ],
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l.hintOutLater,
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return false;

  if (choice == 'buy') {
    await IapService.instance.buy(AppConfig.iapHints15);
    return false;
  }
  if (choice != 'ad') return false;

  final earned = await AdsService.instance.showRewardedForHint();
  if (!earned && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l.shopAdNotReady)));
  }
  return earned;
}

/// The top of a board: buttons either side of the level and its hearts.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.lives,
    required this.left,
    required this.right,
  });

  final String title;
  final String subtitle;
  final int lives;

  /// Up to two buttons.
  final List<Widget> left;
  final Widget right;

  /// Room for two buttons. Both sides take the same, so the title column
  /// centres on the screen and not between them.
  static const double _sideCluster = 48 * 2 + 10;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, topBarGap, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _sideCluster,
            child: Row(
              children: [
                for (final (i, button) in left.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  button,
                ],
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Difficulty words vary in width and the bold face is wide —
                // scale down instead of wrapping.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontVariations: const [FontVariation('wght', 700)],
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // Two points wider than the gap on a 320pt screen.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: HeartsRow(lives: lives),
                ),
              ],
            ),
          ),
          SizedBox(
            width: _sideCluster,
            child: Align(alignment: Alignment.centerRight, child: right),
          ),
        ],
      ),
    );
  }
}

/// The bar under the header, with the count beside it.
class BoardProgress extends StatelessWidget {
  const BoardProgress({super.key, required this.cleared, required this.total});

  final int cleared;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: BoardProgressBar(value: total == 0 ? 1 : cleared / total),
          ),
          const SizedBox(width: 12),
          Text(
            '$cleared/$total',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// The hint button, with a badge for how many hints are ready to use — or a
/// small play mark when the next one comes from an ad.
class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.ready,
    required this.tooltip,
    required this.onTap,
  });

  final int ready;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleIconButton(
          icon: Icons.lightbulb_outline_rounded,
          accent: true,
          tooltip: tooltip,
          onTap: onTap,
        ),
        Positioned(
          top: -4,
          right: -4,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              // A count may need room; the play mark sits in a round badge.
              padding: EdgeInsets.symmetric(horizontal: ready > 0 ? 5 : 0),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.bgBottom, width: 1.5),
              ),
              alignment: Alignment.center,
              child: ready > 0
                  ? Text(
                      ready > 99 ? '99+' : '$ready',
                      style: TextStyle(
                        color: AppColors.bgBottom,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    )
                  : Icon(
                      Icons.play_arrow_rounded,
                      size: 13,
                      color: AppColors.bgBottom,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Three hearts, the lost ones hollow.
class HeartsRow extends StatelessWidget {
  const HeartsRow({super.key, required this.lives});

  final int lives;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(PlaySession.maxLives, (i) {
        final alive = i < lives;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: AnimatedScale(
            scale: alive ? 1 : 0.82,
            duration: const Duration(milliseconds: 220),
            child: Icon(
              alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 20,
              color: alive
                  ? AppColors.danger
                  : AppColors.muted.withOpacity(0.45),
            ),
          ),
        );
      }),
    );
  }
}

/// How much of the board is cleared.
class BoardProgressBar extends StatelessWidget {
  const BoardProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final filled = value > 0.001;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 5,
        color: AppColors.surfaceHigh.withOpacity(0.5),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeOutCubic,
            widthFactor: value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    AppColors.arrowLine.withOpacity(0.75),
                    AppColors.arrowLine,
                  ],
                ),
                boxShadow: filled
                    ? [
                        BoxShadow(
                          color: AppColors.arrowLine.withOpacity(0.35),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
