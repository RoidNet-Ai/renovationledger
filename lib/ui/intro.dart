import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/store.dart';
import 'artwork.dart';
import 'wizard.dart';

/// Onboarding, one question per page: three simple ideas, then the
/// language, then the currency. The paywall follows once, after this.
class IntroPages extends StatefulWidget {
  const IntroPages({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<IntroPages> createState() => _IntroPagesState();
}

class _IntroPagesState extends State<IntroPages> {
  String _language = 'system';
  String _currency = 'USD';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);

    Widget idea(int index, String titleKey, String bodyKey, String exampleKey) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroArt(motif: c.spec.motif, height: 210),
            const SizedBox(height: 20),
            Text(s.t(titleKey), style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(s.t(bodyKey), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(s.t(exampleKey),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ),
          ],
        );

    return OneQuestionWizard(
      finishLabel: s.t('introStart'),
      onFinish: () async {
        await c.setLanguage(_language);
        await c.setCurrency(_currency);
        widget.onDone();
      },
      steps: [
        WizardStep(
          title: s.t('intro1Title'),
          icon: Icons.home_work,
          child: idea(0, 'intro1Title', 'intro1Body', 'introExample1'),
        ),
        WizardStep(
          title: s.t('intro2Title'),
          icon: Icons.help_outline,
          child: idea(1, 'intro2Title', 'intro2Body', 'introExample2'),
        ),
        WizardStep(
          title: s.t('intro3Title'),
          icon: Icons.payments,
          child: idea(2, 'intro3Title', 'intro3Body', 'introExample3'),
        ),
        WizardStep(
          title: s.t('languageQuestion'),
          icon: Icons.language,
          child: ChoiceCards(
            options: [
              (id: 'system', label: s.t('languageSystem'), icon: Icons.phone_android),
              (id: 'en', label: 'English', icon: Icons.language),
              (id: 'ar', label: 'العربية', icon: Icons.language),
            ],
            selected: _language,
            onChanged: (value) => setState(() => _language = value),
          ),
        ),
        WizardStep(
          title: s.t('currencyQuestion'),
          icon: Icons.attach_money,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final code in currencyList)
                ChoiceChip(
                  label: Text(code),
                  selected: _currency == code,
                  onSelected: (_) => setState(() => _currency = code),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
