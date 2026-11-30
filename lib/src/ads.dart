import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'remote_config_service.dart';

/// What a game allows. The service is shared; each game picks its own rules.
class AdPolicy {
  const AdPolicy({
    this.banner = true,
    this.rewarded = true,
    this.interstitial = true,
    this.rewardedInterstitial = false,
    this.interstitialMinLevel = 10,
    this.interstitialEvery = 3,
    this.interstitialMinGap = const Duration(seconds: 150),
  });

  /// Anchored banner under the screens (see [BannerSlot]).
  final bool banner;

  /// Opt-in rewarded ads (hints, double coins ...).
  final bool rewarded;

  /// Interstitial between games.
  final bool interstitial;

  /// Rewarded interstitial (opt-in, like rewarded). Off by default.
  final bool rewardedInterstitial;

  /// Interstitial only from this level, at most every N games and gap apart.
  final int interstitialMinLevel;
  final int interstitialEvery;
  final Duration interstitialMinGap;

  /// "Ads only between games": no banner, no rewarded, one interstitial.
  static const betweenGamesOnly = AdPolicy(banner: false, rewarded: false, interstitialMinLevel: 5);
}

/// What one ad impression was worth.
class AdRevenue {
  const AdRevenue({
    required this.format,
    required this.adUnitId,
    required this.value,
    required this.currency,
    this.source,
  });

  final String format;
  final String adUnitId;

  /// In [currency] units (not micros).
  final double value;
  final String currency;
  final String? source;
}

/// Ads for every game in the family.
///
/// Remote Config decides whether ads are on (`isEnable`) and which ad unit ids
/// to use, per platform (see [RemoteConfigService]). The default ids are
/// Google's public TEST ids; debug builds always use them, release builds use
/// the Remote Config ids when present.
///
/// ```dart
/// AdService.instance.init(
///   policy: const AdPolicy(),                       // or AdPolicy.betweenGamesOnly
///   gatherConsent: ConsentService.instance.gather,  // UMP + App Tracking
///   onAdShown: (type, placement) => analytics.adShown(type, placement),
/// );
/// ```
class AdService {
  AdService._();
  static final instance = AdService._();

  AdPolicy _policy = const AdPolicy();
  void Function(String type, String placement)? _onAdShown;
  void Function(AdRevenue revenue)? _onPaid;

  bool _supported = false;
  bool _adsEnabled = true;
  bool _started = false;

  /// False when Remote Config turned ads off (`isEnable: 0`).
  bool get isAdsEnabled => _adsEnabled;

  /// True once the SDK started on a phone (not desktop, web or tests).
  bool get supported => _supported;

  AdPolicy get policy => _policy;

  /// Changes the rules while the app runs, for example after Remote Config
  /// delivered new numbers.
  void updatePolicy(AdPolicy policy) => _policy = policy;

  final Completer<void> _ready = Completer<void>();

  /// Completes when the SDK and the Remote Config ids are ready.
  Future<void> get ready => _ready.future;

  /// Changes whenever a rewarded ad becomes ready or is used up.
  final ValueNotifier<bool> rewardedLoaded = ValueNotifier(false);

  /// Whether a "watch an ad" button should be offered now.
  ///
  /// Where ads cannot run (desktop, tests) and in debug builds the button is
  /// always offered so the flow can be tried.
  bool get canOfferReward {
    if (kDebugMode) return true;
    if (!_supported) return false;
    return !_adsEnabled || _rewardedAd != null;
  }

  String _rewardedAdUnitId = _isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-3940256099942544/5224354917';
  String _interstitialAdUnitId = _isIOS
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-3940256099942544/1033173712';
  String _rewardedIntAdUnitId = _isIOS
      ? 'ca-app-pub-3940256099942544/6978759866'
      : 'ca-app-pub-3940256099942544/5354046379';
  String _bannerAdUnitId = _isIOS ? 'ca-app-pub-3940256099942544/2934735716' : 'ca-app-pub-3940256099942544/6300978111';

  static bool get _isIOS => !kIsWeb && Platform.isIOS;
  static bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  RewardedAd? _rewardedAd;
  bool _isLoadingRewarded = false;
  Timer? _retryTimer;

  RewardedInterstitialAd? _rewardedIntAd;
  bool _isLoadingRewardedInt = false;
  Timer? _rewardedIntRetryTimer;

  InterstitialAd? _interstitialAd;
  bool _isLoadingInterstitial = false;
  Timer? _interstitialRetryTimer;
  DateTime? _lastInterstitial;

  /// Remote Config, consent, then the SDK and the first ads. Never throws.
  /// Call it once, without awaiting, so the game never waits on ads.
  ///
  /// [gatherConsent] shows the privacy messages and returns whether ads may be
  /// requested at all.
  Future<void> init({
    AdPolicy policy = const AdPolicy(),
    Future<bool> Function()? gatherConsent,
    void Function(String type, String placement)? onAdShown,
    void Function(AdRevenue revenue)? onPaid,
  }) async {
    _policy = policy;
    _onAdShown = onAdShown;
    _onPaid = onPaid;
    if (!_isMobile) {
      if (!_ready.isCompleted) _ready.complete();
      return;
    }
    if (_started) return;
    _started = true;
    try {
      await RemoteConfigService.instance.setUpRemoteConfig();
      await _loadAdConfiguration();
      if (gatherConsent != null && !await gatherConsent()) {
        // No consent to request ads: try again on the next launch.
        return;
      }
      await MobileAds.instance.initialize();
      _supported = true;
      if (_policy.rewarded) _loadRewardedAd();
      if (_policy.interstitial) _loadInterstitialAd();
      if (_policy.rewardedInterstitial) _loadRewardedInterstitialAd();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
  }

  Future<void> _loadAdConfiguration() async {
    try {
      final remoteData = await RemoteConfigService.instance.getConfigDataByKey(key: 'ads');
      final platformData = remoteData?[_isIOS ? 'ios' : 'android'];
      if (platformData == null) return;
      _adsEnabled = (platformData['isEnable'] ?? 1) == 1;
      // Debug builds keep the test ids so real units are never tapped by mistake.
      if (kDebugMode) return;
      String? pick(String key) {
        final v = platformData[key]?.toString().trim();
        return (v == null || v.isEmpty) ? null : v;
      }

      _rewardedAdUnitId = pick('rewarded') ?? _rewardedAdUnitId;
      _interstitialAdUnitId = pick('interstitial') ?? _interstitialAdUnitId;
      _bannerAdUnitId = pick('banner') ?? _bannerAdUnitId;
      _rewardedIntAdUnitId = pick('rewardedInt') ?? _rewardedIntAdUnitId;
    } catch (e) {
      debugPrint('Error loading ad configuration: $e');
    }
  }

  OnPaidEventCallback _paid(String format, String adUnitId) => (ad, valueMicros, precision, currencyCode) {
    _onPaid?.call(AdRevenue(format: format, adUnitId: adUnitId, value: valueMicros / 1000000, currency: currencyCode));
  };

  // ------------------------------------------------------------ banner

  /// A banner for [size], or null when banners/ads are off.
  BannerAd? createBannerAd({AdSize size = AdSize.banner, required BannerAdListener listener}) {
    if (!_supported || !_adsEnabled || !_policy.banner) return null;
    return BannerAd(
      size: size,
      adUnitId: _bannerAdUnitId,
      listener: BannerAdListener(
        onAdLoaded: listener.onAdLoaded,
        onAdFailedToLoad: listener.onAdFailedToLoad,
        onPaidEvent: _paid('banner', _bannerAdUnitId),
      ),
      request: const AdRequest(),
    );
  }

  // ------------------------------------------------------------ rewarded

  void _loadRewardedAd() {
    if (!_supported || !_adsEnabled || !_policy.rewarded || _isLoadingRewarded || _rewardedAd != null) return;
    _isLoadingRewarded = true;
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.onPaidEvent = _paid('rewarded', _rewardedAdUnitId);
          _rewardedAd = ad;
          _isLoadingRewarded = false;
          _retryTimer?.cancel();
          rewardedLoaded.value = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded ad failed to load: $error');
          _rewardedAd = null;
          _isLoadingRewarded = false;
          rewardedLoaded.value = false;
          _retryTimer?.cancel();
          _retryTimer = Timer(const Duration(seconds: 45), _loadRewardedAd);
        },
      ),
    );
  }

  /// Shows a rewarded ad. Completes with true if the reward was earned.
  ///
  /// Where ads do not run (desktop, web, tests) the reward is granted in debug
  /// builds only. If ads are off in Remote Config the reward is granted. In
  /// debug builds it is also granted when no ad is ready, to test end to end.
  Future<bool> showRewarded(String placement) async {
    if (!_supported) return kDebugMode;
    if (!_adsEnabled) return true;
    final ad = _rewardedAd;
    if (ad == null) {
      _loadRewardedAd();
      return kDebugMode;
    }
    _rewardedAd = null;
    rewardedLoaded.value = false;
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadRewardedAd();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadRewardedAd();
        if (!done.isCompleted) done.complete(false);
      },
    );
    _onAdShown?.call('rewarded', placement);
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }

  // ------------------------------------------------------------ rewarded interstitial

  void _loadRewardedInterstitialAd() {
    if (!_supported || !_adsEnabled || !_policy.rewardedInterstitial || _isLoadingRewardedInt || _rewardedIntAd != null) {
      return;
    }
    _isLoadingRewardedInt = true;
    RewardedInterstitialAd.load(
      adUnitId: _rewardedIntAdUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.onPaidEvent = _paid('rewarded_interstitial', _rewardedIntAdUnitId);
          _rewardedIntAd = ad;
          _isLoadingRewardedInt = false;
          _rewardedIntRetryTimer?.cancel();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded interstitial failed to load: $error');
          _rewardedIntAd = null;
          _isLoadingRewardedInt = false;
          _rewardedIntRetryTimer?.cancel();
          _rewardedIntRetryTimer = Timer(const Duration(seconds: 45), _loadRewardedInterstitialAd);
        },
      ),
    );
  }

  /// Shows a rewarded interstitial. Same rules as [showRewarded]; the result
  /// is known only after the ad is closed.
  Future<bool> showRewardedInterstitial(String placement) async {
    if (!_supported) return kDebugMode;
    if (!_adsEnabled) return true;
    final ad = _rewardedIntAd;
    if (ad == null) {
      _loadRewardedInterstitialAd();
      return kDebugMode;
    }
    _rewardedIntAd = null;
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadRewardedInterstitialAd();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadRewardedInterstitialAd();
        if (!done.isCompleted) done.complete(false);
      },
    );
    _onAdShown?.call('rewarded_interstitial', placement);
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }

  // ------------------------------------------------------------ interstitial

  void _loadInterstitialAd() {
    if (!_supported || !_adsEnabled || !_policy.interstitial || _isLoadingInterstitial || _interstitialAd != null) {
      return;
    }
    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.onPaidEvent = _paid('interstitial', _interstitialAdUnitId);
          _interstitialAd = ad;
          _isLoadingInterstitial = false;
          _interstitialRetryTimer?.cancel();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: $error');
          _interstitialAd = null;
          _isLoadingInterstitial = false;
          _interstitialRetryTimer?.cancel();
          _interstitialRetryTimer = Timer(const Duration(seconds: 60), _loadInterstitialAd);
        },
      ),
    );
  }

  /// Whether to show an interstitial now, by the game's [AdPolicy].
  bool shouldShowInterstitial({
    required int level,
    required int levelsSince,
    required bool removeAds,
    required bool firstSession,
    DateTime? now,
  }) =>
      _policy.interstitial &&
      _adsEnabled &&
      !removeAds &&
      !firstSession &&
      level >= _policy.interstitialMinLevel &&
      levelsSince >= _policy.interstitialEvery &&
      (_lastInterstitial == null ||
          (now ?? DateTime.now()).difference(_lastInterstitial!) >= _policy.interstitialMinGap);

  /// Shows an interstitial if one is ready. Completes when it is closed.
  Future<bool> showInterstitial(String placement) async {
    final ad = _interstitialAd;
    if (!_supported || !_adsEnabled || !_policy.interstitial || ad == null) {
      _loadInterstitialAd();
      return false;
    }
    _interstitialAd = null;
    final done = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        // The gap counts from the moment the player is back in the game.
        _lastInterstitial = DateTime.now();
        _loadInterstitialAd();
        if (!done.isCompleted) done.complete(true);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadInterstitialAd();
        if (!done.isCompleted) done.complete(false);
      },
    );
    _onAdShown?.call('interstitial', placement);
    await ad.show();
    return done.future;
  }
}
