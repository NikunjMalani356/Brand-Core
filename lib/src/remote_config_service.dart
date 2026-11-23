import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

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
/// Read one section with [getConfigDataByKey] (`key: 'ads'`).
class RemoteConfigService {
  RemoteConfigService._privateConstructor();

  static final RemoteConfigService instance = RemoteConfigService._privateConstructor();

  Future<void> setUpRemoteConfig() async {
    try {
      if (!await ConnectivityService.instance.checkConnection()) return;
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(fetchTimeout: Duration.zero, minimumFetchInterval: Duration.zero),
      );
      await remoteConfig.ensureInitialized();
      await remoteConfig.fetchAndActivate();
    } catch (e) {
      debugPrint('Error fetching remote config: $e');
    }
  }

  /// One section of the `data` JSON (or of [baseKey]'s JSON), or null.
  Future<dynamic> getConfigDataByKey({required String key, String? baseKey}) async {
    try {
      if (!await ConnectivityService.instance.checkConnection()) return null;
      final raw = FirebaseRemoteConfig.instance.getString(baseKey ?? 'data');
      if (raw.trim().isEmpty) return null;
      final Map<String, dynamic> json = jsonDecode(raw);
      return json[key];
    } catch (e) {
      debugPrint('Error in getConfigDataByKey: $e');
      return null;
    }
  }
}
