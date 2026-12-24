// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTagline => 'Kosongkan papannya. Urutan menentukan segalanya.';

  @override
  String get statStars => 'bintang';

  @override
  String get statStreak => 'beruntun';

  @override
  String get statCleared => 'selesai';

  @override
  String actionContinue(int level) {
    return 'Lanjut · $level';
  }

  @override
  String get actionStart => 'Mulai main';

  @override
  String get navDaily => 'Harian';

  @override
  String navDailyBest(String stars) {
    return 'Harian · $stars';
  }

  @override
  String get navLevels => 'Level';

  @override
  String get navThemes => 'Tema';

  @override
  String get navStreak => 'Beruntun';

  @override
  String get navHowTo => 'Cara main';

  @override
  String get tooltipShop => 'Toko';

  @override
  String get tooltipSettings => 'Pengaturan';

  @override
  String get tooltipBack => 'Kembali';

  @override
  String get nav3d => 'Balok 3D';

  @override
  String blocksWorld(int id) {
    return 'DUNIA $id';
  }

  @override
  String get blocksResetView => 'Atur ulang tampilan';

  @override
  String get blocksTipTap => 'Ketuk balok. Balok terbang ke arah panahnya.';

  @override
  String get blocksTipTurn =>
      'Geser untuk memutar bentuk dan melihat sisi belakangnya.';

  @override
  String get blocksTipMarks =>
      'Titik: balok keluar dari sisi ini. Silang: ini bagian belakangnya.';

  @override
  String get levelsTitle => 'Level';

  @override
  String levelsStarsOf(int earned, int total) {
    return '$earned dari $total';
  }

  @override
  String get gameTooltipUndo => 'Batalkan';

  @override
  String get gameTooltipHint => 'Petunjuk';

  @override
  String get gameTooltipRestart => 'Ulangi papan';

  @override
  String get gameTooltipShowGrid => 'Tampilkan kisi';

  @override
  String get gameTooltipHideGrid => 'Sembunyikan kisi';

  @override
  String gameLevelNumber(int id) {
    return 'LEVEL $id';
  }

  @override
  String get gameToday => 'HARI INI';

  @override
  String get gameCleared => 'SELESAI';

  @override
  String get gameDailyClear => 'HARIAN SELESAI';

  @override
  String gameLevelLabel(int id) {
    return 'Level $id';
  }

  @override
  String gameMissHint(int miss, int hint) {
    return '$miss salah · $hint petunjuk';
  }

  @override
  String get gameReplay => 'Ulangi';

  @override
  String get gameNext => 'Berikutnya';

  @override
  String get gameDone => 'Selesai';

  @override
  String get gameOutOfHearts => 'HATI HABIS';

  @override
  String gameArrowsCleared(int cleared, int total) {
    return '$cleared dari $total panah dibersihkan';
  }

  @override
  String get gameOverTitle => 'Hati habis';

  @override
  String get gameOverBody =>
      'Papan akan diulang. Tonton iklan singkat untuk satu hati lagi, atau mulai dari awal.';

  @override
  String get gameExtraHeart => 'Hati tambahan';

  @override
  String get gameRetry => 'Coba lagi';

  @override
  String get gameQuit => 'Keluar';

  @override
  String get gameRestartTitle => 'Ulangi papan ini?';

  @override
  String get gameRestartBody =>
      'Semua panah kembali dan hati kamu diatur ulang.';

  @override
  String get gameRestart => 'Ulangi';

  @override
  String get gameCancel => 'Batal';

  @override
  String get gameLeaveTitle => 'Keluar dari papan ini?';

  @override
  String get gameLeaveBody => 'Lain kali papannya mulai dari awal lagi.';

  @override
  String get gameKeepPlaying => 'Lanjut main';

  @override
  String get gameLeave => 'Keluar';

  @override
  String get gameNoAdReady => 'Tidak ada iklan siap — coba lagi.';

  @override
  String get howToTitle => 'Cara main';

  @override
  String get howToStep1Title => 'Ketuk sebuah panah';

  @override
  String get howToStep1Body =>
      'Panah melesat ke arah yang ditunjuknya — atas, bawah, kiri, atau kanan.';

  @override
  String get howToStep2Title => 'Jalan kosong = lepas';

  @override
  String get howToStep2Body =>
      'Kalau jalur lurus dari ujungnya sampai tepi kosong, seluruh panah meluncur keluar — berikut semua tikungannya.';

  @override
  String get howToStep3Title => 'Badan panah bisa berbelok';

  @override
  String get howToStep3Body =>
      'Panah menghalangi setiap kotak yang ditempatinya, dari ujung sampai ekor, dan sebagian badannya berbelok. Ikuti seluruh bentuknya sebelum mengetuk.';

  @override
  String get howToStep4Title => 'Tiga hati';

  @override
  String get howToStep4Body =>
      'Ketukan yang terhalang memakan satu hati. Habis ketiganya, papan diulang — dan sisa hati jadi bintang kamu.';

  @override
  String get howToStep5Title => 'Habiskan semuanya';

  @override
  String get howToStep5Body =>
      'Menang dengan mengosongkan papan. Ketuk tombol kisi untuk melihat garis kotak, atau Petunjuk kalau buntu.';

  @override
  String get howToDone => 'Selesai';

  @override
  String get howToGotIt => 'Paham — Main';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsSound => 'Suara';

  @override
  String get settingsSoundSub => 'Bunyi saat lepas, terhalang, dan menang';

  @override
  String get settingsHaptics => 'Getaran';

  @override
  String get settingsHapticsSub => 'Respons saat mengetuk dan terhalang';

  @override
  String get settingsGrid => 'Kisi kotak';

  @override
  String get settingsGridSub => 'Tampilkan kisi di belakang panah';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsShop => 'Toko';

  @override
  String get settingsShopSub => 'Hapus iklan, paket tema, petunjuk tambahan';

  @override
  String get settingsThemes => 'Tema';

  @override
  String get settingsThemesSub => 'Sepuluh palet untuk papan';

  @override
  String get settingsPrivacy => 'Opsi privasi';

  @override
  String get settingsPrivacySub => 'Ubah persetujuan iklan kamu';

  @override
  String get settingsReset => 'Atur ulang progres';

  @override
  String get settingsResetSub => 'Mulai lagi dari papan pertama';

  @override
  String get settingsResetTitle => 'Atur ulang progres?';

  @override
  String get settingsResetBody =>
      'Level terkunci lagi dan bintang kembali nol. Pembelian, tema, dan rentetan harian kamu tetap tersimpan.';

  @override
  String get settingsResetConfirm => 'Atur ulang';

  @override
  String get settingsResetDone => 'Progres diatur ulang';

  @override
  String get settingsCancel => 'Batal';

  @override
  String get settingsStatStars => 'Bintang';

  @override
  String get settingsStatCleared => 'Selesai';

  @override
  String get settingsStatReached => 'Tercapai';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsRate => 'Beri nilai Arrows';

  @override
  String get settingsRateSub =>
      'Ulasanmu membantu pemain lain menemukan game ini';

  @override
  String get themesTitle => 'Tema';

  @override
  String get themesUnlockInShop => 'Buka paket tema di Toko';

  @override
  String themesTrialTitle(String name) {
    return 'Coba $name selama sehari';
  }

  @override
  String get themesTrialBody =>
      'Tonton iklan singkat dan main dengan tema ini selama 24 jam ke depan.';

  @override
  String get themesTrialWatch => 'Tonton iklan';

  @override
  String themesUnlockAll(String price) {
    return 'Buka semua tema dan suara · $price';
  }

  @override
  String get themesLocked => 'Premium · Paket tema';

  @override
  String themesTrialLeft(int hours) {
    return 'Uji coba · sisa $hours jam';
  }

  @override
  String get themesActive => 'Aktif';

  @override
  String get themesPremium => 'Premium';

  @override
  String get themesFree => 'Gratis';

  @override
  String get themesPremiumPack => 'Premium · Paket tema';

  @override
  String get shopTitle => 'Toko';

  @override
  String get shopRemoveAds => 'Hapus iklan';

  @override
  String shopRemoveAdsBody(int hints) {
    return 'Tanpa banner atau iklan pop-up. Termasuk $hints petunjuk tambahan.';
  }

  @override
  String get shopThemePack => 'Paket tema';

  @override
  String get shopThemePackBody => 'Semua tema dan gaya suara, selamanya.';

  @override
  String get shopBonusHint => 'Petunjuk tambahan';

  @override
  String shopBonusHintWatch(int ready) {
    return 'Tonton iklan singkat untuk satu petunjuk ($ready siap).';
  }

  @override
  String get shopWatchAnAd => 'Tonton iklan';

  @override
  String get shopNonConsumable => 'Sekali beli';

  @override
  String get shopOwned => 'Sudah dimiliki';

  @override
  String get shopBuy => 'Beli';

  @override
  String get shopWatch => 'Tonton';

  @override
  String get shopRestore => 'Pulihkan pembelian';

  @override
  String get shopRestoreNote =>
      'Pembelian terhubung ke akun toko kamu dan bisa dipulihkan di perangkat mana pun tempat kamu masuk.';

  @override
  String get shopHintAdded => 'Petunjuk tambahan ditambahkan';

  @override
  String get shopAdNotReady => 'Iklan belum siap — coba sebentar lagi.';

  @override
  String get shopBundle => 'Paket lengkap';

  @override
  String shopBundleBody(int hints) {
    return 'Tanpa banner atau iklan pop-up, semua tema dan gaya suara, dan $hints petunjuk tambahan.';
  }

  @override
  String get shopBestValue => 'Paling hemat';

  @override
  String shopHintsHeader(int count) {
    return 'Petunjuk · $count siap';
  }

  @override
  String shopHintPack(int count) {
    return '$count petunjuk';
  }

  @override
  String get shopHintPackBody =>
      'Untuk saat papan membuatmu buntu. Pakai kapan saja.';

  @override
  String get shopConsumable => 'Paket petunjuk';

  @override
  String get hintOutTitle => 'Petunjuk habis';

  @override
  String get hintOutBody =>
      'Petunjuk pertama di setiap papan gratis. Ambil lagi untuk lanjut.';

  @override
  String get hintOutWatch => 'Tonton iklan · +1 petunjuk';

  @override
  String hintOutBuy(int count, String price) {
    return '$count petunjuk · $price';
  }

  @override
  String get hintOutLater => 'Nanti saja';

  @override
  String get dailyTitle => 'Harian';

  @override
  String dailyStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'beruntun $days hari',
      one: 'beruntun 1 hari',
    );
    return '$_temp0';
  }

  @override
  String get dailyEmpty => 'Mainkan papan hari ini, nanti muncul di sini.';

  @override
  String get dailyPlayToday => 'Main hari ini';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get languageSystem => 'Bahasa sistem';

  @override
  String get updateTitle => 'Versi baru sudah hadir!';

  @override
  String get updateBody =>
      'Dapatkan level dan perbaikan terbaru. Progres, koin, dan streak kamu tetap aman.';

  @override
  String get updateNow => 'Perbarui sekarang';

  @override
  String get updateReadyTitle => 'Pembaruan sudah siap';

  @override
  String get updateReadyBody =>
      'Mulai ulang game untuk memakai versi baru. Hanya butuh beberapa detik.';

  @override
  String get updateRestart => 'Mulai ulang sekarang';

  @override
  String get updateLater => 'Nanti';

  @override
  String coinsCount(int count) {
    return '$count koin';
  }

  @override
  String get collect => 'Ambil';

  @override
  String get homeMissions => 'Misi hari ini';

  @override
  String get homeMissionsBonus => 'Selesaikan ketiganya untuk bonus';

  @override
  String get homeMissionsDone => 'Semua selesai. Besok ada lagi.';

  @override
  String get homeDailyOpen => 'Papan hari ini menunggu';

  @override
  String get homeDailyDone => 'Selesai hari ini';

  @override
  String missionWins(int count) {
    return 'Selesaikan $count papan';
  }

  @override
  String missionPieces(int count) {
    return 'Keluarkan $count panah atau balok';
  }

  @override
  String missionStreak(int count) {
    return 'Keluarkan $count berturut-turut, cepat tanpa salah';
  }

  @override
  String missionPerfect(int count) {
    return 'Menangkan $count papan dengan 3 bintang';
  }

  @override
  String missionNoHints(int count) {
    return 'Menangkan $count papan tanpa petunjuk';
  }

  @override
  String missionBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Menangkan $count level 3D',
    );
    return '$_temp0';
  }

  @override
  String get missionDaily => 'Selesaikan papan harian hari ini';

  @override
  String get giftTitle => 'Hadiah harian';

  @override
  String giftDay(int day) {
    return 'Hari $day';
  }

  @override
  String get giftBody =>
      'Hadiah baru tiap hari. Kalau terlewat, hadiahnya menunggu.';

  @override
  String get giftDouble => 'Gandakan';

  @override
  String get chestTitle => 'Peti bintang';

  @override
  String chestToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bintang lagi untuk membuka',
    );
    return '$_temp0';
  }

  @override
  String get chestReady => 'Penuh! Ketuk untuk membuka.';

  @override
  String get streakToday => 'Hari ini masih terbuka';

  @override
  String streakBest(int days) {
    return 'Terbaik: $days';
  }

  @override
  String streakSaveTitle(int days) {
    return 'Selamatkan $days hari beruntunmu';
  }

  @override
  String get streakSaveBody =>
      'Kemarin terlewat. Hari ini masih bisa dilanjutkan.';

  @override
  String get share => 'Bagikan';

  @override
  String shareDaily(String date, String stars, String streak, String link) {
    return 'Arrows · papan harian, $date\n$stars\n$streak\nBisa lebih baik? $link';
  }

  @override
  String shopCoinsHeader(int count) {
    return 'Koin · $count';
  }

  @override
  String get shopFreeCoins => 'Koin gratis';

  @override
  String shopFreeCoinsBody(int coins, int left) {
    return 'Tonton iklan singkat untuk $coins koin (sisa $left hari ini).';
  }

  @override
  String get shopFreeCoinsNone => 'Sudah habis untuk hari ini. Besok ada lagi.';

  @override
  String get shopHintForCoins => 'Petunjuk dengan koin';

  @override
  String get shopHintForCoinsBody =>
      'Kumpulkan koin dari papan dan misi, lalu tukar di sini.';

  @override
  String coinsMissing(int count) {
    return 'Kurang $count koin lagi';
  }

  @override
  String themesBuyTitle(String name) {
    return 'Buka $name?';
  }

  @override
  String get themesBuyBody => 'Jadi milikmu selamanya.';

  @override
  String get themesUnlock => 'Buka';

  @override
  String get settingsReminder => 'Pengingat harian';

  @override
  String settingsReminderOn(String time) {
    return 'Pukul $time, di hari kamu belum main';
  }

  @override
  String get settingsReminderOff => 'Nonaktif';

  @override
  String get reminderAskTitle => 'Jaga hari beruntunmu?';

  @override
  String reminderAskBody(String time) {
    return 'Satu pengingat sehari pukul $time, dan tidak ada kalau kamu sudah main. Bisa dimatikan di Pengaturan.';
  }

  @override
  String get reminderAskYes => 'Ingatkan aku';

  @override
  String get reminderRefused =>
      'Notifikasi Arrows nonaktif. Kamu bisa mengizinkannya di pengaturan ponsel.';

  @override
  String reminderStreakTitle(int days) {
    return '$days hari beruntunmu berakhir malam ini';
  }

  @override
  String get reminderStreakBody =>
      'Selesaikan papan hari ini untuk menjaganya.';

  @override
  String get reminderBoardTitle => 'Papan hari ini siap';

  @override
  String get reminderBoardBody => 'Bisa selesai dengan tiga hati utuh?';

  @override
  String get reminderGiftTitle => 'Hadiah harianmu menunggu';

  @override
  String get reminderGiftBody => 'Buka Arrows untuk mengambilnya.';

  @override
  String get offerTitle => 'Main tanpa gangguan';

  @override
  String offerBuy(String price) {
    return 'Hapus iklan · $price';
  }

  @override
  String get levelsMore => 'Level lain terbuka saat kamu maju';

  @override
  String get settingsAboutBody =>
      'ARROWS adalah teka-teki urutan. Panah hanya keluar kalau jalurnya kosong, dan seluruh badannya menghalangi, bukan cuma kepalanya. Ketukan yang terhalang memakan satu hati, jadi baca papannya dulu.';

  @override
  String get settingsSounds => 'Gaya suara';

  @override
  String soundsListen(String name) {
    return 'Dengarkan $name';
  }

  @override
  String get soundsTrialBody =>
      'Tonton iklan singkat dan main dengan suara ini selama 24 jam ke depan.';

  @override
  String get moreAppsTitle => 'Aplikasi lain dari kami';

  @override
  String get moreAppsBody =>
      'Game dan aplikasi belajar buatan tim Tiny Genius.';

  @override
  String get moreAppsSee => 'Lihat aplikasi kami';

  @override
  String get moreAppsOurs => 'Aplikasi kami';

  @override
  String get moreAppsGet => 'Dapatkan';

  @override
  String get moreAppsNew => 'Baru';

  @override
  String get moreAppsKids => 'Untuk anak';
}
