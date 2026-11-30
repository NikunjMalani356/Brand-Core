import 'dart:convert';
import 'dart:io' show Platform;

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'connectivity_service.dart';

/// Firebase Remote Config shared by all games. Firebase must be initialised
/// by the game first; if it is not, everything here quietly returns defaults.
///
/// All values live in ONE console parameter called `data` (a JSON string):
/// ```json
/// {
///   "ads": {
///     "android": {"isEnable": 1, "rewarded": "...", "interstitial": "...", "banner": "..."},
///     "ios":     {"isEnable": 1, "rewarded": "...", "interstitial": "...", "banner": "..."}
///   }
/// }
/// ```
/// Read one section with [section] (at once, from the last values fetched) or
/// [getConfigDataByKey]. App updates use a second parameter, `update_info`
/// (see [getUpdateInfo]).
class RemoteConfigService {
  RemoteConfigService._privateConstructor();

  static final RemoteConfigService instance = RemoteConfigService._privateConstructor();

  Future<void>? _setup;

  /// Fetches the newest values once per app run. Never throws. Callers that
  /// arrive while it runs wait for the same fetch.
  Future<void> setUpRemoteConfig() => _setup ??= _fetch();

  Future<void> _fetch() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          // Release builds must not ask the server on every launch.
          minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      );
      await remoteConfig.ensureInitialized();
      if (!await ConnectivityService.instance.checkConnection()) {
        // Offline: keep what was fetched earlier, and try again next time.
        _setup = null;
        return;
      }
      await remoteConfig.fetchAndActivate();
    } catch (e) {
      debugPrint('Error fetching remote config: $e');
    }
  }

  /// One section of the `data` JSON from the values already on the phone, or
  /// null. Works offline and never waits.
  Map<String, dynamic>? section(String key, {String baseKey = 'data'}) {
    try {
      final value = decodeSection(FirebaseRemoteConfig.instance.getString(baseKey), key);
      return value is Map<String, dynamic> ? value : null;
    } catch (_) {
      return null;
    }
  }

  /// The value of [key] inside a JSON string, or null when it is not there.
  static Object? decodeSection(String raw, String key) {
    if (raw.trim().isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      return json is Map<String, dynamic> ? json[key] : null;
    } on FormatException catch (e) {
      debugPrint('Remote Config data is not valid JSON: $e');
      return null;
    }
  }

  /// One section of the `data` JSON (or of [baseKey]'s JSON), or null.
  Future<dynamic> getConfigDataByKey({required String key, String? baseKey}) async {
    try {
      return decodeSection(FirebaseRemoteConfig.instance.getString(baseKey ?? 'data'), key);
    } catch (e) {
      debugPrint('Error in getConfigDataByKey: $e');
      return null;
    }
  }

  /// The update rule for this platform when the installed app is older than
  /// its `app_version`, else null (up to date, offline, or no config).
  ///
  /// Console parameter `update_info`:
  /// ```json
  /// {"android": {"update_type": "soft|force|none", "app_version": "1.2.0"},
  ///  "ios":     {"update_type": "none", "app_version": "1.2.0"}}
  /// ```
  /// The game shows its own dialog from the returned map (extra keys such as
  /// a message or store link pass through) and blocks on `update_type == 'force'`.
  Future<Map<String, dynamic>?> getUpdateInfo() async {
    try {
      if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return null;
      if (!await ConnectivityService.instance.checkConnection()) return null;
      final raw = FirebaseRemoteConfig.instance.getString('update_info');
      if (raw.trim().isEmpty) return null;
      final Map<String, dynamic> all = jsonDecode(raw);
      final platform = all[Platform.isAndroid ? 'android' : 'ios'];
      if (platform is! Map<String, dynamic> || platform['update_type'] == 'none') return null;
      final installed = (await PackageInfo.fromPlatform()).version;
      return isVersionOlder(installed, platform['app_version'].toString()) ? platform : null;
    } catch (e) {
      debugPrint('Error in getUpdateInfo: $e');
      return null;
    }
  }

  /// True when version [a] is older than [b] (compared part by part, so
  /// 1.10.0 is newer than 1.9.0).
  @visibleForTesting
  static bool isVersionOlder(String a, String b) {
    List<int> parts(String v) => v.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final x = parts(a), y = parts(b);
    for (var i = 0; i < 3; i++) {
      final p = i < x.length ? x[i] : 0, q = i < y.length ? y[i] : 0;
      if (p != q) return p < q;
    }
    return false;
  }
}
