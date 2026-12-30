import 'package:flutter/foundation.dart';

/// What this app sells: Pro for the renovation ledger.
///
/// Free is generous and totals are always visible: 1 project and 50
/// entries (the worked example never counts), with a rewarded ad adding
/// 10 more entries. Pro removes the limits and every ad, and unlocks
/// unlimited projects, entries and exports.
///
/// The RevenueCat SDK key comes from the build (RC_ANDROID_KEY /
/// RC_IOS_KEY, the same defines the rest of the fleet uses). No key in
/// this file: an empty key leaves billing unconfigured, which fails
/// closed (paid content stays locked, free content stays open).
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';
  static const String discountOfferingId = 'discount';

  /// Fleet naming: `pro_<period>` on Google Play, and the same id behind
  /// the bundle prefix on the App Store. Billing matches either shape.
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String yearlyDiscount = 'pro_yearly_discount';
  static const String lifetime = 'pro_lifetime';
  static const String lifetimeDiscount = 'pro_lifetime_discount';

  static const List<String> productIds = [monthly, yearly, lifetime];
  static const List<String> discountProductIds = [
    yearlyDiscount,
    lifetimeDiscount,
  ];

  /// Reference prices (USD) the store products are created with. The
  /// paywall always shows the live store price when the store answers;
  /// these are only the documented creation prices.
  static const Map<String, double> referencePricesUsd = {
    monthly: 7.99,
    yearly: 39.99,
    yearlyDiscount: 27.99,
    lifetime: 59.99,
    lifetimeDiscount: 44.99,
  };

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');

  static String get revenueCatApiKeyAndroid => _androidDefine.trim();
  static String get revenueCatApiKeyIos => _iosDefine.trim();

  static String get revenueCatApiKey =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? revenueCatApiKeyIos
          : revenueCatApiKeyAndroid;
}
