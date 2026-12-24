// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTagline => 'बोर्ड खाली करो। क्रम ही सब कुछ है।';

  @override
  String get statStars => 'सितारे';

  @override
  String get statStreak => 'लगातार';

  @override
  String get statCleared => 'पूरे';

  @override
  String actionContinue(int level) {
    return 'जारी रखें · $level';
  }

  @override
  String get actionStart => 'खेलना शुरू करें';

  @override
  String get navDaily => 'डेली';

  @override
  String navDailyBest(String stars) {
    return 'डेली · $stars';
  }

  @override
  String get navLevels => 'लेवल';

  @override
  String get navThemes => 'थीम';

  @override
  String get navStreak => 'स्ट्रीक';

  @override
  String get navHowTo => 'कैसे खेलें';

  @override
  String get tooltipShop => 'शॉप';

  @override
  String get tooltipSettings => 'सेटिंग्स';

  @override
  String get tooltipBack => 'वापस';

  @override
  String get nav3d => '3D ब्लॉक';

  @override
  String blocksWorld(int id) {
    return 'दुनिया $id';
  }

  @override
  String get blocksResetView => 'सीधा करें';

  @override
  String get blocksTipTap =>
      'ब्लॉक पर टैप करें। वह अपने तीर की दिशा में उड़ जाएगा।';

  @override
  String get blocksTipTurn => 'घुमाने के लिए उँगली खिसकाएँ और पीछे भी देखें।';

  @override
  String get blocksTipMarks =>
      'बिंदु: ब्लॉक इसी तरफ़ से निकलेगा। क्रॉस: यह उसका पिछला हिस्सा है।';

  @override
  String get levelsTitle => 'लेवल';

  @override
  String levelsStarsOf(int earned, int total) {
    return '$total में से $earned';
  }

  @override
  String get gameTooltipUndo => 'पिछली चाल';

  @override
  String get gameTooltipHint => 'संकेत';

  @override
  String get gameTooltipRestart => 'बोर्ड दोबारा';

  @override
  String get gameTooltipShowGrid => 'ग्रिड दिखाएँ';

  @override
  String get gameTooltipHideGrid => 'ग्रिड छिपाएँ';

  @override
  String gameLevelNumber(int id) {
    return 'लेवल $id';
  }

  @override
  String get gameToday => 'आज';

  @override
  String get gameCleared => 'पूरा हुआ';

  @override
  String get gameDailyClear => 'डेली पूरा';

  @override
  String gameLevelLabel(int id) {
    return 'लेवल $id';
  }

  @override
  String gameMissHint(int miss, int hint) {
    return '$miss चूक · $hint संकेत';
  }

  @override
  String get gameReplay => 'फिर से';

  @override
  String get gameNext => 'अगला';

  @override
  String get gameDone => 'हो गया';

  @override
  String get gameOutOfHearts => 'दिल खत्म';

  @override
  String gameArrowsCleared(int cleared, int total) {
    return '$total में से $cleared तीर हटे';
  }

  @override
  String get gameOverTitle => 'दिल खत्म';

  @override
  String get gameOverBody =>
      'बोर्ड रीसेट हो जाएगा। एक और दिल के लिए छोटा विज्ञापन देखें, या शुरू से कोशिश करें।';

  @override
  String get gameExtraHeart => 'एक और दिल';

  @override
  String get gameRetry => 'फिर कोशिश';

  @override
  String get gameQuit => 'बाहर';

  @override
  String get gameRestartTitle => 'बोर्ड दोबारा शुरू करें?';

  @override
  String get gameRestartBody =>
      'हर तीर वापस आ जाएगा और आपके दिल रीसेट हो जाएँगे।';

  @override
  String get gameRestart => 'दोबारा';

  @override
  String get gameCancel => 'रहने दें';

  @override
  String get gameLeaveTitle => 'यह बोर्ड छोड़ दें?';

  @override
  String get gameLeaveBody => 'अगली बार यह शुरू से चालू होगा।';

  @override
  String get gameKeepPlaying => 'खेलते रहें';

  @override
  String get gameLeave => 'छोड़ें';

  @override
  String get gameNoAdReady => 'कोई विज्ञापन तैयार नहीं — फिर कोशिश करें।';

  @override
  String get howToTitle => 'कैसे खेलें';

  @override
  String get howToStep1Title => 'तीर पर टैप करें';

  @override
  String get howToStep1Body =>
      'वह जिस दिशा में इशारा करता है उधर उड़ जाता है — ऊपर, नीचे, बाएँ या दाएँ।';

  @override
  String get howToStep2Title => 'रास्ता खाली = तीर गया';

  @override
  String get howToStep2Body =>
      'अगर उसके सिरे से किनारे तक सीधा रास्ता खाली है, तो पूरा तीर बाहर निकल जाता है — मोड़ों के साथ भी।';

  @override
  String get howToStep3Title => 'तीर मुड़ भी सकते हैं';

  @override
  String get howToStep3Body =>
      'तीर अपनी पूरी लंबाई की हर सेल रोकता है, सिरे से पूँछ तक, और कुछ तीर कोने पर मुड़ते हैं। टैप करने से पहले पूरी शक्ल देखें।';

  @override
  String get howToStep4Title => 'तीन दिल';

  @override
  String get howToStep4Body =>
      'रुका हुआ टैप एक दिल ले जाता है। तीनों गए तो बोर्ड रीसेट — और बचे हुए दिल ही आपके सितारे बनते हैं।';

  @override
  String get howToStep5Title => 'सारे हटा दें';

  @override
  String get howToStep5Body =>
      'बोर्ड खाली करके जीतें। सेल की लाइनें देखने के लिए ग्रिड बटन दबाएँ, और अटक जाएँ तो संकेत लें।';

  @override
  String get howToDone => 'हो गया';

  @override
  String get howToGotIt => 'समझ गया — खेलें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsSound => 'आवाज़';

  @override
  String get settingsSoundSub => 'तीर हटने, रुकने और जीतने की आवाज़';

  @override
  String get settingsHaptics => 'कंपन';

  @override
  String get settingsHapticsSub => 'टैप और रुकावट पर हल्का कंपन';

  @override
  String get settingsGrid => 'सेल ग्रिड';

  @override
  String get settingsGridSub => 'तीरों के पीछे ग्रिड दिखाएँ';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsShop => 'शॉप';

  @override
  String get settingsShopSub => 'विज्ञापन हटाएँ, थीम पैक, बोनस संकेत';

  @override
  String get settingsThemes => 'थीम';

  @override
  String get settingsThemesSub => 'बोर्ड के लिए दस रंग';

  @override
  String get settingsPrivacy => 'प्राइवेसी विकल्प';

  @override
  String get settingsPrivacySub => 'विज्ञापन की सहमति बदलें';

  @override
  String get settingsReset => 'प्रगति रीसेट करें';

  @override
  String get settingsResetSub => 'पहले बोर्ड से दोबारा शुरू करें';

  @override
  String get settingsResetTitle => 'प्रगति रीसेट करें?';

  @override
  String get settingsResetBody =>
      'लेवल फिर से लॉक हो जाएँगे और सितारे शून्य हो जाएँगे। खरीदारी, थीम और आपकी डेली स्ट्रीक बनी रहेगी।';

  @override
  String get settingsResetConfirm => 'रीसेट';

  @override
  String get settingsResetDone => 'प्रगति रीसेट हो गई';

  @override
  String get settingsCancel => 'रहने दें';

  @override
  String get settingsStatStars => 'सितारे';

  @override
  String get settingsStatCleared => 'पूरे';

  @override
  String get settingsStatReached => 'पहुँचे';

  @override
  String get settingsAbout => 'ऐप के बारे में';

  @override
  String get settingsRate => 'Arrows को रेटिंग दें';

  @override
  String get settingsRateSub =>
      'आपके रिव्यू से और खिलाड़ी इस गेम को ढूंढ पाते हैं';

  @override
  String get themesTitle => 'थीम';

  @override
  String get themesUnlockInShop => 'शॉप में थीम पैक अनलॉक करें';

  @override
  String themesTrialTitle(String name) {
    return '$name को एक दिन आज़माएँ';
  }

  @override
  String get themesTrialBody =>
      'एक छोटा विज्ञापन देखें और अगले 24 घंटे इस थीम में खेलें।';

  @override
  String get themesTrialWatch => 'विज्ञापन देखें';

  @override
  String themesUnlockAll(String price) {
    return 'सारी थीम और साउंड अनलॉक करें · $price';
  }

  @override
  String get themesLocked => 'प्रीमियम · थीम पैक';

  @override
  String themesTrialLeft(int hours) {
    return 'ट्रायल · $hours घंटे बाकी';
  }

  @override
  String get themesActive => 'चालू';

  @override
  String get themesPremium => 'प्रीमियम';

  @override
  String get themesFree => 'मुफ़्त';

  @override
  String get themesPremiumPack => 'प्रीमियम · थीम पैक';

  @override
  String get shopTitle => 'शॉप';

  @override
  String get shopRemoveAds => 'विज्ञापन हटाएँ';

  @override
  String shopRemoveAdsBody(int hints) {
    return 'कोई बैनर या पॉप-अप विज्ञापन नहीं। साथ में $hints बोनस संकेत।';
  }

  @override
  String get shopThemePack => 'थीम पैक';

  @override
  String get shopThemePackBody => 'हर थीम और हर साउंड स्टाइल, हमेशा के लिए।';

  @override
  String get shopBonusHint => 'बोनस संकेत';

  @override
  String shopBonusHintWatch(int ready) {
    return 'एक बोनस संकेत के लिए छोटा विज्ञापन देखें ($ready तैयार)।';
  }

  @override
  String get shopWatchAnAd => 'विज्ञापन देखें';

  @override
  String get shopNonConsumable => 'एक बार की खरीद';

  @override
  String get shopOwned => 'ले चुके हैं';

  @override
  String get shopBuy => 'खरीदें';

  @override
  String get shopWatch => 'देखें';

  @override
  String get shopRestore => 'खरीदारी वापस लाएँ';

  @override
  String get shopRestoreNote =>
      'खरीदारी आपके स्टोर खाते से जुड़ी होती है और जिस भी डिवाइस पर आप साइन इन करें वहाँ वापस लाई जा सकती है।';

  @override
  String get shopHintAdded => 'बोनस संकेत जुड़ गया';

  @override
  String get shopAdNotReady =>
      'विज्ञापन तैयार नहीं — थोड़ी देर में कोशिश करें।';

  @override
  String get shopBundle => 'संपूर्ण पैक';

  @override
  String shopBundleBody(int hints) {
    return 'कोई बैनर या पॉप-अप विज्ञापन नहीं, सारी थीम और साउंड स्टाइल, और $hints बोनस संकेत।';
  }

  @override
  String get shopBestValue => 'सबसे फ़ायदेमंद';

  @override
  String shopHintsHeader(int count) {
    return 'संकेत · $count तैयार';
  }

  @override
  String shopHintPack(int count) {
    return '$count संकेत';
  }

  @override
  String get shopHintPackBody =>
      'जब कोई बोर्ड अटका दे, तब के लिए। कभी भी इस्तेमाल करें।';

  @override
  String get shopConsumable => 'संकेत पैक';

  @override
  String get hintOutTitle => 'संकेत खत्म';

  @override
  String get hintOutBody =>
      'हर बोर्ड पर पहला संकेत मुफ़्त है। आगे बढ़ने के लिए और लें।';

  @override
  String get hintOutWatch => 'विज्ञापन देखें · +1 संकेत';

  @override
  String hintOutBuy(int count, String price) {
    return '$count संकेत · $price';
  }

  @override
  String get hintOutLater => 'अभी नहीं';

  @override
  String get dailyTitle => 'डेली';

  @override
  String dailyStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन की स्ट्रीक',
      one: '1 दिन की स्ट्रीक',
    );
    return '$_temp0';
  }

  @override
  String get dailyEmpty => 'आज का बोर्ड खेलें, वह यहाँ दिखने लगेगा।';

  @override
  String get dailyPlayToday => 'आज खेलें';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageSystem => 'फ़ोन की भाषा';

  @override
  String get updateTitle => 'नया वर्ज़न आ गया!';

  @override
  String get updateBody =>
      'नए लेवल और सुधार पाएं। आपकी प्रगति, सिक्के और स्ट्रीक वैसे ही रहेंगे।';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get updateReadyTitle => 'अपडेट तैयार है';

  @override
  String get updateReadyBody =>
      'नए वर्ज़न के लिए गेम को रीस्टार्ट करें। बस कुछ सेकंड लगेंगे।';

  @override
  String get updateRestart => 'अभी रीस्टार्ट करें';

  @override
  String get updateLater => 'बाद में';

  @override
  String coinsCount(int count) {
    return '$count कॉइन';
  }

  @override
  String get collect => 'ले लें';

  @override
  String get homeMissions => 'आज के मिशन';

  @override
  String get homeMissionsBonus => 'तीनों पूरे करें, बोनस पाएँ';

  @override
  String get homeMissionsDone => 'सब पूरे। कल नए मिलेंगे।';

  @override
  String get homeDailyOpen => 'आज का बोर्ड तैयार है';

  @override
  String get homeDailyDone => 'आज पूरा हुआ';

  @override
  String missionWins(int count) {
    return '$count बोर्ड पूरे करें';
  }

  @override
  String missionPieces(int count) {
    return '$count तीर या ब्लॉक हटाएँ';
  }

  @override
  String missionStreak(int count) {
    return 'बिना चूके $count लगातार और तेज़ी से हटाएँ';
  }

  @override
  String missionPerfect(int count) {
    return '$count बोर्ड 3 सितारों से जीतें';
  }

  @override
  String missionNoHints(int count) {
    return 'बिना संकेत $count बोर्ड जीतें';
  }

  @override
  String missionBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 3D लेवल जीतें',
      one: 'एक 3D लेवल जीतें',
    );
    return '$_temp0';
  }

  @override
  String get missionDaily => 'आज का डेली बोर्ड पूरा करें';

  @override
  String get giftTitle => 'डेली गिफ़्ट';

  @override
  String giftDay(int day) {
    return 'दिन $day';
  }

  @override
  String get giftBody =>
      'हर दिन एक नया। कोई दिन छूट जाए तो गिफ़्ट इंतज़ार करेगा।';

  @override
  String get giftDouble => 'दोगुना करें';

  @override
  String get chestTitle => 'सितारों का बक्सा';

  @override
  String chestToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'खोलने के लिए $count सितारे और',
    );
    return '$_temp0';
  }

  @override
  String get chestReady => 'भर गया! खोलने के लिए टैप करें।';

  @override
  String get streakToday => 'आज का बोर्ड बाकी है';

  @override
  String streakBest(int days) {
    return 'सबसे लंबी: $days';
  }

  @override
  String streakSaveTitle(int days) {
    return 'अपनी $days दिन की स्ट्रीक बचाएँ';
  }

  @override
  String get streakSaveBody => 'कल का दिन छूट गया। आज इसे बचाया जा सकता है।';

  @override
  String get share => 'शेयर करें';

  @override
  String shareDaily(String date, String stars, String streak, String link) {
    return 'Arrows · डेली बोर्ड, $date\n$stars\n$streak\nइससे बेहतर कर सकते हैं? $link';
  }

  @override
  String shopCoinsHeader(int count) {
    return 'कॉइन · $count';
  }

  @override
  String get shopFreeCoins => 'मुफ़्त कॉइन';

  @override
  String shopFreeCoinsBody(int coins, int left) {
    return 'छोटा विज्ञापन देखें, $coins कॉइन पाएँ (आज $left बाकी)।';
  }

  @override
  String get shopFreeCoinsNone => 'आज के लिए इतना ही। कल फिर मिलेंगे।';

  @override
  String get shopHintForCoins => 'कॉइन से संकेत';

  @override
  String get shopHintForCoinsBody =>
      'बोर्ड और मिशन पूरे करके कॉइन कमाएँ और यहाँ बदलें।';

  @override
  String coinsMissing(int count) {
    return '$count कॉइन और चाहिए';
  }

  @override
  String themesBuyTitle(String name) {
    return '$name अनलॉक करें?';
  }

  @override
  String get themesBuyBody => 'यह हमेशा के लिए आपकी हो जाएगी।';

  @override
  String get themesUnlock => 'अनलॉक करें';

  @override
  String get settingsReminder => 'रोज़ का रिमाइंडर';

  @override
  String settingsReminderOn(String time) {
    return '$time बजे, जिस दिन आपने खेला न हो';
  }

  @override
  String get settingsReminderOff => 'बंद';

  @override
  String get reminderAskTitle => 'स्ट्रीक बनाए रखें?';

  @override
  String reminderAskBody(String time) {
    return 'दिन में एक रिमाइंडर, $time बजे। जिस दिन खेल लिया, उस दिन नहीं। सेटिंग में बंद कर सकते हैं।';
  }

  @override
  String get reminderAskYes => 'याद दिलाएँ';

  @override
  String get reminderRefused =>
      'Arrows के नोटिफ़िकेशन बंद हैं। इन्हें फ़ोन की सेटिंग में चालू कर सकते हैं।';

  @override
  String reminderStreakTitle(int days) {
    return 'आपकी $days दिन की स्ट्रीक आज खत्म हो जाएगी';
  }

  @override
  String get reminderStreakBody => 'इसे बचाने के लिए आज का बोर्ड पूरा करें।';

  @override
  String get reminderBoardTitle => 'आज का बोर्ड तैयार है';

  @override
  String get reminderBoardBody =>
      'क्या आप इसे तीनों दिल बचाकर पूरा कर सकते हैं?';

  @override
  String get reminderGiftTitle => 'आपका डेली गिफ़्ट इंतज़ार कर रहा है';

  @override
  String get reminderGiftBody => 'लेने के लिए Arrows खोलें।';

  @override
  String get offerTitle => 'बिना रुकावट खेलें';

  @override
  String offerBuy(String price) {
    return 'विज्ञापन हटाएँ · $price';
  }

  @override
  String get levelsMore => 'लेवल पूरे करते जाएँ, नए खुलते जाएँगे';

  @override
  String get settingsAboutBody =>
      'ARROWS सही क्रम की पहेली है। तीर तभी निकलता है जब उसके रास्ते में कुछ न हो, और वह सिर्फ़ नोक से नहीं, पूरे शरीर से रास्ता रोकता है। रुके हुए तीर पर टैप करने से एक दिल जाता है, इसलिए पहले बोर्ड को ध्यान से देखें।';

  @override
  String get settingsSounds => 'साउंड स्टाइल';

  @override
  String soundsListen(String name) {
    return '$name सुनें';
  }

  @override
  String get soundsTrialBody =>
      'एक छोटा विज्ञापन देखें और अगले 24 घंटे इसी साउंड के साथ खेलें।';

  @override
  String get moreAppsTitle => 'हमारे और ऐप';

  @override
  String get moreAppsBody => 'Tiny Genius टीम के बनाए गेम और लर्निंग ऐप।';

  @override
  String get moreAppsSee => 'हमारे ऐप देखें';

  @override
  String get moreAppsOurs => 'हमारे ऐप';

  @override
  String get moreAppsGet => 'डाउनलोड';

  @override
  String get moreAppsNew => 'नया';

  @override
  String get moreAppsKids => 'बच्चों के लिए';
}
