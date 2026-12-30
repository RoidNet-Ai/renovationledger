import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// Interstitial at a natural break (after a save or an export), capped;
/// app-open only on warm resume after 15s away, never cold start,
/// 4-hour expiry, 30s cooldown after any fullscreen ad. Pro gets
/// neither. Never inside a wizard, never mid-task.
class FullscreenAds {
  FullscreenAds._();

  static InterstitialAd? _interstitial;
  static AppOpenAd? _appOpen;
  static DateTime? _appOpenLoadedAt;
  static DateTime? _lastInterstitialShownAt;
  static bool _showing = false;

  static bool get _eligible =>
      !kIsWeb &&
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !Billing.isPro.value;

  static void preload() {
    if (!_eligible) return;
    _loadInterstitial();
    _loadAppOpen();
  }

  static void _loadInterstitial() {
    if (_interstitial != null || !_eligible || !AdConfig.interstitialUsable) {
      return;
    }
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: AdConfig.nonPersonalized,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) =>
            debugPrint('Ads: interstitial load failed ${error.code}'),
      ),
    );
  }

  static void _loadAppOpen() {
    if (_appOpen != null || !_eligible || !AdConfig.appOpenUsable) return;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenUnitId,
      request: AdConfig.nonPersonalized,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (error) =>
            debugPrint('Ads: appOpen load failed ${error.code}'),
      ),
    );
  }

  static void maybeShowInterstitial() {
    if (!_eligible || _showing) return;
    final last = _lastInterstitialShownAt;
    if (last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 3)) {
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _showing = true;
    _lastInterstitialShownAt = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        AdsInit.lastFullscreenDismissedAt = DateTime.now();
        _showing = false;
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showing = false;
        ad.dispose();
        _loadInterstitial();
      },
    );
    ad.show();
  }

  static void maybeShowAppOpen(Duration backgroundFor) {
    if (!_eligible || _showing) return;
    if (backgroundFor < const Duration(seconds: 15)) return;
    final dismissed = AdsInit.lastFullscreenDismissedAt;
    if (dismissed != null &&
        DateTime.now().difference(dismissed) < const Duration(seconds: 30)) {
      return;
    }
    final ad = _appOpen;
    final loadedAt = _appOpenLoadedAt;
    if (ad == null || loadedAt == null) {
      _loadAppOpen();
      return;
    }
    if (DateTime.now().difference(loadedAt) > const Duration(hours: 4)) {
      ad.dispose();
      _appOpen = null;
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        AdsInit.lastFullscreenDismissedAt = DateTime.now();
        _showing = false;
        ad.dispose();
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showing = false;
        ad.dispose();
        _loadAppOpen();
      },
    );
    ad.show();
  }
}
