import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations_en.dart';
import 'package:arrows_game/logic/rewards.dart';
import 'package:arrows_game/services/ads_service.dart';
import 'package:arrows_game/services/reminder_service.dart';
import 'package:arrows_game/services/share_service.dart';
import 'package:arrows_game/theme/game_themes.dart';
import 'package:arrows_game/theme/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The things that bring a player back: coins, gifts, missions, chests, the
/// streak and the reminder, lived through day by day.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = AppStore.instance;
  late DateTime now;
  void goTo(int day, [int hour = 12]) => now = DateTime(2026, 12, day, hour);

  setUpAll(() => SharedPreferences.setMockInitialValues({}));
  setUp(() async {
    await store.init();
    await (await SharedPreferences.getInstance()).clear();
    goTo(1);
    store.clock = () => now;
  });
  tearDown(() => store.clock = DateTime.now);

  const win = PlayResult(stars: 3, pieces: 30, bestStreak: 9, hints: 0);

  group('coins', () {
    test('a board pays once, then only for new stars', () async {
      expect(await store.completeLevel(1, stars: 1), 10);
      expect(await store.completeLevel(1, stars: 1), 0);
      expect(await store.completeLevel(1, stars: 3), 10);
      expect(await store.completeLevel(1, stars: 2), 0);
      expect(store.coins, 20);
      expect(store.starsFor(1), 3);
    });

    test('a 3D boss pays more than the level before it', () async {
      final plain = await store.completeLevel3d(9, stars: 3);
      final boss = await store.completeLevel3d(10, stars: 3);
      expect(boss, plain + 20);
    });

    test('nothing is sold without the coins for it', () async {
      expect(await store.buyHintWithCoins(), isFalse);
      expect(await store.buyTheme('jungle', 1200), isFalse);
      await store.addCoins(100);
      expect(await store.buyHintWithCoins(), isTrue);
      expect((store.coins, store.bonusHints), (20, 1));
    });

    test('a theme is paid for once and survives a reset', () async {
      final theme = GameThemes.jungle;
      final themes = ThemeController.instance;
      expect(themes.canUse(theme), isFalse);
      await store.addCoins(theme.price + 5);
      expect(await store.buyTheme(theme.id, theme.price), isTrue);
      expect(await store.buyTheme(theme.id, theme.price), isTrue);
      expect(store.coins, 5);
      await store.resetProgress();
      expect(themes.canUse(theme), isTrue);
    });

    test('the theme pack opens every theme', () async {
      await store.setThemePackOwned(true);
      expect(GameThemes.all.every(ThemeController.instance.canUse), isTrue);
    });

    test('ads in the shop pay a few times a day', () async {
      for (var i = 0; i < 8; i++) {
        await store.grantAdCoins();
      }
      expect(store.coins, Rewards.adCoins * Rewards.adCoinsPerDay);
      expect(store.adCoinsLeft, 0);
      goTo(2);
      expect(store.adCoinsLeft, Rewards.adCoinsPerDay);
    });
  });

  group('gift', () {
    test('opens once a day, and a missed day loses nothing', () async {
      expect(await store.claimGift(), Rewards.gifts[0]);
      expect(await store.claimGift(), const Prize());
      goTo(2);
      expect(await store.claimGift(times: 2), Rewards.gifts[1] * 2);
      goTo(6);
      expect(await store.claimGift(), Rewards.gifts[2]);
      expect(store.coins, 30 + 80);
      expect(store.bonusHints, 1);
    });

    test('the seventh is followed by the first', () async {
      for (var day = 1; day <= 8; day++) {
        goTo(day);
        expect(await store.claimGift(), Rewards.gifts[(day - 1) % 7]);
      }
    });

    test('turning the clock back does not bring it out again', () async {
      goTo(5);
      await store.claimGift();
      goTo(4);
      expect(store.giftReady, isFalse);
    });
  });

  group('missions', () {
    /// Wins until everything that can be finished is.
    Future<void> playThrough() async {
      for (var i = 0; i < 6; i++) {
        await store.recordPlay(win);
        await store.recordPlay(
          const PlayResult(
            stars: 3,
            pieces: 30,
            bestStreak: 13,
            hints: 0,
            is3d: true,
            isDaily: true,
          ),
        );
      }
    }

    test('are three, the same all day, and doable on any day', () async {
      for (var d = 0; d < 400; d++) {
        final key = dayKey(DateTime(2026, 12, 1 + d));
        final day = Rewards.missionsFor(key);
        expect(day.map((m) => m.kind).toSet(), hasLength(3), reason: key);
        expect(
          [for (final m in Rewards.missionsFor(key)) (m.kind, m.goal)],
          [for (final m in day) (m.kind, m.goal)],
        );
      }
    });

    test('pay once each, and the last one brings the bonus', () async {
      expect(await store.claimMission(0), const Prize());
      await playThrough();
      expect(store.missions.every((m) => m.ready), isTrue);
      var sum = 0;
      for (var i = 0; i < 3; i++) {
        final prize = await store.claimMission(i);
        sum += prize.coins;
        expect(prize.hints, i == 2 ? Rewards.allMissions.hints : 0);
        expect(await store.claimMission(i), const Prize());
      }
      expect(store.coins, sum);
      expect(
        sum,
        store.missions.fold(
          Rewards.allMissions.coins,
          (a, m) => a + m.mission.coins,
        ),
      );
    });

    test('left uncollected they pay by themselves the next day', () async {
      await playThrough();
      final due = store.missions.fold(0, (a, m) => a + m.mission.coins);
      goTo(2);
      expect(store.missions.every((m) => m.progress == 0), isTrue);
      await store.recordPlay(win);
      expect(store.coins, due + Rewards.allMissions.coins);
    });
  });

  group('star chest', () {
    test('fills with stars from both modes', () async {
      for (var id = 1; id <= 5; id++) {
        await store.completeLevel(id, stars: 3);
        await store.completeLevel3d(id, stars: 2);
      }
      expect((store.chestStars, store.chestReady), (25, false));
      await store.completeLevel(6, stars: 3);
      await store.completeLevel(7, stars: 3);
      expect((store.chestStars, store.chestReady), (31, true));
      expect(await store.openChest(), Rewards.chest);
      expect(await store.openChest(), const Prize());
      expect(store.chestStars, 1);
    });

    test('an old player finds one waiting, not a dozen', () async {
      final prefs = await SharedPreferences.getInstance();
      for (var id = 1; id <= 100; id++) {
        await prefs.setInt('level_stars_$id', 3);
      }
      expect(store.chestReady, isTrue);
      await store.completeLevel(101, stars: 1);
      await store.openChest();
      expect((store.chestStars, store.chestReady), (1, false));
    });

    test('a reset starts it from nothing', () async {
      for (var id = 1; id <= 15; id++) {
        await store.completeLevel(id, stars: 3);
      }
      await store.openChest();
      await store.resetProgress();
      expect(store.chestStars, 0);
      await store.completeLevel(1, stars: 3);
      expect(store.chestStars, 3);
    });
  });

  group('streak', () {
    test('grows a day at a time and pays more as it does', () async {
      expect(await store.recordDaily(3), 40 + 30 + 5);
      goTo(2);
      expect(store.dailyStreak, 1);
      expect(await store.recordDaily(1), 40 + 10 + 10);
      expect(await store.recordDaily(3), 20);
      expect(store.dailyStreak, 2);
    });

    test('a board finished after midnight counts for its own day', () async {
      goTo(1);
      await store.recordDaily(2);
      goTo(3, 0);
      await store.recordDaily(3, date: '2026-12-02');
      expect(store.dailyStreak, 2);
      expect(store.dailyBestStars, isNull);
    });

    test('can be saved the day after, and only then', () async {
      for (var day = 1; day <= 4; day++) {
        goTo(day);
        await store.recordDaily(3);
      }
      goTo(5);
      expect((store.dailyStreak, store.lostStreak), (4, 0));
      goTo(6);
      expect((store.dailyStreak, store.lostStreak), (0, 4));
      await store.saveStreak();
      expect((store.dailyStreak, store.lostStreak), (4, 0));
      await store.recordDaily(3);
      // The day that was paid for holds the streak but does not count.
      expect(store.dailyStreak, 5);
      goTo(9);
      expect((store.dailyStreak, store.lostStreak), (0, 0));
      expect(store.bestStreak, 5);
    });

    test('runs on past ninety days', () async {
      for (var day = 1; day <= 120; day++) {
        now = DateTime(2026, 12, day, 12);
        await store.recordDaily(1);
      }
      expect(store.dailyStreak, 120);
    });
  });

  group('reminder', () {
    final l = AppLocalizationsEn();
    List<Reminder> plan() => ReminderService.instance.upcoming(l);

    test('thins out and then stops', () {
      expect(
        [for (final r in plan()) r.at],
        [for (final d in [1, 2, 3, 4, 6, 8, 15]) DateTime(2026, 12, d, 19)],
      );
    });

    test('leaves today alone once the board is cleared', () async {
      await store.recordDaily(3);
      expect(plan().first.at, DateTime(2026, 12, 2, 19));
    });

    test('is not set for an hour that has passed', () {
      goTo(1, 20);
      expect(plan().first.at, DateTime(2026, 12, 2, 19));
    });

    test('speaks of the streak only while there is one to lose', () async {
      await store.recordDaily(3);
      goTo(2);
      await store.recordDaily(3);
      final about = plan().where((r) => r.title == l.reminderStreakTitle(2));
      expect([for (final r in about) r.at], [DateTime(2026, 12, 3, 19)]);
    });

    test('is never planned for a player who was not asked', () async {
      expect(store.reminderAsked, isFalse);
      await ReminderService.instance.plan();
      expect(store.reminderOn, isFalse);
    });
  });

  test('ads that are not there are never offered or paid for', () async {
    expect(AdsService.instance.rewardedAvailable.value, isFalse);
    expect(await AdsService.instance.maybeShowInterstitialAfterWin(), isFalse);
    expect(store.interstitialsSeen, 0);
  });

  test('a shared result carries the date, the stars and one link', () async {
    await initializeDateFormatting('en');
    final text = ShareService.dailyText(
      AppLocalizationsEn(),
      date: '2026-12-24',
      stars: 3,
      streak: 4,
    );
    expect(text, contains('Dec 24'));
    expect(text, contains('⭐⭐⭐'));
    expect(text, contains('4'));
    expect(ShareService.link.allMatches(text), hasLength(1));
  });
}
