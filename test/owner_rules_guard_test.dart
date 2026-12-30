import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:renovationledger/core/billing.dart';
import 'package:renovationledger/core/double_back_exit.dart';
import 'package:renovationledger/core/iap_config.dart';
import 'package:renovationledger/core/l10n.dart';
import 'package:renovationledger/data/store.dart';

/// Owner rules that must never regress (2026-12-15 to 2026-12-30).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Latin digits only in both string tables', () {
    for (final table in baseStrings.values) {
      for (final value in table.values) {
        expect(
          RegExp(r'[\u0660-\u0669]').hasMatch(value),
          isFalse,
          reason: 'Arabic-Indic digit in "$value"',
        );
      }
    }
  });

  test('double-back exit: notice first, exit on second press in 2s', () {
    final exit = DoubleBackExit();
    final t0 = DateTime(2026, 12, 30, 12);
    expect(exit.registerPress(t0), isFalse);
    expect(exit.registerPress(t0.add(const Duration(seconds: 1))), isTrue);
    expect(exit.registerPress(t0.add(const Duration(seconds: 5))), isFalse);
    expect(exit.registerPress(t0.add(const Duration(seconds: 9))), isFalse);
    final shell = File('lib/app.dart').readAsStringSync();
    expect(shell.contains('PopScope'), isTrue);
    expect(shell.contains('exitNotice'), isTrue);
    expect(baseStrings['ar']!['exitNotice'], 'اضغط مرة ثانية للخروج');
    expect(baseStrings['en']!['exitNotice'], 'Press back again to exit');
  });

  test('no template residue words in lib, ios or android', () {
    final banned = ['mileage', 'odometer', 'vehicle'];
    for (final dir in ['lib', 'ios/Runner', 'android/app/src/main']) {
      for (final file in Directory(dir)
          .listSync(recursive: true)
          .whereType<File>()) {
        if (!RegExp(r'\.(dart|plist|xml|kt|swift)$').hasMatch(file.path)) {
          continue;
        }
        final text = file.readAsStringSync().toLowerCase();
        for (final word in banned) {
          expect(text.contains(word), isFalse,
              reason: '$word residue in ${file.path}');
        }
        expect(RegExp(r'\btrips?\b').hasMatch(text), isFalse,
            reason: 'trip residue in ${file.path}');
      }
    }
  });

  test('contact by market and legal links are wired', () {
    final config = File('lib/core/app_config.dart').readAsStringSync();
    expect(config.contains('info@roidnet.com'), isTrue);
    expect(
        config.contains('https://roidnet.com/links/app-privacy.html'), isTrue);
    expect(config.contains('https://roidnet.com/links/app-terms.html'), isTrue);
    final settings = File('lib/ui/settings_page.dart').readAsStringSync();
    expect(settings.contains('whatsappUrl'), isTrue);
    expect(settings.contains('supportEmail'), isTrue);
    // The WhatsApp number is never displayed as text in the UI.
    for (final file in Directory('lib/ui')
        .listSync(recursive: true)
        .whereType<File>()) {
      expect(file.readAsStringSync().contains('963933025098'), isFalse,
          reason: 'phone number shown in ${file.path}');
    }
  });

  test('products and free tier match the owner spec', () {
    expect(IapConfig.productIds,
        ['pro_monthly', 'pro_yearly', 'pro_lifetime']);
    expect(IapConfig.discountProductIds,
        ['pro_yearly_discount', 'pro_lifetime_discount']);
    expect(IapConfig.referencePricesUsd['pro_monthly'], 7.99);
    expect(IapConfig.referencePricesUsd['pro_yearly'], 39.99);
    expect(IapConfig.referencePricesUsd['pro_yearly_discount'], 27.99);
    expect(IapConfig.referencePricesUsd['pro_lifetime'], 59.99);
    expect(IapConfig.referencePricesUsd['pro_lifetime_discount'], 44.99);
    expect(Billing.freeProjects, 1);
    expect(Billing.freeEntries, 50);
    expect(Billing.rewardedEntries, 10);
  });

  test('Pro is never locked at the free limit; examples never count',
      () async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    controller.records = [
      for (var i = 0; i < 60; i++)
        {'id': 'r$i', 'kind': 'payment', 'amount': 1, 'projectId': 'p'},
      for (var i = 0; i < 10; i++)
        {'id': 'e$i', 'kind': 'payment', 'amount': 1, 'example': true},
    ];
    Billing.isPro.value = false;
    expect(controller.freeUsed, 60);
    expect(controller.atFreeLimit, isTrue);
    Billing.isPro.value = true;
    expect(controller.atFreeLimit, isFalse);
    expect(controller.atProjectLimit, isFalse);
    Billing.isPro.value = false;
  });

  test('every wizard is one question per page', () {
    final wizard = File('lib/ui/wizard.dart').readAsStringSync();
    expect(wizard.contains('OneQuestionWizard'), isTrue);
    expect(wizard.contains('NeverScrollableScrollPhysics'), isTrue);
    for (final path in [
      'lib/ui/record_editor.dart',
      'lib/ui/project_wizard.dart',
      'lib/ui/intro.dart',
    ]) {
      expect(File(path).readAsStringSync().contains('OneQuestionWizard'),
          isTrue,
          reason: '$path does not use the one-question wizard');
    }
  });

  test('all five ad formats are wired, non-personalized, no ATT', () {
    final lib = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    for (final format in [
      'BannerAd',
      'InterstitialAd',
      'AppOpenAd',
      'NativeAd',
      'RewardedAd',
    ]) {
      expect(lib.contains(format), isTrue, reason: '$format missing');
    }
    expect(lib.contains('nonPersonalizedAds: true'), isTrue);
    expect(lib.contains('requestTrackingAuthorization'), isFalse);
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist.contains('GADApplicationIdentifier'), isTrue);
    expect(plist.contains('SKAdNetworkItems'), isTrue);
    expect(plist.contains('NSUserTrackingUsageDescription'), isFalse);
  });
}
