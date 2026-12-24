// Generates store-ready screenshots at the exact pixel sizes Apple and Google
// ask for. Not part of the normal test suite — run it deliberately:
//
//   flutter test tool/store_screenshots.dart --update-goldens \
//     --dart-define=SCREENSHOT_MODE=true
//
// SCREENSHOT_MODE keeps kDebugMode-only developer notes and the daily gift out
// of the images — goldens always run in debug, so without it they render into
// the shots.
//
// Output lands in store/screenshots/{ios,ipad,android,android_tablet}/. The
// numbered ones are what tool/store_marketing.dart frames for the listing;
// iap_review_shop is the separate one both stores ask for when they review the
// in-app purchases.

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/logic/level_generator.dart';
import 'package:arrows_game/main.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/block_levels_screen.dart';
import 'package:arrows_game/screens/daily_history_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/screens/shop_screen.dart';
import 'package:arrows_game/services/iap_service.dart';
import 'package:arrows_game/theme/app_theme.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'store_fonts.dart';
import 'store_play.dart';

/// iPhone 6.3" (1206x2622 — what App Store Connect now asks for under
/// "iPhone with Dynamic Island"; it rejects the old 1290x2796), iPad Pro 12.9"
/// (2048x2732 — the size the App Store asks for when an app supports iPad) and
/// a common Android phone.
const _devices = <String, (Size, double)>{
  'ios': (Size(1206, 2622), 3),
  'ipad': (Size(2048, 2732), 2),
  'android': (Size(1080, 2400), 3),
  // Play asks for tablet shots separately, and without them the listing is
  // marked down for large screens however well the app behaves on one.
  'android_tablet': (Size(1600, 2560), 2),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadStoreFonts();
    muteSounds();
  });
  setUp(() async {
    await loadStoreProgress();
  });

  for (final entry in _devices.entries) {
    final platform = entry.key;
    final (size, dpr) = entry.value;

    Future<void> shot(
      WidgetTester tester,
      Widget page,
      String name, {
      Future<void> Function()? then,
    }) async {
      ignoreMissingPlugins();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The same wrapper the real app installs, so the tablet shots show the
        // enlarged interface an iPad actually gets rather than a phone one.
        builder: (context, child) => TabletScale(child: child!),
        home: page,
      ));
      // Let the entry animations settle.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 600));
      }
      await then?.call();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../store/screenshots/$platform/$name.png'),
      );
      // Whatever is still moving goes with the screen it was on.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    }

    /// Same capture, rendered under a different palette. Each theme owns a
    /// signature neon colour, and a listing that only ever shows one of them
    /// throws away the game's best asset.
    Future<void> themedShot(
      WidgetTester tester,
      String themeId,
      Widget page,
      String name,
    ) async {
      final owned = AppStore.instance.themePackOwned;
      // setTheme refuses the premium palettes unless the pack is owned, and
      // for a screenshot it is the colour that matters, not the entitlement.
      await AppStore.instance.setThemePackOwned(true);
      await ThemeController.instance.setTheme(themeId);
      addTearDown(() async {
        await AppStore.instance.setThemePackOwned(owned);
        await ThemeController.instance.setTheme('midnight');
      });
      await shot(tester, page, name);
    }

    group(platform, () {
      testWidgets('01 blocks', (t) async {
        await shot(
          t,
          const BlockGameScreen(levelId: 10),
          '01_blocks',
          then: () => playBlocks(t, 9),
        );
      });
      testWidgets('02 hard board', (t) async {
        await shot(
          t,
          GameScreen(customLevel: LevelCatalog.byId(56)),
          '02_hard_board',
          // A tablet's board reaches up to where the combo number shows, so
          // there the number goes first.
          then: () => playArrows(
            t,
            9,
            end: platform.contains('pad') || platform.contains('tablet')
                ? settled
                : midFlight,
          ),
        );
      });
      testWidgets('03 home', (t) async {
        // Made on another isolate, which a test only waits for outside its own
        // clock.
        await t.runAsync(() => BlockCatalog.prepare(storeLevel3d));
        await shot(t, const HomeScreen(), '03_home');
      });
      testWidgets('04 daily', (t) async {
        await shot(t, const DailyHistoryScreen(), '04_daily');
      });
      testWidgets('05 worlds', (t) async {
        await t.runAsync(() => BlockCatalog.prepare(storeLevel3d));
        await shot(t, const BlockLevelsScreen(), '05_worlds');
      });
      testWidgets('06 expert board', (t) async {
        // In yellow, so that the listing does not run pink all the way down.
        await themedShot(t, 'solar',
            GameScreen(customLevel: LevelCatalog.byId(78)), '06_expert_board');
      });

      // The crops the themes panel is built from: one board, four signature
      // colours, as far apart in hue as the palettes go.
      for (final (id, level) in const [
        ('ocean', 30),
        ('jungle', 30),
        ('ember', 30),
        ('candy', 30),
      ]) {
        testWidgets('theme $id', (t) async {
          await themedShot(t, id, GameScreen(customLevel: LevelCatalog.byId(level)),
              'theme_$id');
        });
      }
      // Not a store listing shot — this is the one Apple and Google ask for
      // when reviewing the in-app purchases, so both products have to be
      // showing as still buyable rather than owned.
      testWidgets('iap review shop', (t) async {
        // With ads back on, the screen builds an AdBanner and the ads SDK is
        // not present under `flutter test`; swallow its channel calls so the
        // banner just renders empty.
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/google_mobile_ads'),
          (call) async => null,
        );
        // setUp marks both as owned so the listing shots have no ad banner.
        // Go through AppStore's own setters: it caches SharedPreferences on
        // first init, so a freshly mocked instance would not reach it.
        await AppStore.instance.setRemoveAdsOwned(false);
        await AppStore.instance.setThemePackOwned(false);
        // AppStore holds the SharedPreferences instance it cached on the very
        // first init, so setUp's re-mock cannot undo this — put it back here or
        // every later shot renders an ad banner.
        addTearDown(() async {
          // Back to exactly what setUp establishes: ads removed (so no banner
          // in the listing shots) and the theme pack still locked (so the
          // themes shot keeps showing its padlocks and upsell).
          await AppStore.instance.setRemoveAdsOwned(true);
          await AppStore.instance.setThemePackOwned(false);
        });
        // The store is not reachable under `flutter test`, so the buttons would
        // say "Buy" and not the price. Stand in the real ones.
        IapService.instance.products = [
          ProductDetails(
            id: 'arrows_bundle',
            title: 'Everything Pack',
            description: 'No banner or pop-up ads, every theme, 30 hints.',
            price: r'$4.99',
            rawPrice: 4.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
          ProductDetails(
            id: 'arrows_remove_ads',
            title: 'Remove Ads',
            description: 'No banners or interstitials.',
            price: r'$3.99',
            rawPrice: 3.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
          ProductDetails(
            id: 'arrows_theme_pack',
            title: 'Theme Pack',
            description: 'Every theme.',
            price: r'$0.99',
            rawPrice: 0.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
          ProductDetails(
            id: 'arrows_hints_15',
            title: '15 Hints',
            description: 'Fifteen hints.',
            price: r'$0.99',
            rawPrice: 0.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
          ProductDetails(
            id: 'arrows_hints_60',
            title: '60 Hints',
            description: 'Sixty hints.',
            price: r'$2.99',
            rawPrice: 2.99,
            currencyCode: 'USD',
            currencySymbol: r'$',
          ),
        ];
        addTearDown(() => IapService.instance.products = []);
        await shot(t, const ShopScreen(), 'iap_review_shop');
        // The hint packs sit below the fold; App Review wants to see each
        // product where it is sold, so the scrolled shop is a second shot.
        await shot(
          t,
          const ShopScreen(),
          'iap_review_hints',
          then: () async {
            // To the end, which builds the last rows, then back until both
            // packs show.
            await t.drag(find.byType(ListView), const Offset(0, -2000));
            await t.pump(const Duration(milliseconds: 600));
            await Scrollable.ensureVisible(
              t.element(find.text('15 hints')),
              alignment: 0.2,
            );
            await t.pump(const Duration(milliseconds: 600));
          },
        );
      });
    });
  }
}
