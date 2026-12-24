// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Clear the board. Order is everything.';

  @override
  String get statStars => 'stars';

  @override
  String get statStreak => 'streak';

  @override
  String get statCleared => 'cleared';

  @override
  String actionContinue(int level) {
    return 'Continue · $level';
  }

  @override
  String get actionStart => 'Start playing';

  @override
  String get navDaily => 'Daily';

  @override
  String navDailyBest(String stars) {
    return 'Daily · $stars';
  }

  @override
  String get navLevels => 'Levels';

  @override
  String get navThemes => 'Themes';

  @override
  String get navStreak => 'Streak';

  @override
  String get navHowTo => 'How to';

  @override
  String get tooltipShop => 'Shop';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get tooltipBack => 'Back';

  @override
  String get nav3d => '3D Blocks';

  @override
  String blocksWorld(int id) {
    return 'WORLD $id';
  }

  @override
  String get blocksResetView => 'Reset view';

  @override
  String get blocksTipTap => 'Tap a block. It flies the way its arrow points.';

  @override
  String get blocksTipTurn => 'Drag to turn the shape and look behind it.';

  @override
  String get blocksTipMarks =>
      'Dot: it comes out on this side. Cross: this is its back.';

  @override
  String get levelsTitle => 'Levels';

  @override
  String levelsStarsOf(int earned, int total) {
    return '$earned of $total';
  }

  @override
  String get gameTooltipUndo => 'Undo';

  @override
  String get gameTooltipHint => 'Hint';

  @override
  String get gameTooltipRestart => 'Restart board';

  @override
  String get gameTooltipShowGrid => 'Show grid';

  @override
  String get gameTooltipHideGrid => 'Hide grid';

  @override
  String gameLevelNumber(int id) {
    return 'LEVEL $id';
  }

  @override
  String get gameToday => 'TODAY';

  @override
  String get gameCleared => 'CLEARED';

  @override
  String get gameDailyClear => 'DAILY CLEAR';

  @override
  String gameLevelLabel(int id) {
    return 'Level $id';
  }

  @override
  String gameMissHint(int miss, int hint) {
    return '$miss miss · $hint hint';
  }

  @override
  String get gameReplay => 'Replay';

  @override
  String get gameNext => 'Next';

  @override
  String get gameDone => 'Done';

  @override
  String get gameOutOfHearts => 'OUT OF HEARTS';

  @override
  String gameArrowsCleared(int cleared, int total) {
    return '$cleared of $total arrows cleared';
  }

  @override
  String get gameOverTitle => 'Out of hearts';

  @override
  String get gameOverBody =>
      'The board resets. Watch a short ad for one more heart, or try again from the start.';

  @override
  String get gameExtraHeart => 'Extra heart';

  @override
  String get gameRetry => 'Retry';

  @override
  String get gameQuit => 'Quit';

  @override
  String get gameRestartTitle => 'Restart board?';

  @override
  String get gameRestartBody => 'Every arrow comes back and your hearts reset.';

  @override
  String get gameRestart => 'Restart';

  @override
  String get gameCancel => 'Cancel';

  @override
  String get gameLeaveTitle => 'Leave this board?';

  @override
  String get gameLeaveBody => 'It starts from the beginning next time.';

  @override
  String get gameKeepPlaying => 'Keep playing';

  @override
  String get gameLeave => 'Leave';

  @override
  String get gameNoAdReady => 'No ad ready — try again.';

  @override
  String get howToTitle => 'How to Play';

  @override
  String get howToStep1Title => 'Tap an arrow';

  @override
  String get howToStep1Body =>
      'It flies in the direction it points — up, down, left, or right.';

  @override
  String get howToStep2Title => 'Clear path = gone';

  @override
  String get howToStep2Body =>
      'If nothing sits on the straight path from its head to the edge, the whole arrow slides off — bends and all.';

  @override
  String get howToStep3Title => 'Bodies can bend';

  @override
  String get howToStep3Body =>
      'An arrow blocks every cell it covers, head to tail, and some bodies turn corners. Follow the whole shape before you tap.';

  @override
  String get howToStep4Title => 'Three hearts';

  @override
  String get howToStep4Body =>
      'A blocked tap costs a heart. Lose all three and the board resets — hearts left become your stars.';

  @override
  String get howToStep5Title => 'Clear them all';

  @override
  String get howToStep5Body =>
      'Empty the board to win. Tap the grid button to show cell lines, or Hint when you are stuck.';

  @override
  String get howToDone => 'Done';

  @override
  String get howToGotIt => 'Got it — Play';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsSoundSub => 'Clear, blocked, and win cues';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Tap and block feedback';

  @override
  String get settingsGrid => 'Cell grid';

  @override
  String get settingsGridSub => 'Show the grid behind the arrows';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsShop => 'Shop';

  @override
  String get settingsShopSub => 'Remove ads, theme pack, bonus hints';

  @override
  String get settingsThemes => 'Themes';

  @override
  String get settingsThemesSub => 'Ten palettes for the board';

  @override
  String get settingsPrivacy => 'Privacy options';

  @override
  String get settingsPrivacySub => 'Change your ad consent choices';

  @override
  String get settingsReset => 'Reset progress';

  @override
  String get settingsResetSub => 'Start over from the first board';

  @override
  String get settingsResetTitle => 'Reset progress?';

  @override
  String get settingsResetBody =>
      'Levels lock again and stars go back to zero. Purchases, themes, and your daily streak are kept.';

  @override
  String get settingsResetConfirm => 'Reset';

  @override
  String get settingsResetDone => 'Progress reset';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsStatStars => 'Stars';

  @override
  String get settingsStatCleared => 'Cleared';

  @override
  String get settingsStatReached => 'Reached';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsRate => 'Rate Arrows';

  @override
  String get settingsRateSub => 'Your review helps other players find the game';

  @override
  String get themesTitle => 'Themes';

  @override
  String get themesUnlockInShop => 'Unlock Theme Pack in Shop';

  @override
  String themesTrialTitle(String name) {
    return 'Try $name for a day';
  }

  @override
  String get themesTrialBody =>
      'Watch a short ad and play in this theme for the next 24 hours.';

  @override
  String get themesTrialWatch => 'Watch an ad';

  @override
  String themesUnlockAll(String price) {
    return 'Unlock all themes and sounds · $price';
  }

  @override
  String get themesLocked => 'Premium · Theme Pack';

  @override
  String themesTrialLeft(int hours) {
    return 'Trial · ${hours}h left';
  }

  @override
  String get themesActive => 'Active';

  @override
  String get themesPremium => 'Premium';

  @override
  String get themesFree => 'Free';

  @override
  String get themesPremiumPack => 'Premium · Theme Pack';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopRemoveAds => 'Remove Ads';

  @override
  String shopRemoveAdsBody(int hints) {
    return 'No banners or pop-up ads. Comes with $hints bonus hints.';
  }

  @override
  String get shopThemePack => 'Theme Pack';

  @override
  String get shopThemePackBody => 'Every theme and every sound style, forever.';

  @override
  String get shopBonusHint => 'Bonus Hint';

  @override
  String shopBonusHintWatch(int ready) {
    return 'Watch a short ad for a bonus hint ($ready ready).';
  }

  @override
  String get shopWatchAnAd => 'Watch an ad';

  @override
  String get shopNonConsumable => 'One-time purchase';

  @override
  String get shopOwned => 'Owned';

  @override
  String get shopBuy => 'Buy';

  @override
  String get shopWatch => 'Watch';

  @override
  String get shopRestore => 'Restore purchases';

  @override
  String get shopRestoreNote =>
      'Purchases are tied to your store account and can be restored on any device you sign in to.';

  @override
  String get shopHintAdded => 'Bonus hint added';

  @override
  String get shopAdNotReady => 'Ad not ready — try again in a moment.';

  @override
  String get shopBundle => 'Everything Pack';

  @override
  String shopBundleBody(int hints) {
    return 'No banners or pop-up ads, every theme and sound style, and $hints bonus hints.';
  }

  @override
  String get shopBestValue => 'Best value';

  @override
  String shopHintsHeader(int count) {
    return 'Hints · $count ready';
  }

  @override
  String shopHintPack(int count) {
    return '$count hints';
  }

  @override
  String get shopHintPackBody =>
      'For when a board has you stuck. Use them any time.';

  @override
  String get shopConsumable => 'Hint pack';

  @override
  String get hintOutTitle => 'Out of hints';

  @override
  String get hintOutBody =>
      'Your first hint on every board is free. Get more to keep going.';

  @override
  String get hintOutWatch => 'Watch an ad · +1 hint';

  @override
  String hintOutBuy(int count, String price) {
    return '$count hints · $price';
  }

  @override
  String get hintOutLater => 'Not now';

  @override
  String get dailyTitle => 'Daily';

  @override
  String dailyStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get dailyEmpty => 'Play today\'s board and it shows up here.';

  @override
  String get dailyPlayToday => 'Play today';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get updateTitle => 'A new version is here!';

  @override
  String get updateBody =>
      'Get the newest levels and fixes. Your progress, coins and streak stay with you.';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateReadyTitle => 'The update is ready';

  @override
  String get updateReadyBody =>
      'Restart the game to switch to the new version. It takes a few seconds.';

  @override
  String get updateRestart => 'Restart now';

  @override
  String get updateLater => 'Later';

  @override
  String coinsCount(int count) {
    return '$count coins';
  }

  @override
  String get collect => 'Collect';

  @override
  String get homeMissions => 'Today\'s missions';

  @override
  String get homeMissionsBonus => 'Finish all three for a bonus';

  @override
  String get homeMissionsDone => 'All done. New ones tomorrow.';

  @override
  String get homeDailyOpen => 'Today\'s board is waiting';

  @override
  String get homeDailyDone => 'Cleared today';

  @override
  String missionWins(int count) {
    return 'Clear $count boards';
  }

  @override
  String missionPieces(int count) {
    return 'Send off $count arrows or blocks';
  }

  @override
  String missionStreak(int count) {
    return 'Clear $count in a row, fast and without a miss';
  }

  @override
  String missionPerfect(int count) {
    return 'Win $count boards with 3 stars';
  }

  @override
  String missionNoHints(int count) {
    return 'Win $count boards without a hint';
  }

  @override
  String missionBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Win $count 3D levels',
      one: 'Win a 3D level',
    );
    return '$_temp0';
  }

  @override
  String get missionDaily => 'Clear today\'s daily board';

  @override
  String get giftTitle => 'Daily gift';

  @override
  String giftDay(int day) {
    return 'Day $day';
  }

  @override
  String get giftBody =>
      'A new one every day. Miss a day and it waits for you.';

  @override
  String get giftDouble => 'Double it';

  @override
  String get chestTitle => 'Star chest';

  @override
  String chestToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more stars to open it',
      one: '1 more star to open it',
    );
    return '$_temp0';
  }

  @override
  String get chestReady => 'Full! Tap to open it.';

  @override
  String get streakToday => 'Today is still open';

  @override
  String streakBest(int days) {
    return 'Best: $days';
  }

  @override
  String streakSaveTitle(int days) {
    return 'Save your $days-day streak';
  }

  @override
  String get streakSaveBody =>
      'You missed yesterday. Today you can still pick it up.';

  @override
  String get share => 'Share';

  @override
  String shareDaily(String date, String stars, String streak, String link) {
    return 'Arrows · daily board, $date\n$stars\n$streak\nCan you beat it? $link';
  }

  @override
  String shopCoinsHeader(int count) {
    return 'Coins · $count';
  }

  @override
  String get shopFreeCoins => 'Free coins';

  @override
  String shopFreeCoinsBody(int coins, int left) {
    return 'Watch a short ad for $coins coins ($left left today).';
  }

  @override
  String get shopFreeCoinsNone => 'That was all for today. More tomorrow.';

  @override
  String get shopHintForCoins => 'A hint for coins';

  @override
  String get shopHintForCoinsBody =>
      'Earn coins by clearing boards and missions, then swap them here.';

  @override
  String coinsMissing(int count) {
    return '$count more coins to go';
  }

  @override
  String themesBuyTitle(String name) {
    return 'Unlock $name?';
  }

  @override
  String get themesBuyBody => 'It is yours for good.';

  @override
  String get themesUnlock => 'Unlock';

  @override
  String get settingsReminder => 'Daily reminder';

  @override
  String settingsReminderOn(String time) {
    return 'At $time, on days you have not played';
  }

  @override
  String get settingsReminderOff => 'Off';

  @override
  String get reminderAskTitle => 'Keep your streak going?';

  @override
  String reminderAskBody(String time) {
    return 'One reminder a day at $time, and none on days you have already played. You can turn it off in Settings.';
  }

  @override
  String get reminderAskYes => 'Remind me';

  @override
  String get reminderRefused =>
      'Notifications are off for Arrows. You can allow them in your phone\'s settings.';

  @override
  String reminderStreakTitle(int days) {
    return 'Your $days-day streak ends tonight';
  }

  @override
  String get reminderStreakBody => 'Clear today\'s board to keep it.';

  @override
  String get reminderBoardTitle => 'Today\'s board is ready';

  @override
  String get reminderBoardBody => 'Can you clear it with all three hearts?';

  @override
  String get reminderGiftTitle => 'Your daily gift is waiting';

  @override
  String get reminderGiftBody => 'Open Arrows to collect it.';

  @override
  String get offerTitle => 'Play without interruptions';

  @override
  String offerBuy(String price) {
    return 'Remove ads · $price';
  }

  @override
  String get levelsMore => 'More open up as you clear levels';

  @override
  String get settingsAboutBody =>
      'ARROWS is a path-order puzzle. An arrow leaves the board only when nothing stands in its way, and it blocks along its whole body, not just its head. A blocked tap costs a heart, so read the board before you commit.';

  @override
  String get settingsSounds => 'Sound style';

  @override
  String soundsListen(String name) {
    return 'Listen to $name';
  }

  @override
  String get soundsTrialBody =>
      'Watch a short ad and play with this sound for the next 24 hours.';

  @override
  String get moreAppsTitle => 'More apps from us';

  @override
  String get moreAppsBody =>
      'Games and learning apps made by the Tiny Genius team.';

  @override
  String get moreAppsSee => 'See our apps';

  @override
  String get moreAppsOurs => 'Our apps';

  @override
  String get moreAppsGet => 'Get';

  @override
  String get moreAppsNew => 'New';

  @override
  String get moreAppsKids => 'For kids';
}
