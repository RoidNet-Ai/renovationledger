import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'artwork.dart';

/// One question per page, in every wizard (owner rule 2026-12-30).
/// Each step asks exactly one thing, in large bold type, with a rich
/// coloured header. Back steps back; nothing exits from inside.
class WizardStep {
  const WizardStep({
    required this.title,
    required this.child,
    this.subtitle,
    this.skippable = false,
    this.icon = Icons.help_outline,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool skippable;
  final IconData icon;
}

class OneQuestionWizard extends StatefulWidget {
  const OneQuestionWizard({
    super.key,
    required this.steps,
    required this.onFinish,
    this.finishLabel,
  });

  final List<WizardStep> steps;
  final Future<void> Function() onFinish;
  final String? finishLabel;

  @override
  State<OneQuestionWizard> createState() => _OneQuestionWizardState();
}

class _OneQuestionWizardState extends State<OneQuestionWizard> {
  final PageController _pages = PageController();
  int _index = 0;
  bool _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_index < widget.steps.length - 1) {
      await _pages.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    setState(() => _busy = true);
    await widget.onFinish();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _back() async {
    if (_index > 0) {
      await _pages.previousPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final total = widget.steps.length;
    final step = widget.steps[_index];
    final color = blockColor(_index);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: s.t('wizardBack'),
          onPressed: _back,
        ),
        title: Text(s.t('questionOf', {'n': '${_index + 1}', 'total': '$total'})),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + 1) / total,
                  minHeight: 10,
                  backgroundColor: color.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: total,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final current = widget.steps[i];
                  final stepColor = blockColor(i);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                stepColor,
                                stepColor.withValues(alpha: 0.75),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: Colors.white,
                                child: Icon(current.icon,
                                    color: stepColor, size: 30),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      current.title,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    if (current.subtitle != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        current.subtitle!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        current.child,
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  if (step.skippable)
                    TextButton(
                      onPressed: _busy ? null : _next,
                      child: Text(s.t('skipQuestion')),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _busy ? null : _next,
                    icon: Icon(_index == total - 1
                        ? Icons.check_circle
                        : Icons.arrow_forward),
                    label: Text(_index == total - 1
                        ? (widget.finishLabel ?? s.t('finish'))
                        : s.t('introNext')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big coloured choice cards for one question.
class ChoiceCards extends StatelessWidget {
  const ChoiceCards({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<({String id, String label, IconData icon})> options;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          InkWell(
            onTap: () => onChanged(options[i].id),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: selected == options[i].id
                    ? blockColor(i)
                    : blockColor(i).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: blockColor(i),
                  width: selected == options[i].id ? 2.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(options[i].icon,
                      size: 28,
                      color: selected == options[i].id
                          ? Colors.white
                          : blockColor(i)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      options[i].label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: selected == options[i].id
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (selected == options[i].id)
                    const Icon(Icons.check_circle, color: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// One big text answer.
class BigTextAnswer extends StatelessWidget {
  const BigTextAnswer({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      autofocus: false,
      style: theme.textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800),
      decoration: InputDecoration(
        hintText: hint,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      ),
    );
  }
}
