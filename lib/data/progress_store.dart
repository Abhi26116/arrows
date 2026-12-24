import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/endless_levels.dart';
import '../logic/level_generator.dart';
import '../logic/rewards.dart';

class DailyRecord {
  const DailyRecord({required this.date, required this.stars});

  final String date;
  final int stars;

  Map<String, dynamic> toJson() => {'date': date, 'stars': stars};

  factory DailyRecord.fromJson(Map<String, dynamic> json) => DailyRecord(
        date: json['date'] as String,
        stars: json['stars'] as int,
      );
}

/// One of today's missions and how far along it is.
class MissionState {
  const MissionState(this.mission, this.progress, {required this.claimed});

  final Mission mission;
  final int progress;
  final bool claimed;

  bool get done => progress >= mission.goal;
  bool get ready => done && !claimed;
}

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  static const _keyMax = 'max_unlocked_level';
  static const _keyStars = 'level_stars_';
  static const _keyMax3d = 'max_unlocked_level_3d';
  static const _keyStars3d = 'level_stars_3d_';
  static const _keySound = 'settings_sound';
  static const _keyHaptics = 'settings_haptics';
  static const _keySeenHowTo = 'seen_how_to';
  static const _keyBestDaily = 'best_daily';
  static const _keyDailyDate = 'daily_date';
  static const _keyDailyHistory = 'daily_history';
  static const _keyTheme = 'theme_id';
  static const _keyRemoveAds = 'entitlement_remove_ads';
  static const _keyThemePack = 'entitlement_theme_pack';
  static const _keyDisplayName = 'display_name';
  static const _keyWinStreakAds = 'wins_since_interstitial';
  static const _keyBonusHints = 'bonus_hints';
  static const _keyShowGrid = 'settings_show_grid';
  static const _keyLocale = 'settings_locale';
  static const _keyThemeTrial = 'theme_trial_until_';
  static const _keySoundStyle = 'sound_style';
  static const _keyCoinSounds = 'coin_sounds';
  static const _keySoundTrial = 'sound_trial_until_';
  static const _keyGrantedPurchases = 'granted_purchase_ids';
  static const _keyGrantedOnce = 'granted_once_';
  static const _keyCoins = 'coins';
  static const _keyCoinThemes = 'coin_themes';
  static const _keyGiftDate = 'gift_date';
  static const _keyGiftIndex = 'gift_index';
  static const _keyMissionDate = 'missions_date';
  static const _keyMissionProgress = 'missions_progress';
  static const _keyMissionClaimed = 'missions_claimed';
  static const _keyChests = 'star_chests_opened';
  static const _keySavedDays = 'streak_saved_days';
  static const _keyBestStreak = 'best_streak';
  static const _keyAdCoinsDate = 'ad_coins_date';
  static const _keyAdCoinsCount = 'ad_coins_count';
  static const _keyReminder = 'reminder_on';
  static const _keyReminderAt = 'reminder_minutes';
  static const _keyReminderAsked = 'reminder_asked';
  static const _keyAdsSeen = 'interstitials_seen';
  static const _keyOfferedAt = 'remove_ads_offered_at';

  SharedPreferences? _prefs;

  /// What time it is. Only tests replace it: they live through several days.
  DateTime Function() clock = DateTime.now;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // —— Progress ——

  int get maxUnlocked {
    final v = _prefs?.getInt(_keyMax) ?? 1;
    return v < 1 ? 1 : v;
  }

  Future<void> unlockUpTo(int levelId) async {
    await init();
    if (levelId > maxUnlocked) {
      await _prefs!.setInt(_keyMax, levelId);
      notifyListeners();
    }
  }

  /// Saves a cleared board and pays for it. Returns the coins it earned.
  Future<int> completeLevel(int levelId, {required int stars}) async {
    await init();
    await _settleChests();
    final key = '$_keyStars$levelId';
    final prev = _prefs!.getInt(key) ?? 0;
    if (stars > prev) {
      await _prefs!.setInt(key, stars);
    }
    await unlockUpTo(levelId + 1);
    final coins = Rewards.forLevel(stars: stars, before: prev);
    await addCoins(coins);
    notifyListeners();
    return coins;
  }

  /// Clears level progress and stars. Purchases, settings, and daily history
  /// are deliberately kept.
  Future<void> resetProgress() async {
    await init();
    for (var i = 1; i <= LevelCatalog.count; i++) {
      await _prefs!.remove('$_keyStars$i');
    }
    await _prefs!.remove(_keyMax);
    for (var i = 1; i <= maxUnlocked3d; i++) {
      await _prefs!.remove('$_keyStars3d$i');
    }
    await _prefs!.remove(_keyMax3d);
    // The stars start again from nothing, and so do the chests they fill.
    await _prefs!.setInt(_keyChests, 0);
    notifyListeners();
  }

  int starsFor(int levelId) => _prefs?.getInt('$_keyStars$levelId') ?? 0;

  bool isUnlocked(int levelId) => levelId <= maxUnlocked;

  int get totalStars {
    var sum = 0;
    for (var i = 1; i <= LevelCatalog.count; i++) {
      sum += starsFor(i);
    }
    return sum;
  }

  int get clearedCount {
    var n = 0;
    for (var i = 1; i <= LevelCatalog.count; i++) {
      if (starsFor(i) > 0) n++;
    }
    return n;
  }

  // —— 3D mode ——
  //
  // Kept apart from the 2D campaign: the two number their levels separately,
  // and the 2D totals feed the leaderboard.

  int get maxUnlocked3d => max(1, _prefs?.getInt(_keyMax3d) ?? 1);

  bool isUnlocked3d(int levelId) => levelId <= maxUnlocked3d;

  int starsFor3d(int levelId) => _prefs?.getInt('$_keyStars3d$levelId') ?? 0;

  int get totalStars3d {
    var sum = 0;
    for (var i = 1; i <= maxUnlocked3d; i++) {
      sum += starsFor3d(i);
    }
    return sum;
  }

  int get clearedCount3d {
    var n = 0;
    for (var i = 1; i <= maxUnlocked3d; i++) {
      if (starsFor3d(i) > 0) n++;
    }
    return n;
  }

  /// Boards cleared in either mode: how well this player knows the game, which
  /// is what the timing of ads and ratings goes by.
  int get clearedAnywhere => clearedCount + clearedCount3d;

  /// Saves a cleared 3D level and pays for it. Returns the coins it earned.
  Future<int> completeLevel3d(int levelId, {required int stars}) async {
    await init();
    await _settleChests();
    final prev = starsFor3d(levelId);
    if (stars > prev) {
      await _prefs!.setInt('$_keyStars3d$levelId', stars);
    }
    if (levelId + 1 > maxUnlocked3d) {
      await _prefs!.setInt(_keyMax3d, levelId + 1);
    }
    final coins = Rewards.forLevel(
      stars: stars,
      before: prev,
      boss: EndlessLevels.isBoss(levelId),
    );
    await addCoins(coins);
    notifyListeners();
    return coins;
  }

  // —— Coins ——

  int get coins => _prefs?.getInt(_keyCoins) ?? 0;

  Future<void> addCoins(int count) async {
    if (count <= 0) return;
    await init();
    await _prefs!.setInt(_keyCoins, coins + count);
    notifyListeners();
  }

  /// Pays [price] if there is enough, and reports whether there was.
  Future<bool> spendCoins(int price) async {
    await init();
    if (price < 0 || coins < price) return false;
    await _prefs!.setInt(_keyCoins, coins - price);
    notifyListeners();
    return true;
  }

  Future<void> give(Prize prize) async {
    await addCoins(prize.coins);
    if (prize.hints > 0) await addBonusHints(prize.hints);
  }

  Future<bool> buyHintWithCoins() async {
    if (!await spendCoins(Rewards.hintPrice)) return false;
    await addBonusHints(1);
    return true;
  }

  /// Themes and sounds bought with coins. They are kept for good, a reset
  /// included.
  bool ownsTheme(String themeId) => _owns(_keyCoinThemes, themeId);

  bool ownsSound(String styleId) => _owns(_keyCoinSounds, styleId);

  bool _owns(String list, String id) =>
      _prefs?.getStringList(list)?.contains(id) ?? false;

  Future<bool> buyTheme(String themeId, int price) =>
      _buy(_keyCoinThemes, themeId, price);

  Future<bool> buySound(String styleId, int price) =>
      _buy(_keyCoinSounds, styleId, price);

  Future<bool> _buy(String list, String id, int price) async {
    await init();
    if (_owns(list, id)) return true;
    if (!await spendCoins(price)) return false;
    await _prefs!.setStringList(list, [...?_prefs!.getStringList(list), id]);
    notifyListeners();
    return true;
  }

  /// How many more times today the shop pays coins for an ad.
  int get adCoinsLeft {
    if (_prefs?.getString(_keyAdCoinsDate) != _todayKey) {
      return Rewards.adCoinsPerDay;
    }
    return max(
      0,
      Rewards.adCoinsPerDay - (_prefs?.getInt(_keyAdCoinsCount) ?? 0),
    );
  }

  Future<void> grantAdCoins() async {
    await init();
    final left = adCoinsLeft;
    if (left == 0) return;
    await _prefs!.setString(_keyAdCoinsDate, _todayKey);
    await _prefs!.setInt(_keyAdCoinsCount, Rewards.adCoinsPerDay - left + 1);
    await addCoins(Rewards.adCoins);
  }

  // —— Daily gift ——

  /// Whether today's gift is still to be opened. A clock turned back does not
  /// bring yesterday's out again.
  bool get giftReady {
    final last = _prefs?.getString(_keyGiftDate);
    return last == null || _todayKey.compareTo(last) > 0;
  }

  /// Which of the seven is next, from 0.
  int get giftIndex => (_prefs?.getInt(_keyGiftIndex) ?? 0) % Rewards.gifts.length;

  /// Hands over today's gift, [times] over, or nothing if it is already gone.
  Future<Prize> claimGift({int times = 1}) async {
    await init();
    if (!giftReady) return const Prize();
    final prize = Rewards.gifts[giftIndex] * times;
    await _prefs!.setString(_keyGiftDate, _todayKey);
    await _prefs!.setInt(_keyGiftIndex, giftIndex + 1);
    await give(prize);
    notifyListeners();
    return prize;
  }

  // —— Missions ——

  List<int> _missionNumbers(String key) => [
        for (final v in _prefs?.getStringList(key) ?? const <String>[])
          int.tryParse(v) ?? 0,
      ];

  List<MissionState> _missionsOf(String date) {
    final progress = _missionNumbers(_keyMissionProgress);
    final claimed = _missionNumbers(_keyMissionClaimed);
    final started = _prefs?.getString(_keyMissionDate) == date;
    return [
      for (final (i, mission) in Rewards.missionsFor(date).indexed)
        MissionState(
          mission,
          started && i < progress.length ? progress[i] : 0,
          claimed: started && claimed.contains(i),
        ),
    ];
  }

  List<MissionState> get missions => _missionsOf(_todayKey);

  /// Turns the page to today. A mission that was finished but not collected is
  /// paid out here, so forgetting to tap a button never costs anything.
  Future<void> _openMissions() async {
    await init();
    final date = _prefs!.getString(_keyMissionDate);
    if (date == _todayKey) return;
    if (date != null) {
      for (var i = 0; i < 3; i++) {
        await _payMission(date, i);
      }
    }
    await _prefs!.setString(_keyMissionDate, _todayKey);
    await _prefs!.setStringList(_keyMissionProgress, const ['0', '0', '0']);
    await _prefs!.setStringList(_keyMissionClaimed, const []);
  }

  /// Counts a finished board towards today's missions.
  Future<void> recordPlay(PlayResult play) async {
    await _openMissions();
    await _prefs!.setStringList(_keyMissionProgress, [
      for (final m in missions) '${m.mission.advance(m.progress, play)}',
    ]);
    notifyListeners();
  }

  /// Collects mission [index]. With the last of the three comes the bonus.
  Future<Prize> claimMission(int index) async {
    await _openMissions();
    return _payMission(_todayKey, index);
  }

  Future<Prize> _payMission(String date, int index) async {
    final states = _missionsOf(date);
    if (index >= states.length || !states[index].ready) return const Prize();
    final claimed = [..._missionNumbers(_keyMissionClaimed), index];
    await _prefs!.setStringList(
      _keyMissionClaimed,
      [for (final i in claimed) '$i'],
    );
    final all = claimed.length == states.length;
    final prize = Prize(
      coins: states[index].mission.coins +
          (all ? Rewards.allMissions.coins : 0),
      hints: all ? Rewards.allMissions.hints : 0,
    );
    await give(prize);
    return prize;
  }

  // —— Star chest ——

  int get allStars => totalStars + totalStars3d;

  /// Chests opened so far. Someone who arrives from an older version with
  /// hundreds of stars finds one chest waiting, not a dozen.
  int get _chests =>
      _prefs?.getInt(_keyChests) ?? max(0, allStars ~/ Rewards.starsPerChest - 1);

  /// Writes that first count down before more stars can move it.
  Future<void> _settleChests() async {
    if (_prefs!.containsKey(_keyChests)) return;
    await _prefs!.setInt(_keyChests, _chests);
  }

  /// Stars collected towards the next chest.
  int get chestStars => max(0, allStars - _chests * Rewards.starsPerChest);

  bool get chestReady => chestStars >= Rewards.starsPerChest;

  Future<Prize> openChest() async {
    await init();
    if (!chestReady) return const Prize();
    await _prefs!.setInt(_keyChests, _chests + 1);
    await give(Rewards.chest);
    return Rewards.chest;
  }

  // —— Reminder ——

  bool get reminderOn => _prefs?.getBool(_keyReminder) ?? false;

  /// Minutes after midnight. Seven in the evening unless changed.
  int get reminderMinutes => _prefs?.getInt(_keyReminderAt) ?? 19 * 60;

  /// The player has been asked once, whatever the answer was.
  bool get reminderAsked => _prefs?.getBool(_keyReminderAsked) ?? false;

  Future<void> setReminder({required bool on, int? minutes}) async {
    await init();
    await _prefs!.setBool(_keyReminder, on);
    await _prefs!.setBool(_keyReminderAsked, true);
    if (minutes != null) await _prefs!.setInt(_keyReminderAt, minutes);
    notifyListeners();
  }

  Future<void> setReminderAsked() async {
    await init();
    await _prefs!.setBool(_keyReminderAsked, true);
  }

  // —— Settings ——

  bool get soundEnabled => _prefs?.getBool(_keySound) ?? true;

  Future<void> setSoundEnabled(bool value) async {
    await init();
    await _prefs!.setBool(_keySound, value);
    notifyListeners();
  }

  bool get hapticsEnabled => _prefs?.getBool(_keyHaptics) ?? true;

  Future<void> setHapticsEnabled(bool value) async {
    await init();
    await _prefs!.setBool(_keyHaptics, value);
    notifyListeners();
  }

  bool get showGrid => _prefs?.getBool(_keyShowGrid) ?? false;

  /// Language override, or null to follow the phone. Stored as a bare
  /// language code — the app has one translation per language, not per region.
  String? get localeCode {
    final v = _prefs?.getString(_keyLocale);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setLocaleCode(String? code) async {
    await init();
    await _prefs!.setString(_keyLocale, code ?? '');
    notifyListeners();
  }

  Future<void> setShowGrid(bool value) async {
    await init();
    await _prefs!.setBool(_keyShowGrid, value);
    notifyListeners();
  }

  bool get seenHowTo => _prefs?.getBool(_keySeenHowTo) ?? false;

  Future<void> setSeenHowTo(bool value) async {
    await init();
    await _prefs!.setBool(_keySeenHowTo, value);
    notifyListeners();
  }

  String get themeId => _prefs?.getString(_keyTheme) ?? 'midnight';

  Future<void> setThemeId(String id) async {
    await init();
    await _prefs!.setString(_keyTheme, id);
    notifyListeners();
  }

  String get soundStyleId => _prefs?.getString(_keySoundStyle) ?? 'classic';

  Future<void> setSoundStyleId(String id) async {
    await init();
    await _prefs!.setString(_keySoundStyle, id);
    notifyListeners();
  }

  String get displayName {
    final n = _prefs?.getString(_keyDisplayName);
    if (n != null && n.trim().isNotEmpty) return n.trim();
    return 'Player';
  }

  Future<void> setDisplayName(String name) async {
    await init();
    await _prefs!.setString(_keyDisplayName, name.trim());
    notifyListeners();
  }

  // —— Entitlements ——

  bool get removeAdsOwned => _prefs?.getBool(_keyRemoveAds) ?? false;

  Future<void> setRemoveAdsOwned(bool value) async {
    await init();
    await _prefs!.setBool(_keyRemoveAds, value);
    notifyListeners();
  }

  bool get themePackOwned => _prefs?.getBool(_keyThemePack) ?? false;

  Future<void> setThemePackOwned(bool value) async {
    await init();
    await _prefs!.setBool(_keyThemePack, value);
    notifyListeners();
  }

  /// Whether banners and interstitials run. Rewarded ads are always on offer:
  /// the player chooses to watch them, and Remove Ads never promised to take
  /// that choice away.
  bool get adsEnabled => !removeAdsOwned;

  int get bonusHints => _prefs?.getInt(_keyBonusHints) ?? 0;

  Future<void> addBonusHints(int count) async {
    await init();
    await _prefs!.setInt(_keyBonusHints, bonusHints + count);
    notifyListeners();
  }

  Future<bool> consumeBonusHint() async {
    await init();
    if (bonusHints <= 0) return false;
    await _prefs!.setInt(_keyBonusHints, bonusHints - 1);
    notifyListeners();
    return true;
  }

  /// Records that [purchaseId] has been paid out, and reports whether this
  /// is the first time. A store can deliver the same transaction twice — a
  /// purchase not yet finished comes back on the next launch — and a hint
  /// pack must not pay out twice for it.
  Future<bool> claimPurchase(String purchaseId) async {
    await init();
    final seen = _prefs!.getStringList(_keyGrantedPurchases) ?? const [];
    if (seen.contains(purchaseId)) return false;
    // A short memory is enough: a redelivery comes within days, not years.
    final kept = [...seen, purchaseId];
    await _prefs!.setStringList(
      _keyGrantedPurchases,
      kept.length > 50 ? kept.sublist(kept.length - 50) : kept,
    );
    return true;
  }

  /// True the first time it is called for [key] on this install.
  Future<bool> claimOnce(String key) async {
    await init();
    if (_prefs!.getBool('$_keyGrantedOnce$key') ?? false) return false;
    await _prefs!.setBool('$_keyGrantedOnce$key', true);
    return true;
  }

  // —— Theme and sound trials ——

  /// When the rewarded trial of [themeId] runs out, or null if there is none.
  DateTime? themeTrialUntil(String themeId) => _until(_keyThemeTrial, themeId);

  DateTime? soundTrialUntil(String styleId) => _until(_keySoundTrial, styleId);

  DateTime? _until(String key, String id) {
    final ms = _prefs?.getInt('$key$id');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  bool themeTrialActive(String themeId) => _ahead(themeTrialUntil(themeId));

  bool soundTrialActive(String styleId) => _ahead(soundTrialUntil(styleId));

  bool _ahead(DateTime? until) =>
      until != null && DateTime.now().isBefore(until);

  Future<void> startThemeTrial(String themeId, Duration length) =>
      _startTrial(_keyThemeTrial, themeId, length);

  Future<void> startSoundTrial(String styleId, Duration length) =>
      _startTrial(_keySoundTrial, styleId, length);

  Future<void> _startTrial(String key, String id, Duration length) async {
    await init();
    await _prefs!.setInt(
      '$key$id',
      DateTime.now().add(length).millisecondsSinceEpoch,
    );
    notifyListeners();
  }

  int get winsSinceInterstitial => _prefs?.getInt(_keyWinStreakAds) ?? 0;

  Future<void> bumpWinForAds() async {
    await init();
    await _prefs!.setInt(_keyWinStreakAds, winsSinceInterstitial + 1);
  }

  Future<void> resetWinsSinceInterstitial() async {
    await init();
    await _prefs!.setInt(_keyWinStreakAds, 0);
  }

  /// Interstitials shown over the life of the install.
  int get interstitialsSeen => _prefs?.getInt(_keyAdsSeen) ?? 0;

  Future<void> countInterstitial() async {
    await init();
    await _prefs!.setInt(_keyAdsSeen, interstitialsSeen + 1);
  }

  DateTime? get removeAdsOfferedAt {
    final ms = _prefs?.getInt(_keyOfferedAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setRemoveAdsOffered() async {
    await init();
    await _prefs!.setInt(_keyOfferedAt, clock().millisecondsSinceEpoch);
  }

  // —— Daily ——

  String get _todayKey => dayKey(clock());

  int? get dailyBestStars {
    if (_prefs?.getString(_keyDailyDate) != _todayKey) return null;
    return _prefs?.getInt(_keyBestDaily);
  }

  /// Saves a cleared daily board and pays for it. Returns the coins it earned:
  /// a day pays once, plus whatever a better replay adds.
  ///
  /// [date] is the day the board belongs to. One started before midnight and
  /// finished after it still counts for the day it was made for.
  Future<int> recordDaily(int stars, {String? date}) async {
    await init();
    final day = date ?? _todayKey;
    var before = 0;
    for (final r in dailyHistory) {
      if (r.date == day) before = r.stars;
    }
    if (day == _todayKey && stars > (dailyBestStars ?? 0)) {
      await _prefs!.setString(_keyDailyDate, day);
      await _prefs!.setInt(_keyBestDaily, stars);
    }
    await _upsertDailyHistory(day, max(stars, before));
    await _keepBestStreak();
    final coins = before == 0
        ? Rewards.forDaily(stars: stars, streak: dailyStreak)
        : 10 * max<int>(0, stars - before);
    await addCoins(coins);
    notifyListeners();
    return coins;
  }

  Future<void> _upsertDailyHistory(String date, int stars) async {
    final list = List<DailyRecord>.from(dailyHistory);
    final idx = list.indexWhere((e) => e.date == date);
    if (idx >= 0) {
      if (stars > list[idx].stars) {
        list[idx] = DailyRecord(date: date, stars: stars);
      }
    } else {
      list.add(DailyRecord(date: date, stars: stars));
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    // Also as far back as a streak can be counted.
    final trimmed = list.take(_historyDays).toList();
    final encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await _prefs!.setString(_keyDailyHistory, encoded);
  }

  static const _historyDays = 1000;

  String? _historyText;
  List<DailyRecord> _history = const [];

  /// Every daily board cleared, newest first.
  List<DailyRecord> get dailyHistory {
    final raw = _prefs?.getString(_keyDailyHistory);
    if (raw == null || raw.isEmpty) return const [];
    // Asked for several times in every build of Home, and rarely changed.
    if (raw == _historyText) return _history;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _history = List.unmodifiable([
        for (final e in list)
          DailyRecord.fromJson(Map<String, dynamic>.from(e as Map)),
      ]);
      _historyText = raw;
      return _history;
    } catch (_) {
      return const [];
    }
  }

  /// Days that were missed and then paid for. They hold a streak together
  /// without adding to it.
  Set<String> get savedDays =>
      {...?_prefs?.getStringList(_keySavedDays)};

  /// Cleared days in an unbroken run that ends on [day].
  int _streakUpTo(DateTime day) {
    final played = {for (final h in dailyHistory) h.date};
    final saved = savedDays;
    var streak = 0;
    for (var back = 0;; back++) {
      final key = dayKey(daysBefore(day, back));
      if (played.contains(key)) {
        streak++;
      } else if (!saved.contains(key)) {
        return streak;
      }
    }
  }

  int get dailyStreak {
    final now = clock();
    final today = _streakUpTo(now);
    // Today may still be open; that does not end a streak.
    return today > 0 ? today : _streakUpTo(daysBefore(now, 1));
  }

  /// The longest streak there has been. Installs from before this was kept
  /// have at least the one they are on.
  int get bestStreak =>
      max(_prefs?.getInt(_keyBestStreak) ?? 0, dailyStreak);

  Future<void> _keepBestStreak() => _prefs!.setInt(_keyBestStreak, bestStreak);

  /// How long the streak was that ended by missing yesterday, and only
  /// yesterday: what can still be saved today. 0 if there is nothing to save.
  int get lostStreak {
    final now = clock();
    final yesterday = dayKey(daysBefore(now, 1));
    if (savedDays.contains(yesterday) ||
        dailyHistory.any((h) => h.date == yesterday)) {
      return 0;
    }
    final lost = _streakUpTo(daysBefore(now, 2));
    return lost >= 2 ? lost : 0;
  }

  Future<void> saveStreak() async {
    await init();
    if (lostStreak == 0) return;
    final days = [
      ...?_prefs!.getStringList(_keySavedDays),
      dayKey(daysBefore(clock(), 1)),
    ];
    await _prefs!.setStringList(_keySavedDays, days);
    await _keepBestStreak();
    notifyListeners();
  }
}

typedef ProgressStore = AppStore;
