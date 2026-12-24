import 'dart:io';

import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/rewards.dart';
import 'package:arrows_game/screens/block_game_screen.dart';
import 'package:arrows_game/screens/daily_history_screen.dart';
import 'package:arrows_game/screens/game_screen.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/screens/level_select_screen.dart';
import 'package:arrows_game/screens/more_apps_screen.dart';
import 'package:arrows_game/screens/settings_screen.dart';
import 'package:arrows_game/screens/shop_screen.dart';
import 'package:arrows_game/screens/sounds_screen.dart';
import 'package:arrows_game/screens/themes_screen.dart';
import 'package:arrows_game/theme/app_theme.dart';
import 'package:arrows_game/widgets/app_chrome.dart';
import 'package:arrows_game/widgets/coin.dart';
import 'package:arrows_game/widgets/game_chrome.dart';
import 'package:arrows_game/widgets/home_cards.dart';
import 'package:arrows_game/widgets/reward_panels.dart';
import 'package:arrows_game/widgets/unlock_offers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every screen around the boards, on the smallest phone there is, in all five
/// languages and with the text turned up. An overflow is an exception, which
/// fails a test by itself.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = AppStore.instance;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The stand-in font tests use is far wider than the real one.
    final font = File('assets/fonts/DMSans.ttf').readAsBytesSync();
    await (FontLoader('DMSans')
          ..addFont(Future.value(font.buffer.asByteData())))
        .load();
  });

  setUp(() async {
    await store.init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool('seen_how_to', true);
    await prefs.setBool('settings_sound', false);
    await prefs.setBool('settings_haptics', false);
    // Home asks Play for an update first. There is none.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('de.ffuf.in_app_update/methods'),
      (_) async => null,
    );
  });

  void size(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget app(Widget home, {Locale? locale, double text = 1}) => MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(text),
          ),
          child: child!,
        ),
        home: home,
      );

  /// A player some way in, with a streak that broke yesterday and a gift that
  /// has been opened, so that it does not cover Home.
  Future<void> someWayIn() async {
    final today = DateTime.now();
    for (var id = 1; id <= 14; id++) {
      await store.completeLevel(id, stars: 3);
    }
    for (final back in [4, 3, 2]) {
      await store.recordDaily(2, date: dayKey(daysBefore(today, back)));
    }
    await store.claimGift();
  }

  for (final (name, screen) in <(String, Widget Function())>[
    ('home', () => const HomeScreen()),
    ('levels', () => const LevelSelectScreen()),
    ('daily', () => const DailyHistoryScreen()),
    ('shop', () => const ShopScreen()),
    ('themes', () => const ThemesScreen()),
    ('sounds', () => const SoundsScreen()),
    ('settings', () => const SettingsScreen()),
    ('more apps', () => const MoreAppsScreen()),
  ]) {
    testWidgets('$name fits the smallest phone in every language', (
      tester,
    ) async {
      await someWayIn();
      for (final locale in AppLocalizations.supportedLocales) {
        for (final text in [1.0, 1.3]) {
          size(tester, const Size(320, 568));
          await tester.pumpWidget(app(screen(), locale: locale, text: text));
          await tester.pump(const Duration(seconds: 1));
          // All of it, down to the end.
          for (var i = 0; i < 4; i++) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -500),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
          }
          expect(tester.takeException(), isNull, reason: '$locale x$text');
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the panels fit the smallest phone in every language', (
    tester,
  ) async {
    await someWayIn();
    await (await SharedPreferences.getInstance()).remove('gift_date');
    size(tester, const Size(320, 568));
    for (final locale in AppLocalizations.supportedLocales) {
      for (final open in <void Function(BuildContext)>[
        showGift,
        offerSaveStreak,
        offerReminder,
        (c) => askForTrial(
              c,
              name: 'Music Box',
              body: AppLocalizations.of(c).soundsTrialBody,
            ),
        (c) => showPrize(c, AppLocalizations.of(c).chestTitle, Rewards.chest),
        (c) => showGamePanel(
              c,
              WinPanel(
                title: AppLocalizations.of(c).gameDailyClear,
                subtitle: AppLocalizations.of(c).gameLevelLabel(333),
                mistakes: 2,
                hints: 3,
                stars: 3,
                hasNext: true,
                coins: 40,
                onShare: () {},
                onReplay: () {},
                onNext: () {},
              ),
            ),
      ]) {
        late BuildContext at;
        await tester.pumpWidget(
          app(
            Builder(
              builder: (context) {
                at = context;
                return const Scaffold();
              },
            ),
            locale: locale,
            text: 1.3,
          ),
        );
        open(at);
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  group('home', () {
    testWidgets('keeps missions and chests from a player who is new', (
      tester,
    ) async {
      size(tester, const Size(390, 1400));
      await tester.pumpWidget(app(const HomeScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(MissionsCard), findsNothing);
      expect(find.byType(ChestCard), findsNothing);
      // Nor does a gift jump out before there has been a game.
      expect(find.text('Collect'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('opens the gift by itself once a day', (tester) async {
      size(tester, const Size(390, 1400));
      await store.completeLevel(1, stars: 3);
      final before = store.coins;
      await tester.pumpWidget(app(const HomeScreen()));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.tap(find.text('Collect'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(store.coins, before + Rewards.gifts[0].coins);
      await tester.tap(find.text('Done'));
      await tester.pump(const Duration(seconds: 1));

      await tester.pumpWidget(app(const HomeScreen()));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.text('Collect'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('hands over a chest that is full', (tester) async {
      size(tester, const Size(390, 1400));
      await someWayIn();
      final before = store.coins;
      await tester.pumpWidget(app(const HomeScreen()));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byType(ChestCard));
      await tester.pump(const Duration(milliseconds: 600));
      expect(store.coins, before + Rewards.chest.coins);
      expect(store.chestReady, isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  // An iPhone's inset keeps the buttons away from its clock. Android's ends
  // with the status icons, so the screens add to it.
  for (final (name, screen) in <(String, Widget Function())>[
    ('home', () => const HomeScreen()),
    ('settings', () => const SettingsScreen()),
    ('a board', () => const GameScreen(levelId: 3)),
    ('a shape', () => const BlockGameScreen(levelId: 3)),
  ]) {
    testWidgets('$name keeps its buttons off the status bar', (tester) async {
      await someWayIn();
      final android = defaultTargetPlatform == TargetPlatform.android;
      for (final phone in const [Size(320, 568), Size(360, 800)]) {
        size(tester, phone);
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
        await tester.pumpWidget(app(screen()));
        await tester.pump(const Duration(seconds: 1));
        final bar = tester.getRect(find.byType(CircleIconButton).first);
        expect(bar.top, 24 + (android ? 18 : 8), reason: '$phone');
        expect(tester.takeException(), isNull, reason: '$phone');
      }
      await tester.pumpWidget(const SizedBox());
    },
        variant: const TargetPlatformVariant(
          {TargetPlatform.android, TargetPlatform.iOS},
        ));
  }

  testWidgets('a broken streak is mended with coins', (tester) async {
    size(tester, const Size(390, 844));
    await someWayIn();
    await store.addCoins(500);
    final before = store.coins;
    await tester.pumpWidget(app(const DailyHistoryScreen()));
    await tester.pump(const Duration(seconds: 1));
    // The button above glints for ever, so there is no settling to wait for.
    await tester.tap(find.byIcon(Icons.healing_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(PrizeRow).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(store.coins, before - Rewards.streakPrice);
    expect((store.dailyStreak, store.lostStreak), (3, 0));
  });

  testWidgets('a theme is bought with coins and put on', (tester) async {
    size(tester, const Size(390, 1500));
    await store.addCoins(1300);
    await tester.pumpWidget(app(const ThemesScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Jungle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect((store.coins, store.themeId), (100, 'jungle'));

    // Not enough left for the next: it says so and takes nothing.
    await tester.tap(find.text('Electric'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(store.coins, 100);
    await tester.pump(const Duration(seconds: 6));
  });
}
