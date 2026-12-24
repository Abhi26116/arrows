/// Central knobs for monetization + Firebase.
class AppConfig {
  AppConfig._();

  /// Set `true` after running `flutterfire configure` and filling
  /// [DefaultFirebaseOptions] in `lib/firebase/firebase_options.dart`.
  static const bool firebaseEnabled = false;

  /// Live ads are opt-in: only builds passing `--dart-define=LIVE_ADS=true`
  /// serve them. Everything else — including `flutter run --release` on a test
  /// device — gets Google's sample ads.
  ///
  /// The store workflows in `codemagic.yaml` pass the flag. Never test a live
  /// build by tapping your own ads; that can get the AdMob account suspended.
  static const bool useLiveAds = bool.fromEnvironment('LIVE_ADS');

  // —— Live AdMob IDs ——
  //
  // The app IDs are also duplicated natively, and all three must agree.
  //   android/app/src/main/AndroidManifest.xml → com.google.android.gms.ads.APPLICATION_ID
  //   ios/Runner/Info.plist                    → GADApplicationIdentifier

  static const androidAdmobAppId = 'ca-app-pub-9350608203842553~3050594303';
  static const iosAdmobAppId = 'ca-app-pub-9350608203842553~3329745579';

  static const androidBannerAdUnitId = 'ca-app-pub-9350608203842553/8111349297';
  static const iosBannerAdUnitId = 'ca-app-pub-9350608203842553/6111871911';

  static const androidInterstitialAdUnitId =
      'ca-app-pub-9350608203842553/9895153921';
  static const iosInterstitialAdUnitId =
      'ca-app-pub-9350608203842553/9631430049';

  static const androidRewardedAdUnitId =
      'ca-app-pub-9350608203842553/1264915513';
  static const iosRewardedAdUnitId = 'ca-app-pub-9350608203842553/5920300221';

  /// Extra belt-and-braces: devices here always get test ads, even in a live
  /// build. Grab the id from the device log line "To get test ads on this
  /// device, set: … testDeviceIdentifiers = [ "<id>" ]".
  static const List<String> testDeviceIds = <String>[];

  // —— Consent testing ——
  //
  // The consent form is only offered to users Google places in the EEA or UK,
  // so from anywhere else `isConsentFormAvailable()` returns false, no form is
  // shown, and "Privacy options" stays hidden in Settings. These two knobs let
  // a test device pretend it is in Europe.

  /// Makes UMP treat this device as an EEA user. Opt-in via
  /// `--dart-define=CONSENT_TEST_EEA=true` — never passed by the store builds.
  ///
  /// Only takes effect on a device listed in [consentTestDeviceIds]; UMP
  /// ignores the override everywhere else.
  static const bool consentTestEea = bool.fromEnvironment('CONSENT_TEST_EEA');

  /// Set by `tool/store_screenshots.dart` so developer-only scaffolding is
  /// left out of generated store images. Never passed by a real build.
  static const bool screenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

  /// UMP test devices. **Not** the same ids as [testDeviceIds] — take this one
  /// from the log line "Use ConsentDebugSettings.Builder()
  /// .addTestDeviceHashedId("<id>")" printed on the first run.
  static const List<String> consentTestDeviceIds = <String>[];

  // Where the app lives in the two stores.
  static const appStoreId = '6806600440';
  static const appStoreUrl = 'https://apps.apple.com/app/id$appStoreId';
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.arrowsgame.arrows_game';

  // The list of our other apps, kept in the `promo_apps` table of TinyGenius
  // Hub: a row added there shows up in both apps without a release. The key is
  // the public one that ships in every copy of TinyGenius; the table can only
  // be read with it.
  static const promoAppsUrl = 'https://cetlruhxofeixhchofsh.supabase.co/rest/v1/promo_apps';
  static const promoAppsKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNldGxydWh4b2ZlaXhoY2hvZnNoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg5MzkxNDksImV4cCI6MjA5NDUxNTE0OX0.1fylGkZsYShaOIsDP8NNtgQO8YRRH38cZa2PfrQLniY';

  // Products, created under these exact ids in Play Console and App Store
  // Connect. The first three are non-consumables (restorable); the hint packs
  // are consumables and can be bought again.
  static const iapRemoveAds = 'arrows_remove_ads';
  static const iapThemePack = 'arrows_theme_pack';
  static const iapBundle = 'arrows_bundle';
  static const iapHints15 = 'arrows_hints_15';
  static const iapHints60 = 'arrows_hints_60';

  /// Hints each product adds. The non-consumables add theirs once per
  /// install, on the purchase itself and never on a restore.
  static const hintsPerProduct = <String, int>{
    iapRemoveAds: 10,
    iapBundle: 30,
    iapHints15: 15,
    iapHints60: 60,
  };

  static const leaderboardCollection = 'leaderboard';
}

/// Google's public sample ad units, used automatically in debug builds.
class AdTestIds {
  AdTestIds._();

  static const androidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const iosBanner = 'ca-app-pub-3940256099942544/2934735716';

  static const androidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const iosInterstitial = 'ca-app-pub-3940256099942544/4411468910';

  static const androidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const iosRewarded = 'ca-app-pub-3940256099942544/1712485313';
}
