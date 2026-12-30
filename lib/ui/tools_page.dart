import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../core/accounting.dart';
import '../core/ads/fullscreen_ads.dart';
import '../core/ads/native_ad_card.dart';
import '../core/ads/rewarded_ad.dart';
import '../core/billing.dart';
import '../data/spec.dart';
import '../data/store.dart';
import '../report/export.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

/// Reports: the same totals as home and the exports, with charts,
/// quotes side by side, tasks, materials, payments due, calculators
/// and CSV/PDF export. One accounting everywhere.
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  Future<void> _export(BuildContext context, {required bool pdf}) async {
    final c = AppScope.of(context);
    final s = c.strings;
    if (!Billing.isPro.value) {
      final earned = await RewardedAds.show();
      if (!earned) {
        if (context.mounted) await showPaywall(context);
        return;
      }
    }
    final file = pdf
        ? await buildPdfReport(c, c.sortedProjectRecords)
        : await buildCsvReport(c, c.sortedProjectRecords);
    if (!context.mounted) return;
    if (file == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.t('exportFailed'))));
      return;
    }
    await shareFile(file, subject: c.spec.name(c.arabic));
    FullscreenAds.maybeShowInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final totals = c.totals;
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    final records = c.projectRecords;
    final quotes = records.where((r) => recordKind(r) == 'quote').toList()
      ..sort((a, b) => recordAmount(a).compareTo(recordAmount(b)));
    final tasks = records.where((r) => recordKind(r) == 'task').toList();
    final materials =
        records.where((r) => recordKind(r) == 'material').toList();
    final categories = expensesByCategory(records);
    final rooms = totalsByRoom(records);
    final owed = owedByContractor(records);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        PageHeader(
          kicker: s.t('reports'),
          title: s.t('tabTools'),
          subtitle: s.t('toolsIntro'),
        ),
        const SizedBox(height: 14),
        const HeroArt(motif: 'hammer', height: 140),
        const SizedBox(height: 14),
        SectionCard(
          title: s.t('summary'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BarRows(rows: [
                (label: s.t('totalCommitted'), value: totals.committed, valueText: money(totals.committed)),
                (label: s.t('totalPaid'), value: totals.paid, valueText: money(totals.paid)),
                (label: s.t('totalOwed'), value: totals.owed, valueText: money(totals.owed)),
                (label: s.t('pendingTotal'), value: totals.pendingChanges, valueText: money(totals.pendingChanges)),
                (label: s.t('forecast'), value: totals.forecast, valueText: money(totals.forecast)),
              ]),
              Text(s.t('committedNote'), style: theme.textTheme.bodyMedium),
              Text(s.t('quotesNote'), style: theme.textTheme.bodyMedium),
              Text(s.t('expensesNote'), style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            ColorBlock(color: blockColor(4), icon: Icons.request_quote,
                value: money(totals.quotesTotal), label: s.t('quotesTotal')),
            ColorBlock(color: blockColor(5), icon: Icons.receipt_long,
                value: money(totals.expensesTotal), label: s.t('expensesTotal')),
            ColorBlock(color: blockColor(6), icon: Icons.inventory_2,
                value: money(totals.materialsPlanned), label: s.t('materialsPlanned')),
            ColorBlock(color: blockColor(7), icon: Icons.savings,
                value: money(c.budgetWithSafety), label: s.t('budgetWithSafety')),
          ],
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('exportTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!Billing.isPro.value)
                Text(s.t('exportLockedBody'),
                    style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _export(context, pdf: true),
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(s.t('exportPdf')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _export(context, pdf: false),
                icon: const Icon(Icons.table_chart),
                label: Text(s.t('exportCsv')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(s.t('compareQuotes'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        if (quotes.isEmpty)
          SectionCard(
            child: EmptyState(
              title: s.t('noQuotesTitle'),
              body: s.t('noQuotesBody'),
              icon: Icons.request_quote,
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        const RecordEditorPage(initialKind: 'quote'),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(s.t('kindQuote')),
              ),
            ),
          )
        else
          SectionCard(
            child: BarRows(rows: [
              for (final quote in quotes)
                (
                  label: '${quote['stage']} · ${quote['contractor'] ?? ''}',
                  value: recordAmount(quote),
                  valueText: money(recordAmount(quote)),
                ),
            ]),
          ),
        for (final quote in quotes) RecordTile(record: quote),
        const SizedBox(height: 8),
        NativeAdCard(arabic: c.arabic),
        if (rooms.isNotEmpty)
          SectionCard(
            title: s.t('byRoom'),
            child: BarRows(rows: [
              for (final entry in rooms.entries)
                (
                  label: entry.key,
                  value: entry.value.committed,
                  valueText: money(entry.value.committed),
                ),
            ]),
          ),
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: s.t('byCategory'),
            child: BarRows(rows: [
              for (final entry in categories.entries)
                (
                  label: c.spec.choiceText('category', entry.key, c.arabic),
                  value: entry.value,
                  valueText: money(entry.value),
                ),
            ]),
          ),
        ],
        if (owed.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: s.t('byContractor'),
            child: BarRows(rows: [
              for (final entry in owed.entries)
                (label: entry.key, value: entry.value, valueText: money(entry.value)),
            ]),
          ),
        ],
        const SizedBox(height: 16),
        Text(s.t('tasks'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        if (tasks.isEmpty)
          SectionCard(
            child: EmptyState(
              title: s.t('noTasksTitle'),
              body: s.t('noTasksBody'),
              icon: Icons.task_alt,
            ),
          )
        else
          for (final task in tasks) RecordTile(record: task),
        const SizedBox(height: 8),
        Text(s.t('materials'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        if (materials.isEmpty)
          SectionCard(
            child: EmptyState(
              title: s.t('noMaterialsTitle'),
              body: s.t('noMaterialsBody'),
              icon: Icons.inventory_2,
            ),
          )
        else
          for (final material in materials) RecordTile(record: material),
        const SizedBox(height: 16),
        Text(s.t('calculators'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        for (var i = 0; i < c.spec.tools.length; i++) ...[
          SectionCard(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ToolPage(tool: c.spec.tools[i])),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: blockColor(i),
                    child: const Icon(Icons.calculate, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.spec.tools[i].title(c.arabic),
                            style: theme.textTheme.titleMedium),
                        Text(c.spec.tools[i].body(c.arabic),
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        ],
      ),
    );
  }
}

class ToolPage extends StatefulWidget {
  const ToolPage({super.key, required this.tool});
  final ToolSpec tool;

  @override
  State<ToolPage> createState() => _ToolPageState();
}

class _ToolPageState extends State<ToolPage> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, DateTime> _dates = {};
  final Map<String, String> _choices = {};

  @override
  void initState() {
    super.initState();
    for (final input in widget.tool.inputs) {
      if (input.type == 'number') {
        _controllers[input.id] = TextEditingController();
      } else if (input.type == 'choice') {
        _choices[input.id] =
            input.options.isNotEmpty ? input.options.first.id : '';
      } else if (input.type == 'date') {
        _dates[input.id] = DateTime.now();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _number(String id) {
    final raw = _controllers[id]?.text.trim() ?? '';
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  double? _choiceValue(String id) {
    final value = _choices[id];
    if (value == null) return null;
    return double.tryParse(value);
  }

  ({double? value, String suffix}) _compute() {
    final tool = widget.tool;
    final numbers = [
      for (final input in tool.inputs)
        input.type == 'choice' ? _choiceValue(input.id) : _number(input.id),
    ];
    final allPresent = numbers.every((n) => n != null);
    if (!allPresent) return (value: null, suffix: '');
    final values = numbers.cast<double>();
    double value;
    switch (tool.formula) {
      case 'multiply':
        value = values.fold<double>(1, (a, b) => a * b) * tool.factor;
      case 'percent':
        value = values.length >= 2 ? values[0] * values[1] / 100 : values[0];
      case 'divide':
        value = values.length >= 2 && values[1] != 0
            ? values[0] / values[1]
            : 0;
      case 'subtract':
        value = values.length > 1
            ? values[0] - values.skip(1).fold<double>(0, (a, b) => a + b)
            : values[0];
      case 'yield':
        value = values.length >= 2 && values[1] != 0
            ? values[0] / values[1] * 100
            : 0;
      case 'daysBetween':
        final first = _dates[tool.inputs[0].id];
        final second = _dates[tool.inputs[1].id];
        value = (first != null && second != null)
            ? second.difference(first).inDays.toDouble()
            : 0;
      default:
        value = values.fold<double>(0, (a, b) => a + b) * tool.factor;
    }
    return (value: value, suffix: tool.unit);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;
    final tool = widget.tool;
    final computed = _compute();

    String formatted(double value) {
      if (tool.unit == 'money') return formatAmount(value, c.currency);
      if (tool.unit == 'days') return '${value.round()} ${s.t('days')}';
      return value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : value.toStringAsFixed(2);
    }

    return Scaffold(
      appBar: AppBar(title: Text(tool.title(arabic))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          if (tool.body(arabic).isNotEmpty)
            Text(tool.body(arabic), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          for (final input in tool.inputs) ...[
            if (input.type == 'number')
              TextField(
                controller: _controllers[input.id],
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: input.label(arabic)),
              )
            else if (input.type == 'choice')
              DropdownButtonFormField<String>(
                initialValue: _choices[input.id],
                decoration: InputDecoration(labelText: input.label(arabic)),
                items: [
                  for (final option in input.options)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(option.label(arabic)),
                    ),
                ],
                onChanged: (value) => setState(() => _choices[input.id] = value ?? ''),
              )
            else
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dates[input.id] ?? DateTime.now(),
                    firstDate: DateTime(DateTime.now().year - 10),
                    lastDate: DateTime(DateTime.now().year + 10),
                  );
                  if (picked != null) setState(() => _dates[input.id] = picked);
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: input.label(arabic),
                    suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                  ),
                  child: Text(
                    formatDate(_dates[input.id] ?? DateTime.now(), arabic),
                  ),
                ),
              ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tool.resultLabel(arabic), style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                Text(
                  computed.value == null
                      ? s.t('inputsMissing')
                      : formatted(computed.value!),
                  style: theme.textTheme.headlineMedium?.copyWith(color: p.primary),
                ),
              ],
            ),
          ),
          if (tool.note(arabic).isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(tool.note(arabic), style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
