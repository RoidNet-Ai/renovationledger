/// Central app configuration. Every app-wide value flows through here.
class AppConfig {
  AppConfig._();

  static const String packageName = 'com.roidnet.renovationledger';
  static const String packageSuffix = 'renovationledger';
  static const String appNameEn = 'Renovation Budget Ledger';
  static const String appNameAr = 'دفتر ميزانية الترميم';
  static const String developerName = 'RoidNet';
  static const String version = '1.1.0';

  static const String websiteUrl = 'https://roidnet.com';
  static const String privacyPolicyUrl =
      'https://roidnet.com/links/app-privacy.html';
  static const String termsOfUseUrl =
      'https://roidnet.com/links/app-terms.html';

  /// In-app contact: a WhatsApp button only. The number is never displayed
  /// as text in the UI, screenshots or store assets (owner rule).
  static const String whatsappNumber = '963933025098';

  static const String supportEmail = 'info@roidnet.com';

  static String get supportEmailUrl =>
      'mailto:$supportEmail?subject=${Uri.encodeComponent('$appNameEn support')}';

  /// Contact by market (owner rule 2026-12-18): Arabic UI gets the WhatsApp
  /// button with the development-services message; English UI leads with
  /// support email and WhatsApp is only a secondary support route, never
  /// selling development services. The number is never shown as text.
  static String whatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final message = isArabic
        ? 'السلام عليكم، أرغب بتطوير تطبيقات، وأنا قادم من تطبيق $appNameAr.'
        : 'Hello, I need help with the $appNameEn app.';
    return 'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}';
  }

  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
  static String get appStoreSearchUrl =>
      'https://apps.apple.com/search?term=${Uri.encodeComponent(appNameEn)}';
}
