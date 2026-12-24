import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';
import '../data/progress_store.dart';
import '../logic/rewards.dart';
import 'analytics_service.dart';
import 'consent_service.dart';

class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  bool _ready = false;
  Completer<void>? _initialised;
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  late final _Stock _rewardedStock = _Stock(loadRewarded);
  late final _Stock _interstitialStock = _Stock(loadInterstitial);

  /// Whether a rewarded ad can be shown straight away. Buttons that offer one
  /// listen to this: an ad often arrives a moment after the screen does.
  ValueListenable<bool> get rewardedAvailable => _rewardedAvailable;
  final ValueNotifier<bool> _rewardedAvailable = ValueNotifier(false);

  /// Boards a player clears, in either mode, before the first interstitial: as
  /// many as the six tutorial boards and two real ones. A first session is for
  /// learning the game.
  static const minClearedForInterstitials = 8;

  /// Wins between interstitials.
  static const winsPerInterstitial = 2;

  /// Never two interstitials closer than this, and none in the first minute
  /// after launch.
  static const interstitialGap = Duration(seconds: 60);

  DateTime _lastInterstitial = DateTime.now();

  /// Whether the SDK finished starting up (successfully or not).
  bool get isReady => _ready;

  Future<void>? _startup;

  /// The one way in. Runs the consent flow and then starts the SDK, once,
  /// however many callers ask.
  ///
  /// The splash calls this as it ends, and so does every banner slot: the SDK
  /// starts after consent, so a screen can easily be built before it is up, and
  /// a banner created too early silently never appears. Assigning the future
  /// before the first await keeps concurrent callers on the same run, so ads
  /// can never start ahead of consent.
  Future<void> ensureInitialized() => _startup ??= _bootstrap();

  Future<void> _bootstrap() async {
    await ConsentService.instance.gather();
    await init();
  }

  Future<void> init() async {
    final pending = _initialised;
    if (pending != null) return pending.future;
    final completer = _initialised = Completer<void>();
    try {
      await MobileAds.instance.initialize();
      if (AppConfig.testDeviceIds.isNotEmpty) {
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(testDeviceIds: AppConfig.testDeviceIds),
        );
      }
      _ready = true;
      loadRewarded();
      if (AppStore.instance.adsEnabled) loadInterstitial();
    } catch (e) {
      debugPrint('Ads init failed: $e');
      _ready = false;
    }
    completer.complete();
  }

  /// Live units only for builds that explicitly opted in; never in debug.
  static bool get _live => AppConfig.useLiveAds && !kDebugMode;

  String get _bannerId => Platform.isIOS
      ? (_live ? AppConfig.iosBannerAdUnitId : AdTestIds.iosBanner)
      : (_live ? AppConfig.androidBannerAdUnitId : AdTestIds.androidBanner);

  String get _rewardedId => Platform.isIOS
      ? (_live ? AppConfig.iosRewardedAdUnitId : AdTestIds.iosRewarded)
      : (_live ? AppConfig.androidRewardedAdUnitId : AdTestIds.androidRewarded);

  String get _interstitialId => Platform.isIOS
      ? (_live ? AppConfig.iosInterstitialAdUnitId : AdTestIds.iosInterstitial)
      : (_live
          ? AppConfig.androidInterstitialAdUnitId
          : AdTestIds.androidInterstitial);

  /// The anchored adaptive size for a slot [width] points wide, or the
  /// classic 320x50 if the SDK cannot work one out. Adaptive banners fill the
  /// width and earn more than the fixed size.
  Future<AdSize> bannerSize(double width) async {
    try {
      final adaptive =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
        width.truncate(),
      );
      if (adaptive != null) return adaptive;
    } catch (e) {
      debugPrint('Adaptive banner size failed: $e');
    }
    return AdSize.banner;
  }

  BannerAd? createBanner({
    required AdSize size,
    required void Function(BannerAd) onLoaded,
  }) {
    if (!_ready || !AppStore.instance.adsEnabled) return null;
    final ad = BannerAd(
      size: size,
      adUnitId: _bannerId,
      listener: BannerAdListener(
        onAdLoaded: (ad) => onLoaded(ad as BannerAd),
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed: $error');
          ad.dispose();
        },
      ),
      request: const AdRequest(),
    );
    ad.load();
    return ad;
  }

  void loadRewarded() {
    if (!_ready || !_rewardedStock.begin()) return;
    _rewarded?.dispose();
    _setRewarded(null);
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedStock.arrived();
          _setRewarded(ad);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed: $error');
          _rewardedStock.failed();
        },
      ),
    );
  }

  void _setRewarded(RewardedAd? ad) {
    _rewarded = ad;
    _rewardedAvailable.value = ad != null;
  }

  void loadInterstitial() {
    if (!_ready || !AppStore.instance.adsEnabled) return;
    if (!_interstitialStock.begin()) return;
    _interstitial?.dispose();
    _interstitial = null;
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialStock.arrived();
          // Remove Ads may have been bought while this was on its way.
          if (AppStore.instance.adsEnabled) {
            _interstitial = ad;
          } else {
            ad.dispose();
          }
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed: $error');
          _interstitialStock.failed();
        },
      ),
    );
  }

  /// Fetches whatever is missing or has gone stale. Called when the player
  /// comes back to the app: retries stop after a while, and an ad loaded before
  /// lunch no longer counts in the evening.
  void refresh() {
    if (!_ready) return;
    if (_rewarded == null || _rewardedStock.stale) loadRewarded();
    if (_interstitial == null || _interstitialStock.stale) loadInterstitial();
  }

  Future<bool> showRewardedForHint({String placement = 'hint'}) =>
      _showRewarded(
        placement,
        onReward: () => AppStore.instance.addBonusHints(1),
      );

  /// Extra heart after running out of lives — same rewarded unit, no payload.
  Future<bool> showRewardedForExtraLife() => _showRewarded('extra_life');

  /// More coins for a win that has just paid [coins]: the ad adds the rest, up
  /// to [Rewards.winMultiplier] times as much.
  Future<bool> showRewardedForWin(int coins) => _showRewarded(
        'win_coins',
        onReward: () =>
            AppStore.instance.addCoins(coins * (Rewards.winMultiplier - 1)),
      );

  /// Coins from the shop, a few times a day.
  Future<bool> showRewardedForCoins() => _showRewarded(
        'shop_coins',
        onReward: AppStore.instance.grantAdCoins,
      );

  /// Today's gift twice over. The caller hands it out.
  Future<bool> showRewardedForGift() => _showRewarded('gift');

  /// Puts a streak back together that ended yesterday.
  Future<bool> showRewardedForStreak() => _showRewarded(
        'streak',
        onReward: AppStore.instance.saveStreak,
      );

  /// A day with one premium theme.
  Future<bool> showRewardedForThemeTrial(String themeId) => _showRewarded(
        'theme_trial',
        onReward: () => AppStore.instance
            .startThemeTrial(themeId, const Duration(hours: 24)),
      );

  /// A day with one premium sound style.
  Future<bool> showRewardedForSoundTrial(String styleId) => _showRewarded(
        'sound_trial',
        onReward: () => AppStore.instance
            .startSoundTrial(styleId, const Duration(hours: 24)),
      );

  Future<bool> _showRewarded(
    String placement, {
    Future<void> Function()? onReward,
  }) async {
    // The SDK starts after consent, so a tap can arrive before it is up.
    await ensureInitialized();
    if (_rewardedStock.stale) loadRewarded();
    final ad = _rewarded;
    if (ad == null) {
      loadRewarded();
      Analytics.instance.track('rewarded_unavailable', {'placement': placement});
      return false;
    }
    // Hand the ad over now: show() returns long before the ad closes, and a
    // second caller must not be able to show this same one.
    _setRewarded(null);

    // show() completes once the ad has been *presented*, not once the viewer
    // is done with it, and the reward arrives later still. Returning at that
    // point reported failure for every ad anyone ever watched. Wait for the
    // ad to close instead.
    final closed = Completer<bool>();
    var earned = false;
    void finish() {
      if (!closed.isCompleted) closed.complete(earned);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadRewarded();
        finish();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded failed to show: $error');
        ad.dispose();
        loadRewarded();
        finish();
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) async {
        earned = true;
        await onReward?.call();
      },
    );

    // If the SDK never reports the ad closing, honour whatever was earned
    // rather than leaving the caller waiting on a future that never lands.
    final result = await closed.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () => earned,
    );
    Analytics.instance.track('rewarded', {
      'placement': placement,
      'earned': result ? 'yes' : 'no',
    });
    // Someone who has just sat through an ad by choice is not shown another
    // one straight after.
    _lastInterstitial = DateTime.now();
    return result;
  }

  /// Called after every win. Shows an interstitial once the player is past
  /// the tutorial, every [winsPerInterstitial] wins, never within
  /// [interstitialGap] of the last one — and never when [skip] is set, which
  /// the win screen does when it has just asked for a rating. Returns whether
  /// one was shown.
  Future<bool> maybeShowInterstitialAfterWin({bool skip = false}) async {
    if (!AppStore.instance.adsEnabled) return false;
    await AppStore.instance.bumpWinForAds();
    if (skip) return false;
    if (AppStore.instance.clearedAnywhere < minClearedForInterstitials) {
      return false;
    }
    if (AppStore.instance.winsSinceInterstitial < winsPerInterstitial) {
      return false;
    }
    if (DateTime.now().difference(_lastInterstitial) < interstitialGap) {
      return false;
    }
    if (_interstitialStock.stale) loadInterstitial();
    final ad = _interstitial;
    if (ad == null) {
      loadInterstitial();
      return false;
    }
    _interstitial = null;

    // Same as the rewarded ad: show() returns as soon as the ad is on screen.
    // Returning there let the win panel and the next screen run underneath it.
    final closed = Completer<bool>();
    void finish({required bool shown}) {
      if (!closed.isCompleted) closed.complete(shown);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadInterstitial();
        finish(shown: true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial failed to show: $error');
        ad.dispose();
        loadInterstitial();
        finish(shown: false);
      },
    );

    await ad.show();
    final shown = await closed.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () => true,
    );
    // Only spend the counter on an ad the player actually saw, so a failed
    // show does not cost them a whole cycle of quiet.
    if (shown) {
      _lastInterstitial = DateTime.now();
      await AppStore.instance.resetWinsSinceInterstitial();
      await AppStore.instance.countInterstitial();
      Analytics.instance.track('interstitial');
    }
    return shown;
  }

  /// Drops the preloaded interstitial once ads are removed. Rewarded ads stay:
  /// they are the player's choice.
  void dropInterstitial() {
    _interstitial?.dispose();
    _interstitial = null;
  }

  void dispose() {
    _rewarded?.dispose();
    _interstitial?.dispose();
  }
}

/// Keeps one kind of ad in stock: when to ask for the next one, and when the
/// one on the shelf is too old to use.
class _Stock {
  _Stock(this._load);

  final VoidCallback _load;

  /// Google's ads count for an hour after they are loaded.
  static const _shelfLife = Duration(minutes: 55);

  /// Seconds between tries when none can be had, as when the phone is offline.
  /// After the last one it waits for the app to be opened again.
  static const _waits = [5, 15, 30, 60, 120, 300];

  bool _loading = false;
  int _fails = 0;
  DateTime? _since;
  Timer? _retry;

  bool get stale {
    final since = _since;
    return since != null && DateTime.now().difference(since) > _shelfLife;
  }

  /// Whether to send a request now: only one is ever on its way.
  bool begin() {
    if (_loading) return false;
    _retry?.cancel();
    _since = null;
    return _loading = true;
  }

  void arrived() {
    _loading = false;
    _fails = 0;
    _since = DateTime.now();
  }

  void failed() {
    _loading = false;
    if (_fails >= _waits.length) {
      _fails = 0;
      return;
    }
    _retry = Timer(Duration(seconds: _waits[_fails++]), _load);
  }
}
