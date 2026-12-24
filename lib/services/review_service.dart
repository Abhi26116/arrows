import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import 'analytics_service.dart';

/// Asks for a store rating at a moment the player is likely to be pleased.
///
/// Ratings are what make a listing look alive in search results, so the app
/// asks early, straight through the store's own sheet, and a few times over
/// the life of an install rather than once:
///
/// * only after a win, never mid-board or after a loss
/// * the first time on a clean three-star win once the tutorial is behind
///   them, or on any win a little later
/// * again at [_laterMilestones], each at least [_gapDays] after the last
/// * and after those, every [_longGapDays] for whoever is still playing
///
/// Both stores ration the real sheet themselves — iOS shows it at most three
/// times a year and silently ignores the rest — so a request is never treated
/// as having been seen, and the app never puts its own dialog in front of it.
/// Both stores forbid that, and a pre-prompt only loses the people who would
/// have rated.
///
/// The sheet cannot hang on a button, because the store may decide to show
/// nothing. Settings has a row that opens the store page instead, which always
/// works: [openStore].
class ReviewService {
  ReviewService._();
  static final ReviewService instance = ReviewService._();

  static const _keyAskedAt = 'review_asked_at';
  static const _keyAskCount = 'review_ask_count';

  /// Cleared boards before a perfect win may trigger the first ask: the six
  /// tutorial boards plus one of the real ones.
  static const _firstAskPerfect = 7;

  /// Cleared boards after which any win may trigger the first ask.
  static const _firstAskAny = 10;

  /// Cleared-board counts for the second and third asks.
  static const _laterMilestones = [30, 80];

  /// Never two asks closer together than this.
  static const _gapDays = 21;

  /// The distance between asks after the last milestone, which comes to the
  /// three a year that iOS allows.
  static const _longGapDays = 122;

  /// Whether this win is a good moment to ask. Cheap enough to call on every
  /// win.
  Future<bool> shouldAsk({
    required int totalCleared,
    required int stars,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_keyAskCount) ?? 0;
    final late = count > _laterMilestones.length;

    final asked = prefs.getInt(_keyAskedAt);
    if (asked != null) {
      final since = DateTime.now().millisecondsSinceEpoch - asked;
      final gap = Duration(days: late ? _longGapDays : _gapDays);
      if (since < gap.inMilliseconds) return false;
    }
    if (late) return true;

    if (count == 0) {
      return totalCleared >= _firstAskAny ||
          (totalCleared >= _firstAskPerfect && stars >= 3);
    }
    return totalCleared >= _laterMilestones[count - 1];
  }

  /// Hands over to the store's own rating sheet.
  ///
  /// The store decides whether to show anything and never says what the
  /// player did, so this counts as an ask either way. Only a phone that could
  /// not have shown it, offline or without Play, gets asked again next time.
  Future<void> request() async {
    try {
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyAskedAt, DateTime.now().millisecondsSinceEpoch);
      await prefs.setInt(_keyAskCount, (prefs.getInt(_keyAskCount) ?? 0) + 1);
      await review.requestReview();
    } catch (e) {
      debugPrint('Review request failed: $e');
    }
  }

  /// Opens the store where a review is written: the form itself on iOS, the
  /// app's page on Android.
  Future<void> openStore() async {
    Analytics.instance.track('rate_open');
    try {
      await InAppReview.instance.openStoreListing(
        appStoreId: AppConfig.appStoreId,
      );
    } catch (e) {
      debugPrint('Opening the store failed: $e');
    }
  }
}
