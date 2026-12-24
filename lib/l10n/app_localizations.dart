import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('hi'),
    Locale('id'),
    Locale('pt'),
  ];

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Clear the board. Order is everything.'**
  String get appTagline;

  /// No description provided for @statStars.
  ///
  /// In en, this message translates to:
  /// **'stars'**
  String get statStars;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'streak'**
  String get statStreak;

  /// No description provided for @statCleared.
  ///
  /// In en, this message translates to:
  /// **'cleared'**
  String get statCleared;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue · {level}'**
  String actionContinue(int level);

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get actionStart;

  /// No description provided for @navDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get navDaily;

  /// No description provided for @navDailyBest.
  ///
  /// In en, this message translates to:
  /// **'Daily · {stars}'**
  String navDailyBest(String stars);

  /// No description provided for @navLevels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get navLevels;

  /// No description provided for @navThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get navThemes;

  /// No description provided for @navStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get navStreak;

  /// No description provided for @navHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to'**
  String get navHowTo;

  /// No description provided for @tooltipShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tooltipShop;

  /// No description provided for @tooltipSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tooltipSettings;

  /// No description provided for @tooltipBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tooltipBack;

  /// No description provided for @nav3d.
  ///
  /// In en, this message translates to:
  /// **'3D Blocks'**
  String get nav3d;

  /// No description provided for @blocksWorld.
  ///
  /// In en, this message translates to:
  /// **'WORLD {id}'**
  String blocksWorld(int id);

  /// No description provided for @blocksResetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get blocksResetView;

  /// No description provided for @blocksTipTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a block. It flies the way its arrow points.'**
  String get blocksTipTap;

  /// No description provided for @blocksTipTurn.
  ///
  /// In en, this message translates to:
  /// **'Drag to turn the shape and look behind it.'**
  String get blocksTipTurn;

  /// No description provided for @blocksTipMarks.
  ///
  /// In en, this message translates to:
  /// **'Dot: it comes out on this side. Cross: this is its back.'**
  String get blocksTipMarks;

  /// No description provided for @levelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levelsTitle;

  /// No description provided for @levelsStarsOf.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total}'**
  String levelsStarsOf(int earned, int total);

  /// No description provided for @gameTooltipUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get gameTooltipUndo;

  /// No description provided for @gameTooltipHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get gameTooltipHint;

  /// No description provided for @gameTooltipRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart board'**
  String get gameTooltipRestart;

  /// No description provided for @gameTooltipShowGrid.
  ///
  /// In en, this message translates to:
  /// **'Show grid'**
  String get gameTooltipShowGrid;

  /// No description provided for @gameTooltipHideGrid.
  ///
  /// In en, this message translates to:
  /// **'Hide grid'**
  String get gameTooltipHideGrid;

  /// No description provided for @gameLevelNumber.
  ///
  /// In en, this message translates to:
  /// **'LEVEL {id}'**
  String gameLevelNumber(int id);

  /// No description provided for @gameToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get gameToday;

  /// No description provided for @gameCleared.
  ///
  /// In en, this message translates to:
  /// **'CLEARED'**
  String get gameCleared;

  /// No description provided for @gameDailyClear.
  ///
  /// In en, this message translates to:
  /// **'DAILY CLEAR'**
  String get gameDailyClear;

  /// No description provided for @gameLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {id}'**
  String gameLevelLabel(int id);

  /// No description provided for @gameMissHint.
  ///
  /// In en, this message translates to:
  /// **'{miss} miss · {hint} hint'**
  String gameMissHint(int miss, int hint);

  /// No description provided for @gameReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get gameReplay;

  /// No description provided for @gameNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get gameNext;

  /// No description provided for @gameDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get gameDone;

  /// No description provided for @gameOutOfHearts.
  ///
  /// In en, this message translates to:
  /// **'OUT OF HEARTS'**
  String get gameOutOfHearts;

  /// No description provided for @gameArrowsCleared.
  ///
  /// In en, this message translates to:
  /// **'{cleared} of {total} arrows cleared'**
  String gameArrowsCleared(int cleared, int total);

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of hearts'**
  String get gameOverTitle;

  /// No description provided for @gameOverBody.
  ///
  /// In en, this message translates to:
  /// **'The board resets. Watch a short ad for one more heart, or try again from the start.'**
  String get gameOverBody;

  /// No description provided for @gameExtraHeart.
  ///
  /// In en, this message translates to:
  /// **'Extra heart'**
  String get gameExtraHeart;

  /// No description provided for @gameRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get gameRetry;

  /// No description provided for @gameQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get gameQuit;

  /// No description provided for @gameRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart board?'**
  String get gameRestartTitle;

  /// No description provided for @gameRestartBody.
  ///
  /// In en, this message translates to:
  /// **'Every arrow comes back and your hearts reset.'**
  String get gameRestartBody;

  /// No description provided for @gameRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get gameRestart;

  /// No description provided for @gameCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gameCancel;

  /// No description provided for @gameLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this board?'**
  String get gameLeaveTitle;

  /// No description provided for @gameLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'It starts from the beginning next time.'**
  String get gameLeaveBody;

  /// No description provided for @gameKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get gameKeepPlaying;

  /// No description provided for @gameLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get gameLeave;

  /// No description provided for @gameNoAdReady.
  ///
  /// In en, this message translates to:
  /// **'No ad ready — try again.'**
  String get gameNoAdReady;

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToTitle;

  /// No description provided for @howToStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Tap an arrow'**
  String get howToStep1Title;

  /// No description provided for @howToStep1Body.
  ///
  /// In en, this message translates to:
  /// **'It flies in the direction it points — up, down, left, or right.'**
  String get howToStep1Body;

  /// No description provided for @howToStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Clear path = gone'**
  String get howToStep2Title;

  /// No description provided for @howToStep2Body.
  ///
  /// In en, this message translates to:
  /// **'If nothing sits on the straight path from its head to the edge, the whole arrow slides off — bends and all.'**
  String get howToStep2Body;

  /// No description provided for @howToStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Bodies can bend'**
  String get howToStep3Title;

  /// No description provided for @howToStep3Body.
  ///
  /// In en, this message translates to:
  /// **'An arrow blocks every cell it covers, head to tail, and some bodies turn corners. Follow the whole shape before you tap.'**
  String get howToStep3Body;

  /// No description provided for @howToStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Three hearts'**
  String get howToStep4Title;

  /// No description provided for @howToStep4Body.
  ///
  /// In en, this message translates to:
  /// **'A blocked tap costs a heart. Lose all three and the board resets — hearts left become your stars.'**
  String get howToStep4Body;

  /// No description provided for @howToStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Clear them all'**
  String get howToStep5Title;

  /// No description provided for @howToStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Empty the board to win. Tap the grid button to show cell lines, or Hint when you are stuck.'**
  String get howToStep5Body;

  /// No description provided for @howToDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get howToDone;

  /// No description provided for @howToGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it — Play'**
  String get howToGotIt;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsSoundSub.
  ///
  /// In en, this message translates to:
  /// **'Clear, blocked, and win cues'**
  String get settingsSoundSub;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsSub.
  ///
  /// In en, this message translates to:
  /// **'Tap and block feedback'**
  String get settingsHapticsSub;

  /// No description provided for @settingsGrid.
  ///
  /// In en, this message translates to:
  /// **'Cell grid'**
  String get settingsGrid;

  /// No description provided for @settingsGridSub.
  ///
  /// In en, this message translates to:
  /// **'Show the grid behind the arrows'**
  String get settingsGridSub;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get settingsShop;

  /// No description provided for @settingsShopSub.
  ///
  /// In en, this message translates to:
  /// **'Remove ads, theme pack, bonus hints'**
  String get settingsShopSub;

  /// No description provided for @settingsThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get settingsThemes;

  /// No description provided for @settingsThemesSub.
  ///
  /// In en, this message translates to:
  /// **'Ten palettes for the board'**
  String get settingsThemesSub;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy options'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Change your ad consent choices'**
  String get settingsPrivacySub;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsReset;

  /// No description provided for @settingsResetSub.
  ///
  /// In en, this message translates to:
  /// **'Start over from the first board'**
  String get settingsResetSub;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset progress?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetBody.
  ///
  /// In en, this message translates to:
  /// **'Levels lock again and stars go back to zero. Purchases, themes, and your daily streak are kept.'**
  String get settingsResetBody;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Progress reset'**
  String get settingsResetDone;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsStatStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get settingsStatStars;

  /// No description provided for @settingsStatCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get settingsStatCleared;

  /// No description provided for @settingsStatReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get settingsStatReached;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsRate.
  ///
  /// In en, this message translates to:
  /// **'Rate Arrows'**
  String get settingsRate;

  /// No description provided for @settingsRateSub.
  ///
  /// In en, this message translates to:
  /// **'Your review helps other players find the game'**
  String get settingsRateSub;

  /// No description provided for @themesTitle.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themesTitle;

  /// No description provided for @themesUnlockInShop.
  ///
  /// In en, this message translates to:
  /// **'Unlock Theme Pack in Shop'**
  String get themesUnlockInShop;

  /// No description provided for @themesTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Try {name} for a day'**
  String themesTrialTitle(String name);

  /// No description provided for @themesTrialBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad and play in this theme for the next 24 hours.'**
  String get themesTrialBody;

  /// No description provided for @themesTrialWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get themesTrialWatch;

  /// No description provided for @themesUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Unlock all themes and sounds · {price}'**
  String themesUnlockAll(String price);

  /// No description provided for @themesLocked.
  ///
  /// In en, this message translates to:
  /// **'Premium · Theme Pack'**
  String get themesLocked;

  /// No description provided for @themesTrialLeft.
  ///
  /// In en, this message translates to:
  /// **'Trial · {hours}h left'**
  String themesTrialLeft(int hours);

  /// No description provided for @themesActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get themesActive;

  /// No description provided for @themesPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get themesPremium;

  /// No description provided for @themesFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get themesFree;

  /// No description provided for @themesPremiumPack.
  ///
  /// In en, this message translates to:
  /// **'Premium · Theme Pack'**
  String get themesPremiumPack;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @shopRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get shopRemoveAds;

  /// No description provided for @shopRemoveAdsBody.
  ///
  /// In en, this message translates to:
  /// **'No banners or pop-up ads. Comes with {hints} bonus hints.'**
  String shopRemoveAdsBody(int hints);

  /// No description provided for @shopThemePack.
  ///
  /// In en, this message translates to:
  /// **'Theme Pack'**
  String get shopThemePack;

  /// No description provided for @shopThemePackBody.
  ///
  /// In en, this message translates to:
  /// **'Every theme and every sound style, forever.'**
  String get shopThemePackBody;

  /// No description provided for @shopBonusHint.
  ///
  /// In en, this message translates to:
  /// **'Bonus Hint'**
  String get shopBonusHint;

  /// No description provided for @shopBonusHintWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad for a bonus hint ({ready} ready).'**
  String shopBonusHintWatch(int ready);

  /// No description provided for @shopWatchAnAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get shopWatchAnAd;

  /// No description provided for @shopNonConsumable.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get shopNonConsumable;

  /// No description provided for @shopOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopOwned;

  /// No description provided for @shopBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopBuy;

  /// No description provided for @shopWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get shopWatch;

  /// No description provided for @shopRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get shopRestore;

  /// No description provided for @shopRestoreNote.
  ///
  /// In en, this message translates to:
  /// **'Purchases are tied to your store account and can be restored on any device you sign in to.'**
  String get shopRestoreNote;

  /// No description provided for @shopHintAdded.
  ///
  /// In en, this message translates to:
  /// **'Bonus hint added'**
  String get shopHintAdded;

  /// No description provided for @shopAdNotReady.
  ///
  /// In en, this message translates to:
  /// **'Ad not ready — try again in a moment.'**
  String get shopAdNotReady;

  /// No description provided for @shopBundle.
  ///
  /// In en, this message translates to:
  /// **'Everything Pack'**
  String get shopBundle;

  /// No description provided for @shopBundleBody.
  ///
  /// In en, this message translates to:
  /// **'No banners or pop-up ads, every theme and sound style, and {hints} bonus hints.'**
  String shopBundleBody(int hints);

  /// No description provided for @shopBestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get shopBestValue;

  /// No description provided for @shopHintsHeader.
  ///
  /// In en, this message translates to:
  /// **'Hints · {count} ready'**
  String shopHintsHeader(int count);

  /// No description provided for @shopHintPack.
  ///
  /// In en, this message translates to:
  /// **'{count} hints'**
  String shopHintPack(int count);

  /// No description provided for @shopHintPackBody.
  ///
  /// In en, this message translates to:
  /// **'For when a board has you stuck. Use them any time.'**
  String get shopHintPackBody;

  /// No description provided for @shopConsumable.
  ///
  /// In en, this message translates to:
  /// **'Hint pack'**
  String get shopConsumable;

  /// No description provided for @hintOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of hints'**
  String get hintOutTitle;

  /// No description provided for @hintOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your first hint on every board is free. Get more to keep going.'**
  String get hintOutBody;

  /// No description provided for @hintOutWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad · +1 hint'**
  String get hintOutWatch;

  /// No description provided for @hintOutBuy.
  ///
  /// In en, this message translates to:
  /// **'{count} hints · {price}'**
  String hintOutBuy(int count, String price);

  /// No description provided for @hintOutLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get hintOutLater;

  /// No description provided for @dailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dailyTitle;

  /// No description provided for @dailyStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day streak} other{{days} day streak}}'**
  String dailyStreakDays(int days);

  /// No description provided for @dailyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s board and it shows up here.'**
  String get dailyEmpty;

  /// No description provided for @dailyPlayToday.
  ///
  /// In en, this message translates to:
  /// **'Play today'**
  String get dailyPlayToday;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is here!'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'Get the newest levels and fixes. Your progress, coins and streak stay with you.'**
  String get updateBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'The update is ready'**
  String get updateReadyTitle;

  /// No description provided for @updateReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Restart the game to switch to the new version. It takes a few seconds.'**
  String get updateReadyBody;

  /// No description provided for @updateRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart now'**
  String get updateRestart;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @coinsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String coinsCount(int count);

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// No description provided for @homeMissions.
  ///
  /// In en, this message translates to:
  /// **'Today\'s missions'**
  String get homeMissions;

  /// No description provided for @homeMissionsBonus.
  ///
  /// In en, this message translates to:
  /// **'Finish all three for a bonus'**
  String get homeMissionsBonus;

  /// No description provided for @homeMissionsDone.
  ///
  /// In en, this message translates to:
  /// **'All done. New ones tomorrow.'**
  String get homeMissionsDone;

  /// No description provided for @homeDailyOpen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s board is waiting'**
  String get homeDailyOpen;

  /// No description provided for @homeDailyDone.
  ///
  /// In en, this message translates to:
  /// **'Cleared today'**
  String get homeDailyDone;

  /// No description provided for @missionWins.
  ///
  /// In en, this message translates to:
  /// **'Clear {count} boards'**
  String missionWins(int count);

  /// No description provided for @missionPieces.
  ///
  /// In en, this message translates to:
  /// **'Send off {count} arrows or blocks'**
  String missionPieces(int count);

  /// No description provided for @missionStreak.
  ///
  /// In en, this message translates to:
  /// **'Clear {count} in a row, fast and without a miss'**
  String missionStreak(int count);

  /// No description provided for @missionPerfect.
  ///
  /// In en, this message translates to:
  /// **'Win {count} boards with 3 stars'**
  String missionPerfect(int count);

  /// No description provided for @missionNoHints.
  ///
  /// In en, this message translates to:
  /// **'Win {count} boards without a hint'**
  String missionNoHints(int count);

  /// No description provided for @missionBlocks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Win a 3D level} other{Win {count} 3D levels}}'**
  String missionBlocks(int count);

  /// No description provided for @missionDaily.
  ///
  /// In en, this message translates to:
  /// **'Clear today\'s daily board'**
  String get missionDaily;

  /// No description provided for @giftTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily gift'**
  String get giftTitle;

  /// No description provided for @giftDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String giftDay(int day);

  /// No description provided for @giftBody.
  ///
  /// In en, this message translates to:
  /// **'A new one every day. Miss a day and it waits for you.'**
  String get giftBody;

  /// No description provided for @giftDouble.
  ///
  /// In en, this message translates to:
  /// **'Double it'**
  String get giftDouble;

  /// No description provided for @chestTitle.
  ///
  /// In en, this message translates to:
  /// **'Star chest'**
  String get chestTitle;

  /// No description provided for @chestToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more star to open it} other{{count} more stars to open it}}'**
  String chestToGo(int count);

  /// No description provided for @chestReady.
  ///
  /// In en, this message translates to:
  /// **'Full! Tap to open it.'**
  String get chestReady;

  /// No description provided for @streakToday.
  ///
  /// In en, this message translates to:
  /// **'Today is still open'**
  String get streakToday;

  /// No description provided for @streakBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {days}'**
  String streakBest(int days);

  /// No description provided for @streakSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your {days}-day streak'**
  String streakSaveTitle(int days);

  /// No description provided for @streakSaveBody.
  ///
  /// In en, this message translates to:
  /// **'You missed yesterday. Today you can still pick it up.'**
  String get streakSaveBody;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareDaily.
  ///
  /// In en, this message translates to:
  /// **'Arrows · daily board, {date}\n{stars}\n{streak}\nCan you beat it? {link}'**
  String shareDaily(String date, String stars, String streak, String link);

  /// No description provided for @shopCoinsHeader.
  ///
  /// In en, this message translates to:
  /// **'Coins · {count}'**
  String shopCoinsHeader(int count);

  /// No description provided for @shopFreeCoins.
  ///
  /// In en, this message translates to:
  /// **'Free coins'**
  String get shopFreeCoins;

  /// No description provided for @shopFreeCoinsBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad for {coins} coins ({left} left today).'**
  String shopFreeCoinsBody(int coins, int left);

  /// No description provided for @shopFreeCoinsNone.
  ///
  /// In en, this message translates to:
  /// **'That was all for today. More tomorrow.'**
  String get shopFreeCoinsNone;

  /// No description provided for @shopHintForCoins.
  ///
  /// In en, this message translates to:
  /// **'A hint for coins'**
  String get shopHintForCoins;

  /// No description provided for @shopHintForCoinsBody.
  ///
  /// In en, this message translates to:
  /// **'Earn coins by clearing boards and missions, then swap them here.'**
  String get shopHintForCoinsBody;

  /// No description provided for @coinsMissing.
  ///
  /// In en, this message translates to:
  /// **'{count} more coins to go'**
  String coinsMissing(int count);

  /// No description provided for @themesBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}?'**
  String themesBuyTitle(String name);

  /// No description provided for @themesBuyBody.
  ///
  /// In en, this message translates to:
  /// **'It is yours for good.'**
  String get themesBuyBody;

  /// No description provided for @themesUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get themesUnlock;

  /// No description provided for @settingsReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsReminder;

  /// No description provided for @settingsReminderOn.
  ///
  /// In en, this message translates to:
  /// **'At {time}, on days you have not played'**
  String settingsReminderOn(String time);

  /// No description provided for @settingsReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsReminderOff;

  /// No description provided for @reminderAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak going?'**
  String get reminderAskTitle;

  /// No description provided for @reminderAskBody.
  ///
  /// In en, this message translates to:
  /// **'One reminder a day at {time}, and none on days you have already played. You can turn it off in Settings.'**
  String reminderAskBody(String time);

  /// No description provided for @reminderAskYes.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderAskYes;

  /// No description provided for @reminderRefused.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Arrows. You can allow them in your phone\'s settings.'**
  String get reminderRefused;

  /// No description provided for @reminderStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {days}-day streak ends tonight'**
  String reminderStreakTitle(int days);

  /// No description provided for @reminderStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Clear today\'s board to keep it.'**
  String get reminderStreakBody;

  /// No description provided for @reminderBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s board is ready'**
  String get reminderBoardTitle;

  /// No description provided for @reminderBoardBody.
  ///
  /// In en, this message translates to:
  /// **'Can you clear it with all three hearts?'**
  String get reminderBoardBody;

  /// No description provided for @reminderGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily gift is waiting'**
  String get reminderGiftTitle;

  /// No description provided for @reminderGiftBody.
  ///
  /// In en, this message translates to:
  /// **'Open Arrows to collect it.'**
  String get reminderGiftBody;

  /// No description provided for @offerTitle.
  ///
  /// In en, this message translates to:
  /// **'Play without interruptions'**
  String get offerTitle;

  /// No description provided for @offerBuy.
  ///
  /// In en, this message translates to:
  /// **'Remove ads · {price}'**
  String offerBuy(String price);

  /// No description provided for @levelsMore.
  ///
  /// In en, this message translates to:
  /// **'More open up as you clear levels'**
  String get levelsMore;

  /// No description provided for @settingsAboutBody.
  ///
  /// In en, this message translates to:
  /// **'ARROWS is a path-order puzzle. An arrow leaves the board only when nothing stands in its way, and it blocks along its whole body, not just its head. A blocked tap costs a heart, so read the board before you commit.'**
  String get settingsAboutBody;

  /// No description provided for @settingsSounds.
  ///
  /// In en, this message translates to:
  /// **'Sound style'**
  String get settingsSounds;

  /// No description provided for @soundsListen.
  ///
  /// In en, this message translates to:
  /// **'Listen to {name}'**
  String soundsListen(String name);

  /// No description provided for @soundsTrialBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad and play with this sound for the next 24 hours.'**
  String get soundsTrialBody;

  /// No description provided for @moreAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'More apps from us'**
  String get moreAppsTitle;

  /// No description provided for @moreAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Games and learning apps made by the Tiny Genius team.'**
  String get moreAppsBody;

  /// No description provided for @moreAppsSee.
  ///
  /// In en, this message translates to:
  /// **'See our apps'**
  String get moreAppsSee;

  /// No description provided for @moreAppsOurs.
  ///
  /// In en, this message translates to:
  /// **'Our apps'**
  String get moreAppsOurs;

  /// No description provided for @moreAppsGet.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get moreAppsGet;

  /// No description provided for @moreAppsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get moreAppsNew;

  /// No description provided for @moreAppsKids.
  ///
  /// In en, this message translates to:
  /// **'For kids'**
  String get moreAppsKids;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'hi', 'id', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
