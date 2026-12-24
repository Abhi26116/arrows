import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../config/app_config.dart';
import '../data/progress_store.dart';
import '../logic/rewards.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../services/iap_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Analytics.instance.track('shop_open');
    // Purchases land through the store stream, after buy() has returned.
    AppStore.instance.addListener(_onStoreChanged);
    // Prices may not have arrived yet if the shop opens soon after launch.
    if (IapService.instance.products.isEmpty) {
      IapService.instance.queryProducts().then((_) => _onStoreChanged());
    }
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _buy(String id) async {
    setState(() => _busy = true);
    SoundService.instance.play(Sfx.tap);
    final ok = await IapService.instance.buy(id);
    if (!ok && kDebugMode) {
      await IapService.instance.unlockForTesting(id);
      if (mounted) _say('Debug unlock applied (no store product found)');
    }
    if (mounted) setState(() => _busy = false);
  }

  /// Plays an ad through [show] and says how it went.
  Future<void> _watch(Future<bool> Function() show, String thanks) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final ok = await show();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) SoundService.instance.play(Sfx.star);
    _say(ok ? thanks : l.shopAdNotReady);
  }

  Future<void> _hintForCoins() async {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    if (await store.buyHintWithCoins()) {
      Analytics.instance.track('coins_spent', {'on': 'hint'});
      SoundService.instance.play(Sfx.hint);
      if (mounted) _say(l.shopHintAdded);
    } else if (mounted) {
      SoundService.instance.play(Sfx.blocked);
      _say(l.coinsMissing(Rewards.hintPrice - store.coins));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final ownsEverything = store.removeAdsOwned && store.themePackOwned;

    /// Something the store sells, with its price on the button.
    Widget product(
      String id, {
      required IconData icon,
      required Color tint,
      required String title,
      required String body,
      String? badge,
      bool owned = false,
    }) =>
        _ShopCard(
          icon: Icon(icon, color: tint, size: 30),
          tint: tint,
          title: title,
          body: body,
          badge: badge,
          button: owned
              ? Text(l.shopOwned)
              : Text(IapService.instance.product(id)?.price ?? l.shopBuy),
          onTap: owned || _busy ? null : () => _buy(id),
        );

    const gap = SizedBox(height: 12);
    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: l.shopTitle,
                trailing: CoinPill(coins: store.coins),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  children: [
                    if (!ownsEverything) ...[
                      product(
                        AppConfig.iapBundle,
                        icon: Icons.auto_awesome_rounded,
                        tint: Gold.main,
                        title: l.shopBundle,
                        body: l.shopBundleBody(
                          AppConfig.hintsPerProduct[AppConfig.iapBundle]!,
                        ),
                        badge: l.shopBestValue,
                      ),
                      gap,
                    ],
                    product(
                      AppConfig.iapRemoveAds,
                      icon: Icons.block_rounded,
                      tint: AppColors.danger,
                      title: l.shopRemoveAds,
                      body: l.shopRemoveAdsBody(
                        AppConfig.hintsPerProduct[AppConfig.iapRemoveAds]!,
                      ),
                      owned: store.removeAdsOwned,
                    ),
                    gap,
                    product(
                      AppConfig.iapThemePack,
                      icon: Icons.palette_rounded,
                      tint: AppColors.arrowLine,
                      title: l.shopThemePack,
                      body: l.shopThemePackBody,
                      owned: store.themePackOwned,
                    ),
                    _Heading(l.shopCoinsHeader(store.coins)),
                    _ShopCard(
                      icon: const CoinIcon(size: 32),
                      tint: Gold.main,
                      title: l.shopFreeCoins,
                      body: store.adCoinsLeft == 0
                          ? l.shopFreeCoinsNone
                          : l.shopFreeCoinsBody(
                              Rewards.adCoins,
                              store.adCoinsLeft,
                            ),
                      button: _WatchLabel(l.shopWatch),
                      onTap: _busy || store.adCoinsLeft == 0
                          ? null
                          : () => _watch(
                                AdsService.instance.showRewardedForCoins,
                                '+${l.coinsCount(Rewards.adCoins)}',
                              ),
                    ),
                    gap,
                    _ShopCard(
                      icon: const Icon(
                        Icons.lightbulb_rounded,
                        color: Gold.main,
                        size: 30,
                      ),
                      tint: Gold.main,
                      title: l.shopHintForCoins,
                      body: l.shopHintForCoinsBody,
                      button: const PrizeRow(
                        Prize(coins: Rewards.hintPrice),
                        size: 18,
                        color: Colors.white,
                      ),
                      onTap: _busy ? null : _hintForCoins,
                    ),
                    _Heading(l.shopHintsHeader(store.bonusHints)),
                    product(
                      AppConfig.iapHints15,
                      icon: Icons.lightbulb_outline_rounded,
                      tint: AppColors.accentSoft,
                      title: l.shopHintPack(15),
                      body: l.shopHintPackBody,
                    ),
                    gap,
                    product(
                      AppConfig.iapHints60,
                      icon: Icons.tips_and_updates_rounded,
                      tint: AppColors.accentSoft,
                      title: l.shopHintPack(60),
                      body: l.shopHintPackBody,
                      badge: l.shopBestValue,
                    ),
                    gap,
                    _ShopCard(
                      icon: Icon(
                        Icons.smart_display_rounded,
                        color: AppColors.accentSoft,
                        size: 30,
                      ),
                      tint: AppColors.accentSoft,
                      title: l.shopBonusHint,
                      body: l.shopBonusHintWatch(store.bonusHints),
                      button: _WatchLabel(l.shopWatch),
                      onTap: _busy
                          ? null
                          : () => _watch(
                                () => AdsService.instance
                                    .showRewardedForHint(placement: 'shop_hint'),
                                l.shopHintAdded,
                              ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              await IapService.instance.restore();
                              if (mounted) setState(() => _busy = false);
                            },
                      child: Text(l.shopRestore),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.shopRestoreNote,
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    if (kDebugMode && !AppConfig.screenshotMode) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Debug: products ${IapService.productIds.join(', ')} '
                        'must exist in Play Console / App Store Connect.',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
              const AdBannerSlot(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(text, style: boldText(15, AppColors.muted, spacing: 0.5)),
      );
}

class _WatchLabel extends StatelessWidget {
  const _WatchLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_arrow_rounded, size: 19),
          const SizedBox(width: 3),
          Text(text),
        ],
      );
}

/// One thing to get: a picture, what it is, and a button that says what it
/// takes.
class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.icon,
    required this.tint,
    required this.title,
    required this.body,
    required this.button,
    required this.onTap,
    this.badge,
  });

  final Widget icon;
  final Color tint;
  final String title;
  final String body;
  final Widget button;
  final VoidCallback? onTap;

  /// A short tag over the title, such as "Best value"; it also lights the card.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    // On the narrowest phones the words need the room more than the picture.
    final narrow = MediaQuery.sizeOf(context).width < 350;
    return GlowCard(
      tint: tint,
      strength: badge == null ? 0.4 : 0.9,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: narrow ? 40 : 52,
            height: narrow ? 40 : 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: tint.withValues(alpha: 0.16),
            ),
            child: icon,
          ),
          SizedBox(width: narrow ? 10 : 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null) ...[
                  Text(
                    badge.toUpperCase(),
                    style: boldText(10, tint, spacing: 1),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(title, style: boldText(16.5, AppColors.ink)),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: narrow ? 8 : 12),
          SizedBox(
            width: narrow ? 80 : 92,
            height: 44,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: boldText(15, Colors.white),
              ),
              child: FittedBox(fit: BoxFit.scaleDown, child: button),
            ),
          ),
        ],
      ),
    );
  }
}
