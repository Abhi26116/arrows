import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../data/progress_store.dart';
import 'analytics_service.dart';

/// Hands a result to the phone's own share sheet, with a link for whoever
/// receives it. Nothing leaves the app until the player picks where it goes.
class ShareService {
  ShareService._();

  /// One address for everyone: it sends each phone on to its own store.
  static const link = 'https://arrows-game-app.netlify.app/';

  static String dailyText(
    AppLocalizations l, {
    required String date,
    required int stars,
    required int streak,
  }) =>
      l.shareDaily(
        DateFormat.MMMd(l.localeName).format(DateTime.parse(date)),
        '⭐' * stars,
        l.dailyStreakDays(streak),
        link,
      );

  static Future<void> daily(
    BuildContext context, {
    required String date,
    required int stars,
  }) async {
    final l = AppLocalizations.of(context);
    // An iPad hangs the sheet on something and refuses to open it without.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    Analytics.instance.track('share', {'what': 'daily'});
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: dailyText(
            l,
            date: date,
            stars: stars,
            streak: AppStore.instance.dailyStreak,
          ),
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('Share failed: $e');
    }
  }
}
