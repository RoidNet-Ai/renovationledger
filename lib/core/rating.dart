import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';

/// Rating: the settings button responds on every tap (official UI once
/// with a short timeout, else the store page). The automatic ask happens
/// only at a real value moment, at most once per 90 days and 3 times
/// ever. Never at launch, never with incentives or satisfaction gating.
class Rating {
  Rating._();

  static Future<void> rateNow() async {
    try {
      final review = InAppReview.instance;
      final available =
          await review.isAvailable().timeout(const Duration(seconds: 3));
      if (available) {
        await review.requestReview().timeout(const Duration(seconds: 3));
        return;
      }
    } catch (_) {
      // Fall through to the store page: every tap must respond.
    }
    final url = (!kIsWeb && Platform.isIOS)
        ? AppConfig.appStoreSearchUrl
        : AppConfig.playStoreUrl;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  static Future<void> maybeAskAtValueMoment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt('rating_asks') ?? 0;
      if (count >= 3) return;
      final last = prefs.getInt('rating_last_ms') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - last < const Duration(days: 90).inMilliseconds) return;
      await prefs.setInt('rating_asks', count + 1);
      await prefs.setInt('rating_last_ms', now);
      final review = InAppReview.instance;
      if (await review.isAvailable().timeout(const Duration(seconds: 3))) {
        await review.requestReview().timeout(const Duration(seconds: 3));
      }
    } catch (_) {
      // Silent skip; never block the app.
    }
  }
}
