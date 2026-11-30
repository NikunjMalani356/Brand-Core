import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Privacy messages before the first ad request: Google's UMP form (GDPR and
/// US states) and, on iOS, the App Tracking Transparency prompt.
///
/// Create the messages in AdMob → Privacy & messaging, or no form appears.
/// Pass [gather] to `AdService.instance.init(gatherConsent: ...)`.
class ConsentService {
  ConsentService._();
  static final instance = ConsentService._();

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Shows whatever must be shown and returns whether ads may be requested.
  /// Never throws.
  Future<bool> gather() async {
    if (!_isMobile) return false;
    await _showConsentFormIfRequired();
    if (Platform.isIOS) await _askToTrack();
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (e) {
      debugPrint('Consent check failed: $e');
      return false;
    }
  }

  Future<void> _showConsentFormIfRequired() async {
    try {
      final updated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          if (!updated.isCompleted) updated.complete(true);
        },
        (error) {
          debugPrint('Consent info update failed: ${error.message}');
          if (!updated.isCompleted) updated.complete(false);
        },
      );
      // The time limit covers the network call only, never the form: the
      // player may take as long as they like to read it.
      final ok = await updated.future.timeout(const Duration(seconds: 8), onTimeout: () => false);
      if (!ok) return;
      final closed = Completer<void>();
      await ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) debugPrint('Consent form failed: ${error.message}');
        if (!closed.isCompleted) closed.complete();
      });
      await closed.future;
    } catch (e) {
      debugPrint('Consent failed: $e');
    }
  }

  Future<void> _askToTrack() async {
    try {
      if (await AppTrackingTransparency.trackingAuthorizationStatus != TrackingStatus.notDetermined) return;
      // iOS ignores the request while the app is still becoming active.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await AppTrackingTransparency.requestTrackingAuthorization();
    } catch (e) {
      debugPrint('Tracking prompt failed: $e');
    }
  }

  /// True when settings must offer a "Privacy choices" row.
  Future<bool> privacyOptionsRequired() async {
    if (!_isMobile) return false;
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (e) {
      debugPrint('Privacy options check failed: $e');
      return false;
    }
  }

  Future<void> showPrivacyOptions() async {
    if (!_isMobile) return;
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) debugPrint('Privacy options form failed: ${error.message}');
      });
    } catch (e) {
      debugPrint('Privacy options failed: $e');
    }
  }
}
