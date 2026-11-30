import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'ads.dart';

/// The events every game of the family logs, with one spelling.
///
/// Nothing is sent until [enabled] is true (set it after Firebase started), so
/// a game without Firebase files still runs.
class AnalyticsService {
  AnalyticsService._();
  static final instance = AnalyticsService._();

  bool enabled = false;

  /// Tests set this to see what would be sent.
  @visibleForTesting
  void Function(String name, Map<String, Object> parameters)? testSink;

  /// Logs one event. Null parameters are dropped and booleans become 1 / 0,
  /// because Firebase only takes text and numbers.
  Future<void> log(String name, [Map<String, Object?> parameters = const {}]) async {
    final clean = <String, Object>{};
    for (final entry in parameters.entries) {
      final value = entry.value;
      if (value == null) continue;
      clean[entry.key] = value is bool ? (value ? 1 : 0) : value;
    }
    testSink?.call(name, clean);
    if (!enabled) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: clean.isEmpty ? null : clean);
    } catch (e) {
      debugPrint('Analytics $name failed: $e');
    }
  }

  Future<void> setUserProperty(String name, String value) async {
    if (!enabled) return;
    try {
      await FirebaseAnalytics.instance.setUserProperty(name: name, value: value);
    } catch (e) {
      debugPrint('Analytics property $name failed: $e');
    }
  }

  Future<void> levelStart(int level, {required String mode, required String difficulty}) =>
      log('level_start', {'level': level, 'mode': mode, 'difficulty': difficulty});

  Future<void> levelComplete(
    int level, {
    required String mode,
    required String difficulty,
    required int stars,
    required int moves,
    required int seconds,
  }) => log('level_complete', {
    'level': level,
    'mode': mode,
    'difficulty': difficulty,
    'stars': stars,
    'moves': moves,
    'seconds': seconds,
  });

  Future<void> levelFail(int level, {required String mode, required String difficulty, required int seconds}) =>
      log('level_fail', {'level': level, 'mode': mode, 'difficulty': difficulty, 'seconds': seconds});

  /// [booster] is for example `hint`, `undo` or `heart`; [paidWith] is
  /// `free`, `coins` or `ad`.
  Future<void> boosterUsed(String booster, {required int level, required String paidWith}) =>
      log('booster_used', {'booster': booster, 'level': level, 'paid_with': paidWith});

  Future<void> adShown(String type, String placement) => log('ad_shown', {'ad_type': type, 'placement': placement});

  /// Revenue of one ad impression.
  ///
  /// It is logged as `ad_paid`. When AdMob is linked to Firebase, Google
  /// already records `ad_impression` by itself, so [alsoAdImpression] should
  /// only be true for apps that are NOT linked, or revenue is counted twice.
  Future<void> adPaid(AdRevenue revenue, {bool alsoAdImpression = false}) async {
    await log('ad_paid', {
      'ad_platform': 'admob',
      'ad_format': revenue.format,
      'ad_unit_name': revenue.adUnitId,
      'value': revenue.value,
      'currency': revenue.currency,
    });
    if (!alsoAdImpression || !enabled) return;
    try {
      await FirebaseAnalytics.instance.logAdImpression(
        adPlatform: 'admob',
        adFormat: revenue.format,
        adUnitName: revenue.adUnitId,
        value: revenue.value,
        currency: revenue.currency,
      );
    } catch (e) {
      debugPrint('Analytics ad_impression failed: $e');
    }
  }

  Future<void> iapPurchase(String productId, {required bool restored}) =>
      log('iap_purchase', {'product_id': productId, 'restored': restored});

  Future<void> dailyChallengeComplete({required int day, required int stars, required int streak}) =>
      log('daily_challenge_complete', {'day': day, 'stars': stars, 'streak': streak});

  Future<void> streakDay(int streak) => log('streak_day', {'streak': streak});

  Future<void> crossPromoClick(String gameId, {required String placement}) =>
      log('cross_promo_click', {'game': gameId, 'placement': placement});

  Future<void> tutorialComplete() => log('tutorial_complete');
}
