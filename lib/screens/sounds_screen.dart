import 'dart:math' as math;

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../audio/sound_styles.dart';
import '../data/progress_store.dart';
import '../logic/rewards.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/arrow_glyph.dart';
import '../widgets/coin.dart';
import '../widgets/unlock_offers.dart';
import 'shop_screen.dart';

/// The instruments to play the game on. A tap on any of them lets it be heard,
/// also one that is still locked: that is what makes it worth unlocking.
class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  @override
  void dispose() {
    SoundService.instance.stopPreview();
    super.dispose();
  }

  Future<void> _openShop() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShopScreen()),
      );

  Future<void> _tap(SoundStyle style) async {
    SoundService.instance.hapticSelection();
    SoundService.instance.preview(style);
    if (SoundStyles.canUse(style)) return _use(style);
    return style.price > 0 ? _offerForCoins(style) : _offerTrial(style);
  }

  Future<void> _use(SoundStyle style) async {
    final store = AppStore.instance;
    if (SoundStyles.current.id != style.id) {
      Analytics.instance.track('sound_style', {'style': style.id});
    }
    await store.setSoundStyleId(style.id);
    // Nobody picks a sound to go on hearing nothing.
    if (!store.soundEnabled) await store.setSoundEnabled(true);
  }

  Future<void> _offerTrial(SoundStyle style) async {
    final l = AppLocalizations.of(context);
    final choice = await askForTrial(
      context,
      name: style.name,
      body: l.soundsTrialBody,
    );
    if (!mounted || choice == null) return;
    SoundService.instance.stopPreview();
    if (choice == TrialChoice.shop) return _openShop();

    final earned = await AdsService.instance.showRewardedForSoundTrial(
      style.id,
    );
    if (!mounted) return;
    if (!earned) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l.shopAdNotReady)));
      return;
    }
    Analytics.instance.track('sound_trial', {'style': style.id});
    await _use(style);
    if (mounted) SoundService.instance.preview(style);
  }

  Future<void> _offerForCoins(SoundStyle style) async {
    final yes = await askForCoins(
      context,
      name: style.name,
      price: style.price,
    );
    if (!yes || !await AppStore.instance.buySound(style.id, style.price)) {
      return;
    }
    Analytics.instance.track('coins_spent', {'on': 'sound_${style.id}'});
    await _use(style);
    if (!mounted) return;
    SoundService.instance.stopPreview();
    SoundService.instance.play(Sfx.win);
    SoundService.instance.hapticMedium();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) => _buildScreen(context),
      );

  Widget _buildScreen(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = AppStore.instance;
    final current = SoundStyles.current;
    return Scaffold(
      body: AtmosphereBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: l.settingsSounds,
                trailing: CoinPill(coins: store.coins),
              ),
              if (!store.themePackOwned)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        SoundService.instance.stopPreview();
                        SoundService.instance.play(Sfx.tap);
                        _openShop();
                      },
                      child: Text(l.themesUnlockInShop),
                    ),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: SoundStyles.all.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final style = SoundStyles.all[i];
                    return _StyleCard(
                      style,
                      selected: style.id == current.id,
                      onTap: () => _tap(style),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard(this.style, {required this.selected, required this.onTap});

  final SoundStyle style;
  final bool selected;
  final VoidCallback onTap;

  /// What there is to know about it: its price, or how it can be used.
  Widget _state(AppLocalizations l) {
    final store = AppStore.instance;
    final locked = !SoundStyles.canUse(style);
    if (locked && style.price > 0) {
      return PrizeRow(Prize(coins: style.price), size: 17);
    }
    final until = store.themePackOwned ? null : store.soundTrialUntil(style.id);
    final String text;
    if (locked) {
      text = l.themesLocked;
    } else if (style.premium && until != null) {
      final left = until.difference(DateTime.now()).inMinutes / 60;
      text = l.themesTrialLeft(left.ceil().clamp(1, 24));
    } else if (selected) {
      text = l.themesActive;
    } else {
      text = style.premium ? l.themesPremium : l.themesFree;
    }
    return Text(text, style: TextStyle(color: AppColors.muted, fontSize: 12.5));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = !SoundStyles.canUse(style);
    final tint = style.tint;
    return Semantics(
      button: true,
      selected: selected,
      hint: l.soundsListen(style.name),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                Color.lerp(AppColors.surface, tint, selected ? 0.30 : 0.16)!,
                Color.lerp(AppColors.surface, tint, 0.05)!,
              ],
            ),
            border: Border.all(
              color: selected ? tint : AppColors.surfaceHigh,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: tint.withValues(alpha: 0.18),
                    ),
                    child: ValueListenableBuilder<String?>(
                      valueListenable: SoundService.instance.previewing,
                      builder: (context, playing, _) => playing == style.id
                          ? _Bars(tint)
                          : _Picture(style),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(style.name, style: boldText(18, AppColors.ink)),
                        const SizedBox(height: 4),
                        _state(l),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    locked
                        ? Icons.lock_rounded
                        : selected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                    color: selected ? tint : AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The instrument, with a small mark that says a tap will play it.
class _Picture extends StatelessWidget {
  const _Picture(this.style);

  final SoundStyle style;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox.expand(),
          Icon(style.icon, color: style.tint, size: 28),
          Positioned(
            right: 3,
            bottom: 3,
            child: Icon(
              Icons.play_circle_fill_rounded,
              color: AppColors.ink,
              size: 17,
            ),
          ),
        ],
      );
}

/// Bars that dance while a style is being played.
class _Bars extends StatefulWidget {
  const _Bars(this.color);

  final Color color;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    calm ? _time.stop() : _time.repeat();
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
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 5,
                height: 17 +
                    11 *
                        math.sin(
                          2 * math.pi * (_time.value * (2 + i % 2) + i * 0.29),
                        ),
                margin: const EdgeInsets.symmetric(horizontal: 1.7),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      );
}
