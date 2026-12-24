import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

/// What there is to tell the player about updates.
enum UpdateOffer {
  none,

  /// A newer version is on the store.
  update,

  /// Android has a newer version downloaded, and needs a restart to use it.
  restart,
}

/// Tells the player when a newer version is on the store.
///
/// The two platforms need different machinery. Play has a proper API for this,
/// so Android gets Google's own flexible update flow — it downloads in the
/// background and never blocks play. Apple has no equivalent, so iOS compares
/// against the version in the public iTunes lookup and offers to open the App
/// Store.
///
/// Nothing here is ever forced. The app is fully playable offline and an
/// update it cannot install is not a reason to lock someone out of a puzzle.
class UpdateService {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  static const _keyLastPrompt = 'update_prompted_at';

  /// After "Later", the same question waits this long.
  static const _quietDays = 3;

  /// Stands in for the network under test.
  @visibleForTesting
  http.Client? client;

  /// The version waiting on the App Store and the one that is installed. Null
  /// on Android, where Play does not tell the version's name.
  String? available, installed;

  /// Whether an update is downloaded and waiting for a restart. The player can
  /// put it off until the next launch.
  bool restartWaiting = false;

  bool _flexible = false;

  static bool get _android => defaultTargetPlatform == TargetPlatform.android;

  /// Checks quietly in the background. Never throws: no network, a store that
  /// has not published yet, a device with no Play Services — all of it just
  /// means no prompt.
  Future<UpdateOffer> check() async {
    if (AppConfig.screenshotMode) return UpdateOffer.none;
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt(_keyLastPrompt);
      final quiet = last != null &&
          DateTime.now().millisecondsSinceEpoch - last <
              const Duration(days: _quietDays).inMilliseconds;

      if (_android) {
        final info = await InAppUpdate.checkForUpdate();
        // Already on the phone: worth a word however recent the last one was.
        if (info.installStatus == InstallStatus.downloaded) {
          restartWaiting = true;
          return UpdateOffer.restart;
        }
        _flexible = info.flexibleUpdateAllowed;
        return !quiet &&
                info.updateAvailability == UpdateAvailability.updateAvailable
            ? UpdateOffer.update
            : UpdateOffer.none;
      }
      if (quiet || defaultTargetPlatform != TargetPlatform.iOS) {
        return UpdateOffer.none;
      }

      final info = await PackageInfo.fromPlatform();
      final latest = await _latestOnAppStore(info.packageName);
      if (latest == null || !isNewer(latest, info.version)) {
        return UpdateOffer.none;
      }
      available = latest;
      installed = info.version;
      return UpdateOffer.update;
    } catch (e) {
      debugPrint('Update check failed: $e');
      return UpdateOffer.none;
    }
  }

  /// Records that the player has been asked, whatever the answer was.
  Future<void> asked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastPrompt, DateTime.now().millisecondsSinceEpoch);
  }

  /// Starts the update: Play's in-app flow on Android, the store page anywhere
  /// that is not possible.
  ///
  /// On Android this comes back once the update is downloaded, which can take
  /// minutes. True if it now only needs a [restart].
  Future<bool> start() async {
    try {
      if (_android && _flexible) {
        final result = await InAppUpdate.startFlexibleUpdate();
        return restartWaiting = result == AppUpdateResult.success;
      }
      await launchUrl(
        Uri.parse(_android ? AppConfig.playStoreUrl : AppConfig.appStoreUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Update start failed: $e');
    }
    return false;
  }

  /// Closes the app, installs what was downloaded, and opens it again.
  void restart() {
    restartWaiting = false;
    // It does not come back from this unless it fails.
    unawaited(
      InAppUpdate.completeFlexibleUpdate().catchError(
        (Object e) => debugPrint('Update restart failed: $e'),
      ),
    );
  }

  Future<String?> _latestOnAppStore(String bundleId) async {
    final uri = Uri.parse('https://itunes.apple.com/lookup?bundleId=$bundleId');
    final res = await (client?.get(uri) ?? http.get(uri))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;
    return (results.first as Map)['version'] as String?;
  }

  /// Compares dotted versions a segment at a time. "1.10.0" is newer than
  /// "1.9.0", which a string comparison would get backwards.
  @visibleForTesting
  static bool isNewer(String candidate, String current) {
    final a = candidate.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final b = current.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    for (var i = 0; i < (a.length > b.length ? a.length : b.length); i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}
