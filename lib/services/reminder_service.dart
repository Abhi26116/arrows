import 'dart:async';
import 'dart:io';

import 'package:arrows_game/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/progress_store.dart';
import 'analytics_service.dart';

/// One reminder that is due to go off.
@visibleForTesting
typedef Reminder = ({DateTime at, String title, String body});

/// The daily reminder, for those who asked for one.
///
/// It lives on the phone alone: no server, no push token. At most one goes off
/// in a day, none on a day whose board is already cleared, and when nobody
/// opens the game they grow rarer and stop after two weeks. The whole plan is
/// written anew each time the game is opened or a daily board is cleared.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _started = false;

  static bool get _supported => Platform.isAndroid || Platform.isIOS;

  /// Days from today to remind on. Close together at first, then letting go.
  static const _days = [0, 1, 2, 3, 5, 7, 14];

  static const _channel = 'daily';

  Future<void> _start() async {
    if (_started) return;
    tz.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Nothing is asked here: the question comes from the player's own tap.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _started = true;
  }

  /// Turns the reminder on, asking the phone for permission. Returns whether
  /// it is on now; a player who refused has to allow it in the phone's own
  /// settings.
  Future<bool> turnOn({int? minutes}) async {
    if (!_supported) return false;
    var allowed = false;
    try {
      await _start();
      allowed = Platform.isIOS
          ? await _plugin
                  .resolvePlatformSpecificImplementation<
                      IOSFlutterLocalNotificationsPlugin>()
                  ?.requestPermissions(alert: true, sound: true) ??
              false
          : await _plugin
                  .resolvePlatformSpecificImplementation<
                      AndroidFlutterLocalNotificationsPlugin>()
                  ?.requestNotificationsPermission() ??
              false;
    } catch (e) {
      debugPrint('Reminder permission failed: $e');
    }
    await AppStore.instance.setReminder(on: allowed, minutes: minutes);
    Analytics.instance.track('reminder', {'on': allowed ? 'yes' : 'refused'});
    await plan();
    return allowed;
  }

  Future<void> turnOff() async {
    await AppStore.instance.setReminder(on: false);
    Analytics.instance.track('reminder', {'on': 'no'});
    await plan();
  }

  /// Replaces every pending reminder with the ones that make sense now.
  Future<void> plan() async {
    final store = AppStore.instance;
    // Never asked for one: leave the phone's notifications alone entirely.
    if (!_supported || !store.reminderAsked) return;
    try {
      await _start();
      await _plugin.cancelAllPendingNotifications();
      if (!store.reminderOn) return;
      final l = lookupAppLocalizations(_language());
      for (final (i, r) in upcoming(l).indexed) {
        await _plugin.zonedSchedule(
          id: 100 + i,
          title: r.title,
          body: r.body,
          // A moment in time, whichever zone it is written in.
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(_channel, l.settingsReminder),
            iOS: const DarwinNotificationDetails(
              presentAlert: false,
              presentBanner: false,
              presentSound: false,
            ),
          ),
          // To the minute is not worth a special permission.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminder plan failed: $e');
    }
  }

  /// What would go off if the game were not opened again.
  @visibleForTesting
  List<Reminder> upcoming(AppLocalizations l) {
    final store = AppStore.instance;
    final now = store.clock();
    final streak = store.dailyStreak;
    final playedToday = store.dailyBestStars != null;
    final at = store.reminderMinutes;
    final result = <Reminder>[];
    for (final day in _days) {
      if (day == 0 && playedToday) continue;
      final when =
          DateTime(now.year, now.month, now.day + day, at ~/ 60, at % 60);
      if (!when.isAfter(now)) continue;
      // The streak is only alive until the first day that is missed.
      final streakEnds = playedToday ? 1 : 0;
      final (title, body) = day == streakEnds && streak >= 2
          ? (l.reminderStreakTitle(streak), l.reminderStreakBody)
          : result.length.isEven
              ? (l.reminderBoardTitle, l.reminderBoardBody)
              : (l.reminderGiftTitle, l.reminderGiftBody);
      result.add((at: when, title: title, body: body));
    }
    return result;
  }

  /// The language the app is showing, worked out without a screen.
  static Locale _language() {
    final chosen = AppStore.instance.localeCode;
    if (chosen != null) return Locale(chosen);
    return basicLocaleListResolution(
      WidgetsBinding.instance.platformDispatcher.locales,
      AppLocalizations.supportedLocales,
    );
  }
}
