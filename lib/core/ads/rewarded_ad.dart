import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// One rewarded ad; resolves true only when the reward was earned.
/// Never throws and never unlocks on failure or dismissal.
class RewardedAds {
  RewardedAds._();

  static Future<bool> show() async {
    if (kIsWeb || !AdConfig.rewardedUsable || Billing.isPro.value) {
      return false;
    }
    if (!AdsInit.adsReady.value) {
      try {
        await AdsInit.whenReady().timeout(const Duration(seconds: 10));
      } catch (_) {
        return false;
      }
      if (!AdsInit.adsReady.value) return false;
    }
    final done = Completer<bool>();
    var earned = false;
    void finish(bool value) {
      if (!done.isCompleted) done.complete(value);
    }

    try {
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: AdConfig.nonPersonalized,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                AdsInit.lastFullscreenDismissedAt = DateTime.now();
                ad.dispose();
                finish(earned);
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                finish(false);
              },
            );
            ad.show(
              onUserEarnedReward: (_, _) {
                earned = true;
              },
            );
          },
          onAdFailedToLoad: (error) => finish(false),
        ),
      );
    } catch (e) {
      debugPrint('Ads: rewarded threw $e');
      finish(false);
    }
    return done.future;
  }
}
