import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads.dart';
import 'theme.dart';

/// Standard 320 × 50 banner pinned to the bottom of a screen.
///
/// Takes no space where ads are not available (desktop, web, tests), when ads
/// or banners are off ([AdService], Remote Config, [AdPolicy]), when
/// [removeAds] is true, or after a load failure. Once the banner is created
/// its 50 px are reserved, so the screen does not jump when the ad appears.
///
/// ```dart
/// Scaffold(
///   bottomNavigationBar: BannerSlot(removeAds: progress.removeAds),
/// )
/// ```
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key, this.removeAds = false, this.color});

  /// True once the player bought "Remove Ads" (and in the ad-free first
  /// session). No ad is requested while this is true.
  final bool removeAds;

  /// Background behind the banner. Defaults to the palette's surface colour.
  final Color? color;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (_supported && !widget.removeAds) _load();
  }

  @override
  void didUpdateWidget(BannerSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.removeAds) {
      _ad?.dispose();
      _ad = null;
      _loaded = false;
    } else if (oldWidget.removeAds && _supported && _ad == null) {
      _load();
    }
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    // Wait for consent, Remote Config (ads on/off) and the ad unit id.
    await AdService.instance.ready;
    _loading = false;
    if (!mounted || widget.removeAds || _ad != null) return;
    final ad = AdService.instance.createBannerAd(
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    setState(() => _ad = ad);
    ad?.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (widget.removeAds || ad == null) return const SizedBox.shrink();
    return ColoredBox(
      color: widget.color ?? C.surface,
      child: SizedBox(
        width: double.infinity,
        height: ad.size.height.toDouble(),
        child: _loaded
            ? Center(
                child: SizedBox(
                  width: ad.size.width.toDouble(),
                  child: AdWidget(ad: ad),
                ),
              )
            : null,
      ),
    );
  }
}
