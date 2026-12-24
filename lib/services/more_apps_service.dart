import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import 'analytics_service.dart';

/// One of our other apps.
class OtherApp {
  const OtherApp({
    required this.id,
    required this.name,
    required this.tagline,
    this.taglineHi,
    this.iconUrl,
    this.iosId,
    this.androidPackage,
    this.forKids = false,
    this.newUntil,
  });

  /// A row of the `promo_apps` table. Null if it is not one that can be shown.
  static OtherApp? fromRow(Object? row) {
    if (row is! Map) return null;
    String? text(String key) {
      final value = row[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    final id = text('id'), name = text('name');
    final placements = row['placements'];
    if (id == null || name == null) return null;
    // Rows can be meant for other places in TinyGenius than its list.
    if (placements is List && !placements.contains('profile')) return null;
    return OtherApp(
      id: id,
      name: name,
      tagline: text('tagline') ?? '',
      taglineHi: text('tagline_hi'),
      iconUrl: text('icon_url'),
      iosId: text('ios_app_id'),
      androidPackage: text('android_package'),
      forKids: row['audience'] == 'kids',
      newUntil: DateTime.tryParse(text('badge_until') ?? ''),
    );
  }

  final String id;
  final String name;
  final String tagline;
  final String? taglineHi;
  final String? iconUrl;
  final String? iosId;
  final String? androidPackage;
  final bool forKids;

  /// It carries a "New" badge until then.
  final DateTime? newUntil;

  bool get isNew => newUntil?.isAfter(DateTime.now()) ?? false;

  String taglineIn(String language) =>
      language == 'hi' ? taglineHi ?? tagline : tagline;

  /// Its page in the store of this phone, or null if it is not in that one.
  /// The extra words let that app's store reports show who sent the visitor.
  Uri? get storePage => switch (defaultTargetPlatform) {
        TargetPlatform.iOS when iosId != null => Uri.parse(
            'https://apps.apple.com/app/id$iosId?ct=arrows_settings&mt=8',
          ),
        TargetPlatform.android when androidPackage != null => Uri.parse(
            'https://play.google.com/store/apps/details?id=$androidPackage'
            '&referrer=utm_source%3Darrows%26utm_medium%3Dsettings',
          ),
        _ => null,
      };
}

/// "More apps from us", as in TinyGenius Hub and from the same table there.
///
/// The app ships with a list, so there is one offline and on the first day.
/// What the table says replaces it, and is kept for the next start.
class MoreAppsService extends ChangeNotifier {
  MoreAppsService._();
  static final MoreAppsService instance = MoreAppsService._();

  static const _keyRows = 'more_apps_rows';
  static const _keyAt = 'more_apps_at';

  /// The list changes a few times a year.
  static const _refreshHours = 6;

  /// Stands in for the network under test.
  @visibleForTesting
  http.Client? client;

  /// Not in the table, which is the list inside TinyGenius itself.
  static const _tinyGenius = OtherApp(
    id: 'tiny_genius',
    name: 'TinyGenius Hub',
    tagline: 'Phonics, math and learning games for little ones.',
    taglineHi: 'छोटे बच्चों के लिए फ़ोनिक्स, गणित और सीखने वाले गेम।',
    iosId: '6772540874',
    androidPackage: 'com.tinygeniushub.app',
    forKids: true,
  );

  static const _shipped = [
    _tinyGenius,
    OtherApp(
      id: 'memory_match',
      name: 'Memory Match Kids',
      tagline: 'Flip cards and find pairs: fun memory games for little ones.',
      taglineHi: 'कार्ड पलटो, जोड़ी ढूँढो: छोटे बच्चों के लिए मज़ेदार मेमोरी गेम।',
      iosId: '6776347216',
      androidPackage: 'com.tinygeniushub.memorymatch',
      forKids: true,
    ),
    OtherApp(
      id: 'stitch_story',
      name: 'Stitch Story',
      tagline: 'Pick thread spools and stitch pixel-art pictures.',
      taglineHi: 'धागे की रील चुनो और पिक्सेल-आर्ट तस्वीरें सिलो।',
      iosId: '6835775378',
      androidPackage: 'com.abhishek.stitchstory',
    ),
    OtherApp(
      id: 'sudoku_pulse',
      name: 'Sudoku Pulse',
      tagline: 'Calm, offline Sudoku with a daily challenge.',
      taglineHi: 'आरामदायक ऑफ़लाइन सुडोकू, रोज़ के चैलेंज के साथ।',
      iosId: '6791619406',
      androidPackage: 'com.sudokupulse.sudoku_pulse',
    ),
    OtherApp(
      id: 'bloom_blocks',
      name: 'Bloom Blocks',
      tagline: 'Fill lines with blocks and grow your own flower garden.',
      taglineHi: 'ब्लॉक से लाइनें भरो और अपना फूलों का बाग़ उगाओ।',
      iosId: '6840267057',
    ),
    OtherApp(
      id: 'coffee_to_ipo',
      name: 'Coffee to IPO',
      tagline: 'Merge your way from a coffee cart to a unicorn.',
      taglineHi: 'मर्ज करते जाओ, कॉफ़ी कार्ट से यूनिकॉर्न तक।',
      iosId: '6829736832',
    ),
  ];

  /// The icon that ships with the app, if it is one of the first six.
  static String? shippedIcon(OtherApp app) =>
      _shipped.any((a) => a.id == app.id) ? 'assets/apps/${app.id}.jpg' : null;

  List<OtherApp> _all = _shipped;
  bool _loading = false;

  /// Drawn once per start, so that every app gets its turn at the front while
  /// the list keeps still for as long as the game is open.
  final _draw = Random();
  final _places = <String, double>{};

  /// The apps there is a store page for on this phone.
  List<OtherApp> get apps {
    double place(OtherApp a) => _places[a.id] ??= _draw.nextDouble();
    return [
      for (final app in _all)
        if (app.storePage != null) app,
    ]..sort((a, b) => place(a).compareTo(place(b)));
  }

  /// Takes the kept list, and asks for a new one if that is getting old.
  /// Never throws: without a network the list stays as it is.
  Future<void> refresh() async {
    if (_loading || AppConfig.screenshotMode) return;
    _loading = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final kept = prefs.getString(_keyRows);
      if (kept != null) _take(kept);

      final age = DateTime.now().millisecondsSinceEpoch -
          (prefs.getInt(_keyAt) ?? 0);
      if (kept != null &&
          age >= 0 &&
          age < const Duration(hours: _refreshHours).inMilliseconds) {
        return;
      }
      final get = client?.get ?? http.get;
      final answer = await get(
        Uri.parse(
          '${AppConfig.promoAppsUrl}?select=id,name,tagline,tagline_hi,'
          'icon_url,ios_app_id,android_package,audience,placements,badge_until',
        ),
        headers: const {
          'apikey': AppConfig.promoAppsKey,
          'Authorization': 'Bearer ${AppConfig.promoAppsKey}',
        },
      ).timeout(const Duration(seconds: 10));
      if (answer.statusCode != 200) return;
      final rows = utf8.decode(answer.bodyBytes);
      if (!_take(rows)) return;
      await prefs.setString(_keyRows, rows);
      await prefs.setInt(_keyAt, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('More apps refresh failed: $e');
    } finally {
      _loading = false;
    }
  }

  /// Shows what [rows] lists. False if it is not a list of apps at all.
  bool _take(String rows) {
    final Object? list;
    try {
      list = jsonDecode(rows);
    } on FormatException {
      return false;
    }
    if (list is! List) return false;
    final found = [
      for (final row in list) ?OtherApp.fromRow(row),
    ];
    _all = [
      if (!found.any((a) => a.id == _tinyGenius.id)) _tinyGenius,
      for (final app in found)
        // This one is already on the phone.
        if (app.iosId != AppConfig.appStoreId) app,
    ];
    notifyListeners();
    return true;
  }

  Future<bool> open(OtherApp app) async {
    final page = app.storePage;
    if (page == null) return false;
    Analytics.instance.track('more_apps_tap', {'app': app.id});
    try {
      return await launchUrl(page, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('More apps open failed: $e');
      return false;
    }
  }

  @visibleForTesting
  void reset() {
    _all = _shipped;
    _places.clear();
  }
}
