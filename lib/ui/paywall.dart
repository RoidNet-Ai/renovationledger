import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/app_config.dart';
import '../core/billing.dart';
import 'artwork.dart';

/// First paywall. Closing it immediately shows the real discount offer;
/// closing the discount goes back home. Buying at either step ends it.
Future<void> showPaywall(BuildContext context) async {
  if (Billing.isPro.value) return;
  final bought = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PaywallSheet(),
  );
  if (bought == true || !context.mounted || Billing.isPro.value) return;
  await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PaywallSheet(discount: true),
  );
}

class PaywallSheet extends StatefulWidget {
  const PaywallSheet({super.key, this.discount = false});
  final bool discount;

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  List<Package> _packages = const [];
  bool _loading = true;
  bool _busy = false;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    Billing.packages(discount: widget.discount).then((value) {
      if (!mounted) return;
      setState(() {
        _packages = value;
        _loading = false;
        final yearly = value.indexWhere(
            (p) => p.storeProduct.identifier.contains('yearly'));
        _selected = yearly >= 0 ? yearly : 0;
      });
    });
  }

  Future<void> _buy(Package package) async {
    setState(() => _busy = true);
    final ok = await Billing.purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await Billing.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final benefits = <(IconData, String)>[
      (Icons.home_work, s.t('proBenefit4')),
      (Icons.summarize, s.t('proBenefit5')),
      (Icons.block, s.t('adsOff')),
      (Icons.lock_outline, s.t('storedOnPhone')),
    ];
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    key: const Key('paywall_close'),
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close, size: 28),
                    tooltip: s.t('close'),
                  ),
                ],
              ),
              const HeroArt(motif: 'hammer', height: 150),
              const SizedBox(height: 16),
              Text(
                widget.discount ? s.t('discountTitle') : s.t('proTitle'),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                widget.discount ? s.t('discountBody') : s.t('proBodyNew'),
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 6),
              Text(
                s.t('freeCount', {
                  'used': '${c.freeUsed}',
                  'limit': '${c.freeLimitEffective}',
                }),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < benefits.length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: blockColor(i).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: blockColor(i),
                        child: Icon(benefits[i].$1,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(benefits[i].$2,
                            style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_packages.isEmpty)
                Text(s.t('proUnavailable'),
                    style: theme.textTheme.bodyLarge)
              else ...[
                for (var i = 0; i < _packages.length; i++)
                  _planCard(context, _packages[i], i),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _buy(_packages[_selected]),
                  child: Text(s.t('proCta')),
                ),
              ],
              TextButton(
                onPressed: _busy ? null : _restore,
                child: Text(s.t('proRestore')),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.t('notNow')),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.parse(AppConfig.termsOfUseUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text(s.t('termsTitle')),
                  ),
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.parse(AppConfig.privacyPolicyUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text(s.t('privacyTitle')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _planCard(BuildContext context, Package package, int index) {
    final s = AppScope.of(context).strings;
    final theme = Theme.of(context);
    final id = package.storeProduct.identifier;
    final isYearly = id.contains('yearly');
    final isLifetime = id.contains('lifetime');
    final label = isLifetime
        ? s.t('planLifetime')
        : isYearly
            ? s.t('planYearly')
            : s.t('planMonthly');
    final note = isLifetime
        ? s.t('planLifetimeNote')
        : isYearly && !widget.discount
            ? s.t('planYearlyTrialNote')
            : isYearly
                ? s.t('planYearlyNote')
                : s.t('planMonthlyNote');
    final selected = _selected == index;
    final color = blockColor(index + 1);
    return InkWell(
      onTap: () => setState(() => _selected = index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.16)
              : color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: selected ? 2.5 : 1),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(label,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900)),
                      if (isYearly) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.t('bestValue'),
                            style: theme.textTheme.labelMedium
                                ?.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(note, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            Text(
              package.storeProduct.priceString,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
