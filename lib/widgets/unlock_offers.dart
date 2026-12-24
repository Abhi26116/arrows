import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../config/app_config.dart';
import '../data/progress_store.dart';
import '../logic/rewards.dart';
import '../services/iap_service.dart';
import '../theme/app_theme.dart';
import 'coin.dart';

// How a locked theme or sound style is offered. Both have the same three ways
// in: coins for the ones with a price, and for the premium ones a day for an
// ad or the pack from the shop.

enum TrialChoice { ad, shop }

/// Offers a premium thing called [name]; [body] says what the ad gives.
/// Null if it was turned down.
Future<TrialChoice?> askForTrial(
  BuildContext context, {
  required String name,
  required String body,
}) {
  final l = AppLocalizations.of(context);
  final pack = IapService.instance.product(AppConfig.iapThemePack);
  return showModalBottomSheet<TrialChoice>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.themesTrialTitle(name),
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
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, TrialChoice.ad),
              icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
              label: Text(l.themesTrialWatch),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, TrialChoice.shop),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: BorderSide(color: AppColors.surfaceHigh),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                pack == null
                    ? l.themesUnlockInShop
                    : l.themesUnlockAll(pack.price),
                textAlign: TextAlign.center,
              ),
            ),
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
}

/// Asks whether to spend [price] coins on [name]. Without enough of them it
/// says how many are missing instead.
Future<bool> askForCoins(
  BuildContext context, {
  required String name,
  required int price,
}) async {
  final l = AppLocalizations.of(context);
  final missing = price - AppStore.instance.coins;
  if (missing > 0) {
    SoundService.instance.play(Sfx.blocked);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.coinsMissing(missing))));
    return false;
  }
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l.themesBuyTitle(name), style: boldText(20, AppColors.ink)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PrizeRow(Prize(coins: price), size: 26),
          const SizedBox(height: 10),
          Text(l.themesBuyBody, style: TextStyle(color: AppColors.muted)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.hintOutLater, style: TextStyle(color: AppColors.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.themesUnlock),
        ),
      ],
    ),
  );
  return yes ?? false;
}
