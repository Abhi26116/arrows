import 'dart:convert';

import 'package:arrows_game/config/app_config.dart';
import 'package:arrows_game/data/progress_store.dart';
import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:arrows_game/logic/block_catalog.dart';
import 'package:arrows_game/screens/home_screen.dart';
import 'package:arrows_game/screens/settings_screen.dart';
import 'package:arrows_game/services/review_service.dart';
import 'package:arrows_game/services/update_service.dart';
import 'package:arrows_game/widgets/update_panel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reviewChannel = MethodChannel('dev.britannio.in_app_review');
const _updateChannel = MethodChannel('de.ffuf.in_app_update/methods');

/// Everything the app asked of the two plugins, in order.
final _calls = <String>[];

void _answer(MethodChannel channel, Map<String, Object?> answers) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    _calls.add(
      call.arguments == null ? call.method : '${call.method} ${call.arguments}',
    );
    return answers[call.method];
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// What Play answers when it is asked for an update.
Map<String, Object?> _play({int availability = 2, int status = 0}) => {
      'updateAvailability': availability,
      'immediateAllowed': true,
      'flexibleAllowed': true,
      'availableVersionCode': 99,
      'installStatus': status,
      'packageName': 'com.arrowsgame.arrows_game',
      'updatePriority': 0,
    };

void _appStoreHas(String version) {
  UpdateService.instance.client = MockClient(
    (_) async => http.Response(
      jsonEncode({
        'results': [
          {'version': version},
        ],
      }),
      200,
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await _settle(tester);
}

/// The home screen never stands still, so there is no waiting for that.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    _calls.clear();
    SharedPreferences.setMockInitialValues({'seen_how_to': true});
    await AppStore.instance.init();
    PackageInfo.setMockInitialValues(
      appName: 'Arrows',
      packageName: 'com.arrowsgame.arrowsGame',
      version: '1.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
    UpdateService.instance
      ..client = null
      ..available = null
      ..installed = null
      ..restartWaiting = false;
  });

  const newer = 'A new version is here!';
  const ready = 'The update is ready';

  group('rating', () {
    testWidgets('settings opens the store page', (tester) async {
      _answer(_reviewChannel, {});
      await _open(tester, const SettingsScreen());
      await tester.scrollUntilVisible(find.text('Rate Arrows'), 200);
      await tester.tap(find.text('Rate Arrows'));
      await tester.pump();
      expect(_calls, ['openStoreListing ${AppConfig.appStoreId}']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    test('a phone that cannot show the sheet is asked again later', () async {
      _answer(_reviewChannel, {'isAvailable': false});
      final review = ReviewService.instance;
      await review.request();
      expect(_calls, ['isAvailable']);
      expect(await review.shouldAsk(totalCleared: 10, stars: 3), isTrue);

      _answer(_reviewChannel, {'isAvailable': true});
      await review.request();
      expect(_calls.last, 'requestReview');
      expect(await review.shouldAsk(totalCleared: 10, stars: 3), isFalse);
    });
  });

  group('update', () {
    test('versions are compared a part at a time', () {
      expect(UpdateService.isNewer('1.10.0', '1.9.0'), isTrue);
      expect(UpdateService.isNewer('1.2', '1.1.9'), isTrue);
      expect(UpdateService.isNewer('1.1.0', '1.1'), isFalse);
      expect(UpdateService.isNewer('1.1.0', '1.1.1'), isFalse);
    });

    testWidgets('iOS: offered with both versions, and again after three days',
        (tester) async {
      _appStoreHas('1.2.0');
      await _open(tester, const HomeScreen());
      expect(find.text(newer), findsOneWidget);
      expect(find.text('1.1.0'), findsOneWidget);
      expect(find.text('1.2.0'), findsOneWidget);

      await tester.tap(find.text('Later'));
      await _settle(tester);
      expect(find.text(newer), findsNothing);
      expect(await UpdateService.instance.check(), UpdateOffer.none);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'update_prompted_at',
        DateTime.now().subtract(const Duration(days: 4)).millisecondsSinceEpoch,
      );
      expect(await UpdateService.instance.check(), UpdateOffer.update);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('iOS: nothing when this is the latest, or there is no network',
        (tester) async {
      _appStoreHas('1.1.0');
      expect(await UpdateService.instance.check(), UpdateOffer.none);
      UpdateService.instance.client =
          MockClient((_) async => throw http.ClientException('offline'));
      expect(await UpdateService.instance.check(), UpdateOffer.none);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android: downloads, then asks before it restarts',
        (tester) async {
      _answer(_updateChannel, {'checkForUpdate': _play()});
      await _open(tester, const HomeScreen());
      expect(find.text(newer), findsOneWidget);

      await tester.tap(find.text('Update now'));
      await _settle(tester);
      expect(_calls, ['checkForUpdate', 'startFlexibleUpdate']);
      expect(find.text(ready), findsOneWidget);

      await tester.tap(find.text('Restart now'));
      await _settle(tester);
      expect(_calls.last, 'completeFlexibleUpdate');
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('Android: a restart waits until the player is back home',
        (tester) async {
      _answer(_updateChannel, {'checkForUpdate': _play(availability: 1)});
      await tester.runAsync(() => BlockCatalog.prepare(1));
      await _open(tester, const HomeScreen());
      expect(find.text(newer), findsNothing);

      await tester.tap(find.byIcon(Icons.settings_rounded).first);
      await _settle(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      UpdateService.instance.restartWaiting = true;
      await _settle(tester);
      expect(find.text(ready), findsNothing);

      Navigator.pop(tester.element(find.byType(SettingsScreen)));
      await _settle(tester);
      expect(find.text(ready), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('Android: one that was downloaded earlier is offered at once',
        (tester) async {
      _answer(
        _updateChannel,
        {'checkForUpdate': _play(availability: 3, status: 11)},
      );
      await _open(tester, const HomeScreen());
      expect(find.text(ready), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('fits a small phone with large text in $locale',
          (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.6)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showUpdate(context, from: '1.1.0', to: '1.2.0'),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await _settle(tester);
        expect(find.text('1.2.0'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
