import 'dart:async';

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../config/app_config.dart';
import '../data/progress_store.dart';
import '../logic/rewards.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../services/iap_service.dart';
import '../services/reminder_service.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import 'celebration.dart';
import 'coin.dart';
import 'game_chrome.dart';

// Everything the game hands out or offers between boards. Each offer can be
// turned down with one tap, and says what it costs before it is taken.

List<Color> get _confetti => [
      Gold.main,
      Gold.light,
      AppColors.accent,
      AppColors.arrowLine,
      AppColors.success,
    ];

/// A button that plays an ad. It is only there while an ad is ready to play.
///
/// An ad can arrive while the player is already reaching for the button next to
/// this one, which then moves. For a moment after it turns up like that it does
/// nothing, so that nobody starts an ad by accident.
class AdButton extends StatefulWidget {
  const AdButton({super.key, required this.label, required this.onTap});

  final Widget label;
  final VoidCallback? onTap;

  @override
  State<AdButton> createState() => _AdButtonState();
}

class _AdButtonState extends State<AdButton> {
  static const _settle = Duration(milliseconds: 700);

  final _available = AdsService.instance.rewardedAvailable;
  late bool _ready = _available.value;
  bool _live = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _available.addListener(_onChange);
  }

  void _onChange() {
    _timer?.cancel();
    setState(() {
      _ready = _available.value;
      _live = false;
    });
    if (_ready) {
      _timer = Timer(_settle, () => setState(() => _live = true));
    }
  }

  @override
  void dispose() {
    _available.removeListener(_onChange);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Shine(
        radius: 16,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _live ? widget.onTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Gold.main,
              foregroundColor: Gold.ink,
              disabledForegroundColor: Gold.ink.withValues(alpha: 0.6),
              disabledBackgroundColor: Gold.main.withValues(alpha: 0.4),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.smart_display_rounded, size: 21),
                  const SizedBox(width: 8),
                  widget.label,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ButtonStyle quietButton() => OutlinedButton.styleFrom(
      foregroundColor: AppColors.ink,
      side: BorderSide(color: AppColors.ink.withValues(alpha: 0.22)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

// —— Daily gift ——

/// The seven gifts in a row, with today's to open.
Future<void> showGift(BuildContext context) async {
  final opened = ValueNotifier(false);
  await showGamePanel(
    context,
    _GiftPanel(opened: opened),
    dismissible: true,
    behind: ValueListenableBuilder<bool>(
      valueListenable: opened,
      builder: (context, open, _) =>
          open ? Confetti(colors: _confetti) : const SizedBox.shrink(),
    ),
  );
  final claimed = opened.value;
  opened.dispose();
  // On the second day it is clear that this player comes back.
  if (claimed && AppStore.instance.giftIndex >= 2 && context.mounted) {
    await offerReminder(context);
  }
}

class _GiftPanel extends StatefulWidget {
  const _GiftPanel({required this.opened});

  final ValueNotifier<bool> opened;

  @override
  State<_GiftPanel> createState() => _GiftPanelState();
}

class _GiftPanelState extends State<_GiftPanel> {
  bool _busy = false;
  Prize _got = const Prize();

  Future<void> _open({required bool twice}) async {
    setState(() => _busy = true);
    var times = 1;
    if (twice) {
      if (await AdsService.instance.showRewardedForGift()) times = 2;
      if (!mounted) return;
      if (times == 1) {
        // Closed early or never started: the plain gift is still theirs.
        setState(() => _busy = false);
        return;
      }
    }
    final prize = await AppStore.instance.claimGift(times: times);
    Analytics.instance.track('gift', {
      'day': (AppStore.instance.giftIndex + 6) % 7 + 1,
      'doubled': times == 2 ? 'yes' : 'no',
    });
    unawaited(ReminderService.instance.plan());
    SoundService.instance.play(Sfx.star);
    SoundService.instance.hapticMedium();
    if (!mounted) return;
    widget.opened.value = true;
    setState(() {
      _busy = false;
      _got = prize;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final ready = store.giftReady;
    // Once opened, the count has already moved on to tomorrow's.
    final today = ready ? store.giftIndex : (store.giftIndex + 6) % 7;
    Widget tile(int i, {int flex = 1}) => Expanded(
          flex: flex,
          child: _GiftTile(
            day: i + 1,
            prize: Rewards.gifts[i],
            opened: i < today || (i == today && !ready),
            isToday: i == today,
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.giftTitle, style: boldText(24, AppColors.ink)),
        const SizedBox(height: 6),
        Text(
          l.giftBody,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, height: 1.35, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              tile(i),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            tile(4),
            const SizedBox(width: 8),
            tile(5),
            const SizedBox(width: 8),
            tile(6, flex: 2),
          ],
        ),
        const SizedBox(height: 18),
        if (ready) ...[
          AdButton(
            label: Text(l.giftDouble),
            onTap: _busy ? null : () => _open(twice: true),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : () => _open(twice: false),
              child: Text(l.collect),
            ),
          ),
        ] else ...[
          if (!_got.isEmpty) ...[
            PrizeRow(_got, size: 30),
            const SizedBox(height: 14),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.gameDone),
            ),
          ),
        ],
      ],
    );
  }
}

class _GiftTile extends StatelessWidget {
  const _GiftTile({
    required this.day,
    required this.prize,
    required this.opened,
    required this.isToday,
  });

  final int day;
  final Prize prize;
  final bool opened;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Container(
        height: 78,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isToday
              ? Gold.main.withValues(alpha: 0.18)
              : AppColors.surfaceHigh.withValues(alpha: opened ? 0.35 : 0.7),
          border: Border.all(
            color: isToday ? Gold.main : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppLocalizations.of(context).giftDay(day),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isToday ? Gold.light : AppColors.muted,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: opened
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: isToday ? Gold.main : AppColors.success,
                        size: 24,
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: PrizeRow(prize, size: 19, color: AppColors.ink),
                      ),
              ),
            ),
          ],
        ),
      );
}

// —— Chests and bonuses ——

/// Something won: what it is, over a shower of confetti.
Future<void> showPrize(BuildContext context, String title, Prize prize) async {
  if (prize.isEmpty) return;
  final l = AppLocalizations.of(context);
  SoundService.instance.play(Sfx.win);
  SoundService.instance.hapticMedium();
  await showGamePanel(
    context,
    Builder(
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.redeem_rounded, size: 56, color: Gold.main),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: boldText(22, AppColors.ink),
          ),
          const SizedBox(height: 16),
          PrizeRow(prize, size: 34),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.collect),
            ),
          ),
        ],
      ),
    ),
    dismissible: true,
    behind: Confetti(colors: _confetti),
  );
}

// —— Sheets ——

/// A question from the bottom of the screen: a picture, a title, a line of
/// text, the ways to say yes, and always a way to say no.
Future<T?> _ask<T>(
  BuildContext context, {
  required IconData icon,
  required Color tint,
  required String title,
  required String body,
  required List<Widget> Function(BuildContext context) choices,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tint.withValues(alpha: 0.16),
                  ),
                  child: Icon(icon, color: tint, size: 34),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: boldText(20, AppColors.ink),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 18),
              ...choices(context),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLocalizations.of(context).hintOutLater,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

const flame = Color(0xFFFF8A3D);

/// A streak that broke yesterday: an ad or coins put it back together.
Future<void> offerSaveStreak(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final store = AppStore.instance;
  final lost = store.lostStreak;
  if (lost == 0) return;
  final choice = await _ask<String>(
    context,
    icon: Icons.local_fire_department_rounded,
    tint: flame,
    title: l.streakSaveTitle(lost),
    body: l.streakSaveBody,
    choices: (context) => [
      AdButton(
        label: Text(l.themesTrialWatch),
        onTap: () => Navigator.pop(context, 'ad'),
      ),
      OutlinedButton(
        onPressed: store.coins >= Rewards.streakPrice
            ? () => Navigator.pop(context, 'coins')
            : null,
        style: quietButton(),
        child: PrizeRow(
          const Prize(coins: Rewards.streakPrice),
          size: 20,
          color: store.coins >= Rewards.streakPrice
              ? AppColors.ink
              : AppColors.muted,
        ),
      ),
    ],
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'ad') {
    if (!await AdsService.instance.showRewardedForStreak()) {
      if (context.mounted) _say(context, l.shopAdNotReady);
      return;
    }
  } else {
    if (!await store.spendCoins(Rewards.streakPrice)) return;
    await store.saveStreak();
  }
  Analytics.instance.track('streak_saved', {'by': choice, 'days': lost});
  SoundService.instance.play(Sfx.star);
  SoundService.instance.hapticMedium();
  unawaited(ReminderService.instance.plan());
}

/// Asks once, and never again, whether to send a daily reminder. The phone's
/// own question only follows for those who said yes here.
Future<void> offerReminder(BuildContext context) async {
  final store = AppStore.instance;
  if (store.reminderAsked) return;
  final l = AppLocalizations.of(context);
  final yes = await _ask<bool>(
    context,
    icon: Icons.notifications_active_rounded,
    tint: AppColors.accentSoft,
    title: l.reminderAskTitle,
    body: l.reminderAskBody(reminderTime(context)),
    choices: (context) => [
      ElevatedButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(l.reminderAskYes),
      ),
      const SizedBox(height: 4),
    ],
  );
  if (yes == true) {
    await ReminderService.instance.turnOn();
  } else {
    await store.setReminderAsked();
  }
}

/// When the reminder goes off, the way the phone writes times.
String reminderTime(BuildContext context) {
  final at = AppStore.instance.reminderMinutes;
  return TimeOfDay(hour: at ~/ 60, minute: at % 60).format(context);
}

/// After every few interstitials, a way to be rid of them. Quiet for days in
/// between, and only when the store has told us the price.
Future<void> maybeOfferRemoveAds(BuildContext context) async {
  final store = AppStore.instance;
  final product = IapService.instance.product(AppConfig.iapRemoveAds);
  if (product == null || !store.adsEnabled) return;
  if (store.interstitialsSeen < 4) return;
  final last = store.removeAdsOfferedAt;
  if (last != null && DateTime.now().difference(last).inDays < 4) return;
  await store.setRemoveAdsOffered();
  if (!context.mounted) return;
  final l = AppLocalizations.of(context);
  Analytics.instance.track('offer', {'product': AppConfig.iapRemoveAds});
  final yes = await _ask<bool>(
    context,
    icon: Icons.block_rounded,
    tint: AppColors.accentSoft,
    title: l.offerTitle,
    body: l.shopRemoveAdsBody(
      AppConfig.hintsPerProduct[AppConfig.iapRemoveAds]!,
    ),
    choices: (context) => [
      ElevatedButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(l.offerBuy(product.price)),
      ),
      const SizedBox(height: 4),
    ],
  );
  if (yes == true) await IapService.instance.buy(AppConfig.iapRemoveAds);
}

// —— After a win ——

/// Whether this win is the moment to ask for a rating. If it is, the store's
/// own sheet comes up over the win panel, while the player is looking at their
/// stars, and not after they have moved on.
Future<bool> maybeAskForRating({required int stars}) async {
  final ask = await ReviewService.instance.shouldAsk(
    totalCleared: AppStore.instance.clearedAnywhere,
    stars: stars,
  );
  if (ask) {
    Analytics.instance.track('review_asked');
    Future.delayed(
      const Duration(milliseconds: 1600),
      ReviewService.instance.request,
    );
  }
  return ask;
}

/// What may follow once a win panel is closed: an ad, or one question. Never
/// both a rating and an ad for the same win.
///
/// Takes the [navigator] and not a context, because by now the board that was
/// won has usually been replaced by the next one.
Future<void> afterWin(
  NavigatorState navigator, {
  required bool askedForRating,
  bool daily = false,
}) async {
  final shown = await AdsService.instance.maybeShowInterstitialAfterWin(
    skip: askedForRating,
  );
  if (!navigator.mounted) return;
  if (shown) {
    await maybeOfferRemoveAds(navigator.context);
  } else if (daily && !askedForRating) {
    await offerReminder(navigator.context);
  }
}

/// The coins a win paid, and an ad that multiplies them.
class WinCoins extends StatefulWidget {
  const WinCoins({super.key, required this.coins});

  final int coins;

  @override
  State<WinCoins> createState() => _WinCoinsState();
}

class _WinCoinsState extends State<WinCoins> {
  late int _shown = widget.coins;
  int _from = 0;
  bool _done = false, _busy = false;

  Future<void> _more() async {
    setState(() => _busy = true);
    final earned = await AdsService.instance.showRewardedForWin(widget.coins);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!earned) return;
      _done = true;
      _from = widget.coins;
      _shown = widget.coins * Rewards.winMultiplier;
    });
    if (earned) {
      SoundService.instance.play(Sfx.star);
      SoundService.instance.hapticMedium();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.coins == 0) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 14),
        Semantics(
          label: AppLocalizations.of(context).coinsCount(_shown),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CoinIcon(size: 28),
              const SizedBox(width: 8),
              Text('+', style: boldText(24, Gold.light)),
              RollingNumber(_shown, from: _from, style: boldText(24, Gold.light)),
            ],
          ),
        ),
        if (!_done) ...[
          const SizedBox(height: 14),
          AdButton(
            label: Row(
              children: [
                const Text('×${Rewards.winMultiplier}'),
                const SizedBox(width: 8),
                const CoinIcon(size: 20),
                const SizedBox(width: 5),
                Text('${widget.coins * Rewards.winMultiplier}'),
              ],
            ),
            onTap: _busy ? null : _more,
          ),
        ],
      ],
    );
  }
}
