import 'package:get/get.dart';

import 'ads.dart';
import 'analytics.dart';
import 'consent.dart';
import 'key_value_store.dart';

/// WHEN a level game shows ads. Screens call this, never [AdService].
///
/// Rules: an interstitial only between a finished level and the next one
/// ([beforeNextLevel]), never during play; nothing in the first session; the
/// numbers come from the game's [AdPolicy] (and so from Remote Config).
class AdsManager extends GetxService {
  AdsManager({required this.store, required this.removeAds, required this.firstSession, AdService? ads})
    : ads = ads ?? AdService.instance;

  final KeyValueStore store;

  /// True once the player owns "Remove Ads".
  final bool Function() removeAds;

  /// True during the very first session, which stays free of ads.
  final bool Function() firstSession;

  final AdService ads;

  static const _kSince = 'brand_levels_since_interstitial';

  /// Levels finished since the last interstitial. Saved, so closing the app
  /// does not reset it.
  int get levelsSince => (store.read(_kSince) as num?)?.toInt() ?? 0;

  /// Show a "watch an ad" button only while this is true.
  late final RxBool rewardedReady = ads.canOfferReward.obs;

  bool get showBanner => !removeAds() && !firstSession();

  bool _started = false;

  /// Consent, SDK and first ads. Does nothing in the first session unless
  /// [evenInFirstSession] is true (to load ads early for the next one).
  Future<void> start({required AdPolicy policy, bool alsoAdImpression = false}) async {
    if (_started) {
      ads.updatePolicy(policy);
      return;
    }
    _started = true;
    ads.rewardedLoaded.addListener(_syncRewarded);
    await ads.init(
      policy: policy,
      gatherConsent: ConsentService.instance.gather,
      onAdShown: (type, placement) => AnalyticsService.instance.adShown(type, placement),
      onPaid: (revenue) => AnalyticsService.instance.adPaid(revenue, alsoAdImpression: alsoAdImpression),
    );
    _syncRewarded();
  }

  void _syncRewarded() => rewardedReady.value = ads.canOfferReward;

  /// Call once for every level the player finishes.
  void levelFinished() => store.write(_kSince, levelsSince + 1);

  /// Call when the player taps "Next" after finishing [level]. Completes when
  /// the ad is closed, or at once when no ad is due.
  Future<bool> beforeNextLevel(int level) async {
    final due = ads.shouldShowInterstitial(
      level: level,
      levelsSince: levelsSince,
      removeAds: removeAds(),
      firstSession: firstSession(),
    );
    if (!due) return false;
    final shown = await ads.showInterstitial('next_level');
    if (shown) store.write(_kSince, 0);
    return shown;
  }

  /// A rewarded ad the player asked for. True when the reward was earned.
  Future<bool> rewarded(String placement) async {
    final earned = await ads.showRewarded(placement);
    _syncRewarded();
    return earned;
  }

  @override
  void onClose() {
    ads.rewardedLoaded.removeListener(_syncRewarded);
    super.onClose();
  }
}
