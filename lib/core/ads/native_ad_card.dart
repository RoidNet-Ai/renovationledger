import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// Native ad in a list, labelled Ad / إعلان, rendered by the app's own
/// platform factory (id `listTile`) so the main image or video asset
/// shows in a real MediaView bound to mediaContent. Collapses until
/// loaded, on failure, and for Pro.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key, required this.arabic});
  final bool arabic;

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  Future<void> _load() async {
    if (_requested || !mounted || kIsWeb || Billing.isPro.value) return;
    if (!AdConfig.nativeUsable) return;
    _requested = true;
    try {
      final ad = NativeAd(
        adUnitId: AdConfig.nativeUnitId,
        factoryId: 'listTile',
        request: AdConfig.nonPersonalized,
        listener: NativeAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            _ad = null;
            _requested = false;
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (e) {
      debugPrint('Ads: native load threw $e');
    }
  }

  @override
  void initState() {
    super.initState();
    AdsInit.whenReady().then((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null || Billing.isPro.value) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                widget.arabic ? 'إعلان' : 'Ad',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: theme.colorScheme.onPrimary),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(height: 300, child: AdWidget(ad: ad)),
          ],
        ),
      ),
    );
  }
}
