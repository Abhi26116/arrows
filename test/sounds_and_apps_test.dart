import 'dart:convert';

import 'package:arrows_game/audio/sfx.dart';
import 'package:arrows_game/audio/sound_styles.dart';
import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/screens/more_apps_screen.dart';
import 'package:arrows_game/screens/settings_screen.dart';
import 'package:arrows_game/screens/sounds_screen.dart';
import 'package:arrows_game/services/more_apps_service.dart';
import 'package:arrows_game/widgets/more_apps.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _store = AppStore.instance;
final _more = MoreAppsService.instance;

Future<void> _open(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 1500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await _wait(tester);
}

/// The bars of a style that is playing never stand still, so there is no
/// settling to wait for.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A row as the table gives it.
Map<String, Object?> _row(
  String id, {
  String? ios = '1',
  String? android = 'com.example.app',
  List<String> placements = const ['profile'],
  String? newUntil,
}) =>
    {
      'id': id,
      'name': 'Name of $id',
      'tagline': 'About $id',
      'tagline_hi': 'हिंदी $id',
      'icon_url': null,
      'ios_app_id': ios,
      'android_package': android,
      'audience': 'parents',
      'placements': placements,
      'badge_until': newUntil,
    };

/// Stands in for the table. Returns how often it was asked.
List<http.Request> _tableHas(Object? rows, {int status = 200}) {
  final asked = <http.Request>[];
  _more.client = MockClient((request) async {
    asked.add(request);
    return http.Response.bytes(utf8.encode(jsonEncode(rows)), status);
  });
  return asked;
}

Set<String> get _ids => {for (final app in _more.apps) app.id};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await _store.init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool('settings_haptics', false);
    _more.reset();
    _tableHas(null, status: 500);
  });

  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  group('sound styles', () {
    test('each has every sound the game plays', () async {
      for (final style in SoundStyles.all) {
        for (final name in [
          for (final sfx in Sfx.values)
            if (sfx != Sfx.clear) sfx.name,
          for (var note = 1; note <= 8; note++) 'pop$note',
        ]) {
          final file = await rootBundle.load('assets/${style.file(name)}');
          final head = ascii.decode(file.buffer.asUint8List(0, 4));
          expect(head, 'RIFF', reason: '${style.id} $name');
        }
      }
    });

    test('some are free, some take coins, some come with the pack', () async {
      List<String> open() => [
            for (final s in SoundStyles.all)
              if (SoundStyles.canUse(s)) s.id,
          ];
      expect(open(), ['classic', 'marimba', 'bubbles']);

      await _store.addCoins(1000);
      expect(await _store.buySound('arcade', 800), isTrue);
      expect(await _store.buySound('musicbox', 1500), isFalse);
      expect(_store.coins, 200);
      expect(open(), ['classic', 'marimba', 'bubbles', 'arcade']);

      await _store.setThemePackOwned(true);
      expect(open(), hasLength(SoundStyles.all.length));
    });

    test('a trial ends by itself and gives the classic sound back', () async {
      await _store.setSoundStyleId('sitar');
      expect(SoundStyles.current.id, 'classic');
      await _store.startSoundTrial('sitar', const Duration(hours: 1));
      expect(SoundStyles.current.id, 'sitar');
      expect(SoundStyles.canUse(SoundStyles.byId('piano')), isFalse);
      await _store.startSoundTrial('sitar', const Duration(seconds: -1));
      expect(SoundStyles.current.id, 'classic');
    });

    testWidgets('a tap plays a free one, puts it on and turns sound on', (
      tester,
    ) async {
      await _store.setSoundEnabled(false);
      await _open(tester, const SoundsScreen());
      await tester.tap(find.text('Marimba'));
      await tester.pump();
      expect(SoundService.instance.previewing.value, 'marimba');
      await _wait(tester);
      expect(_store.soundStyleId, 'marimba');
      expect(_store.soundEnabled, isTrue);
      expect(find.text('Active'), findsOneWidget);
      // Leaving the screen ends the music.
      await tester.pumpWidget(const SizedBox());
      expect(SoundService.instance.previewing.value, isNull);
    });

    testWidgets('a premium one can be heard, and is offered', (tester) async {
      await _open(tester, const SoundsScreen());
      await tester.tap(find.text('Sitar'));
      await _wait(tester);
      expect(SoundService.instance.previewing.value, 'sitar');
      expect(find.text('Try Sitar for a day'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await _wait(tester);
      expect(SoundStyles.current.id, 'classic');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('one with a price is bought with coins', (tester) async {
      await _store.addCoins(900);
      await _open(tester, const SoundsScreen());
      await tester.tap(find.text('Arcade'));
      await _wait(tester);
      await tester.tap(find.text('Unlock'));
      await _wait(tester);
      expect((_store.coins, SoundStyles.current.id), (100, 'arcade'));

      await tester.tap(find.text('Music Box'));
      await _wait(tester);
      expect(find.text('1400 more coins to go'), findsOneWidget);
      expect((_store.coins, SoundStyles.current.id), (100, 'arcade'));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('more apps', () {
    test('shows only what this phone has a store page for', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(_ids, {
        'tiny_genius',
        'memory_match',
        'stitch_story',
        'sudoku_pulse',
        'bloom_blocks',
        'coffee_to_ipo',
      });
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(_ids, {
        'tiny_genius',
        'memory_match',
        'stitch_story',
        'sudoku_pulse',
      });
      debugDefaultTargetPlatformOverride = null;
    });

    test('takes the list from the table, without this app itself', () async {
      final asked = _tableHas([
        _row('arrows', ios: '6806600440'),
        _row('word_quest', newUntil: '2999-01-01T00:00:00.123456+00:00'),
        _row('old_news', newUntil: '2020-01-01T00:00:00+00:00'),
        _row('kids_only', placements: ['kid_tile']),
        _row('not_here', android: ''),
        'nonsense',
      ]);
      await _more.refresh();
      expect(_ids, {'tiny_genius', 'word_quest', 'old_news'});
      expect(
        {for (final a in _more.apps) if (a.isNew) a.id},
        {'word_quest'},
      );
      final app = _more.apps.firstWhere((a) => a.id == 'old_news');
      expect(app.taglineIn('hi'), 'हिंदी old_news');
      expect(app.taglineIn('es'), 'About old_news');

      // It keeps for a few hours, also over a restart.
      _more.reset();
      await _more.refresh();
      expect(_ids, contains('word_quest'));
      expect(asked, hasLength(1));
    });

    test('keeps the list it has when the table cannot be read', () async {
      final before = _ids;
      for (final (answer, status) in [
        (null, 500),
        ({'message': 'no'}, 200),
      ]) {
        _tableHas(answer, status: status);
        await _more.refresh();
        expect(_ids, before);
      }
      _more.client = MockClient((_) => throw http.ClientException('offline'));
      await _more.refresh();
      expect(_ids, before);
    });

    testWidgets('Settings leads to the list, and a row to the store', (
      tester,
    ) async {
      final opened = <String>[];
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        opened.add((call.arguments as Map)['url'] as String);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await _open(tester, const SettingsScreen());
      await tester.scrollUntilVisible(
        find.byType(MoreAppsCard),
        200,
        // The icons in the card scroll too, sideways.
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('See our apps'));
      await _wait(tester);
      expect(find.byType(MoreAppsScreen), findsOneWidget);
      await tester.tap(find.text('Memory Match Kids'));
      await _wait(tester);
      expect(opened, [
        'https://play.google.com/store/apps/details'
            '?id=com.tinygeniushub.memorymatch'
            '&referrer=utm_source%3Darrows%26utm_medium%3Dsettings',
      ]);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
