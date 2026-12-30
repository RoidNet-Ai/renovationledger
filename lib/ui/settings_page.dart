import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/ads/rewarded_ad.dart';
import '../core/app_config.dart';
import '../core/billing.dart';
import '../core/rating.dart';
import '../data/store.dart';
import '../report/export.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'widgets.dart';

/// Settings: language, currency, Pro, the free count with the rewarded
/// entry, rating, contact by market, privacy and terms, backup, and
/// About (the only place the developer name appears).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final arabic = c.arabic;

    Widget tile({
      required int colorIndex,
      required IconData icon,
      required String title,
      String? subtitle,
      required VoidCallback onTap,
    }) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: blockColor(colorIndex),
            child: Icon(icon, color: Colors.white),
          ),
          title: Text(title, style: theme.textTheme.titleMedium),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        PageHeader(kicker: s.t('tabSettings'), title: s.t('tabSettings')),
        const SizedBox(height: 14),
        const HeroArt(motif: 'hammer', height: 130),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('language'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                ('system', s.t('languageSystem')),
                ('en', 'English'),
                ('ar', 'العربية'),
              ])
                ChoiceChip(
                  label: Text(entry.$2, maxLines: 1, softWrap: false),
                  selected: c.language == entry.$1,
                  onSelected: (_) => c.setLanguage(entry.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('currency'),
          child: DropdownButtonFormField<String>(
            initialValue: c.currency,
            isExpanded: true,
            items: [
              for (final code in currencyList)
                DropdownMenuItem(value: code, child: Text(code)),
            ],
            onChanged: (value) {
              if (value != null) c.setCurrency(value);
            },
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('proTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Billing.isPro.value ? s.t('proActive') : s.t('proBodyNew'),
                style: theme.textTheme.bodyLarge,
              ),
              if (!Billing.isPro.value) ...[
                const SizedBox(height: 6),
                Text(
                  s.t('freeCount', {
                    'used': '${c.freeUsed}',
                    'limit': '${c.freeLimitEffective}',
                  }),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(s.t('freeProjectNote'),
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => showPaywall(context),
                  icon: const Icon(Icons.workspace_premium),
                  label: Text(s.t('unlockPro')),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final earned = await RewardedAds.show();
                    if (earned) {
                      await c.addRewardedEntries();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.t('adRewardThanks'))),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(s.t('rewardedAdd10')),
                ),
              ],
              TextButton(
                onPressed: () async {
                  final ok = await Billing.restore();
                  if (context.mounted && ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.t('restoreDone2'))),
                    );
                  }
                },
                child: Text(s.t('restorePurchases')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('contactUs'),
          child: Column(
            children: [
              // Contact by market: Arabic UI leads with WhatsApp (the
              // number is never shown); English UI leads with email and
              // WhatsApp is only a secondary support route.
              if (arabic)
                tile(
                  colorIndex: 5,
                  icon: Icons.chat,
                  title: s.t('whatsappButton'),
                  onTap: () => _open(AppConfig.whatsappUrl('ar')),
                )
              else ...[
                tile(
                  colorIndex: 3,
                  icon: Icons.mail,
                  title: s.t('emailSupport'),
                  subtitle: AppConfig.supportEmail,
                  onTap: () => _open(AppConfig.supportEmailUrl),
                ),
                tile(
                  colorIndex: 5,
                  icon: Icons.chat,
                  title: s.t('whatsappButton'),
                  onTap: () => _open(AppConfig.whatsappUrl('en')),
                ),
              ],
              tile(
                colorIndex: 1,
                icon: Icons.star,
                title: s.t('rateApp'),
                onTap: Rating.rateNow,
              ),
              tile(
                colorIndex: 0,
                icon: Icons.privacy_tip,
                title: s.t('privacyTitle'),
                onTap: () => _open(AppConfig.privacyPolicyUrl),
              ),
              tile(
                colorIndex: 4,
                icon: Icons.description,
                title: s.t('termsTitle'),
                onTap: () => _open(AppConfig.termsOfUseUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('dataTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.t('privacyBody'), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final file = await backupFile(c);
                  await shareFile(file, subject: s.t('backup'));
                },
                icon: const Icon(Icons.backup),
                label: Text(s.t('backup')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _restoreDialog(context),
                icon: const Icon(Icons.restore),
                label: Text(s.t('restore')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('aboutTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.spec.name(arabic), style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(s.t('aboutBody'), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text('${s.t('version')} ${AppConfig.version}',
                  style: theme.textTheme.bodyMedium),
              TextButton.icon(
                onPressed: () => _open(AppConfig.websiteUrl),
                icon: const Icon(Icons.language),
                label: Text(s.t('website')),
              ),
            ],
          ),
        ),
        ],
      ),
    );
  }

  Future<void> _restoreDialog(BuildContext context) async {
    final c = AppScope.of(context);
    final s = c.strings;
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.t('restore')),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(hintText: s.t('restoreHint')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final restored = await c.restoreJson(controller.text);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(restored);
              }
            },
            child: Text(s.t('restore')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok == true ? s.t('restoreDone') : s.t('restoreFailed')),
        ),
      );
    }
  }
}

// Kept for platform checks in backup sharing on desktop tests.
bool get settingsUsesFiles => Platform.isAndroid || Platform.isIOS;
