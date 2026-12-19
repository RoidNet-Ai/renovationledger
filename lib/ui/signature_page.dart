import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../ui/profile_page.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// Committed against paid: every stage on one vertical line, with what is
/// still owed underneath it, which is the only number that matters mid-job.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    // Oldest first: the line reads as the job happened, so the money paid
    // accumulates downward and the last row is the next thing due.
    final entries = [...c.sortedRecords]..sort((a, b) {
        final da = parseDate(a[c.spec.record.dateField]) ?? DateTime(1970);
        final db = parseDate(b[c.spec.record.dateField]) ?? DateTime(1970);
        return da.compareTo(db);
      });

    // One pass, one set. Every figure on this screen comes from these lines and
    // nothing else, so the four numbers can never describe different moments:
    // a change that has not been approved is not committed, and money paid
    // against it is not paid against the job.
    bool isChange(Map<String, dynamic> r) => '${r['kind'] ?? ''}' == 'change';
    bool isPendingChange(Map<String, dynamic> r) =>
        isChange(r) && r['approved'] != true;
    num sumOf(Iterable<Map<String, dynamic>> rows) =>
        rows.fold<num>(0, (sum, r) => sum + c.amountOf(r));

    final originalScope =
        sumOf(entries.where((r) => !isChange(r)));
    final approvedChanges =
        sumOf(entries.where((r) => isChange(r) && r['approved'] == true));
    final pendingChanges = sumOf(entries.where(isPendingChange));
    final pendingCount = entries.where(isPendingChange).length;
    final pendingParts = entries
        .where(isPendingChange)
        .map((r) => c.amountOf(r))
        .toList();
    final committed = originalScope + approvedChanges;
    final paid = sumOf(entries.where(
        (r) => c.isDone(r) && !isPendingChange(r),
    ));
    final owed = committed - paid;
    final ratio = committed == 0 ? 0.0 : paid / committed;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 160),
        children: [
          PageHeader(
            kicker: c.spec.name(arabic),
            title: s.t('stageLine'),
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const ChangeOrdersPage()),
              ),
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(s.t('changes')),
            ),
          ),
          const SizedBox(height: 6),
          Text(s.t('stageLineBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(originalScope, c.currency),
                        label: s.t('originalScope'),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(approvedChanges, c.currency),
                        label: s.t('approvedChanges'),
                        size: 22,
                        color: p.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(committed, c.currency),
                        label: s.t('committed'),
                        size: 24,
                        color: p.primary,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(pendingChanges, c.currency),
                        label: s.t('pendingChanges'),
                        size: 24,
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.t('reconcile', {
                    'original': formatAmount(originalScope, c.currency),
                    'approved': formatAmount(approvedChanges, c.currency),
                    'committed': formatAmount(committed, c.currency),
                  }),
                  style: theme.textTheme.bodySmall,
                ),
                if (pendingCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    pendingCount == 1
                        ? s.t('pendingNote', {
                            'pending':
                                formatAmount(pendingChanges, c.currency),
                          })
                        : pendingCount <= 4
                            ? s.t('pendingNoteMany', {
                                'parts': pendingParts
                                    .map((v) => formatAmount(v, c.currency))
                                    .join(' + '),
                                'pending':
                                    formatAmount(pendingChanges, c.currency),
                              })
                            : s.t('pendingNoteCount', {
                                'count': '$pendingCount',
                                'pending':
                                    formatAmount(pendingChanges, c.currency),
                              }),
                    style: theme.textTheme.bodySmall?.copyWith(color: p.accent),
                  ),
                ],
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: p.cardDeep,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Container(
                        height: 10,
                        width: constraints.maxWidth * ratio,
                        decoration: BoxDecoration(
                          color: p.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.t('paidOf', {
                          'paid': formatAmount(paid, c.currency),
                          'total': formatAmount(committed, c.currency),
                        }),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    // The owed figure is the number the person is looking for,
                    // but it shares the row with a sentence: at 320 dp the two
                    // together are wider than the card, so the sentence gives
                    // way and the figure keeps its space.
                    Flexible(
                      child: Text(
                        s.t('stillOwedLine', {
                          'owed': formatAmount(owed, c.currency),
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: owed > 0 ? p.accent : p.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (entries.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('homeEmptyTitle'),
                body: s.t('stageLineBody'),
                icon: Icons.account_tree_outlined,
              ),
            )
          else
            for (var i = 0; i < entries.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Column(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.isDone(entries[i]) ? p.primary : p.paper,
                              border: Border.all(
                                color: c.isDone(entries[i]) ? p.primary : p.accent,
                                width: 2,
                              ),
                            ),
                          ),
                          if (i != entries.length - 1)
                            Expanded(
                              child: Container(width: 2, color: p.line),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecordEditorPage(record: entries[i]),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${entries[i][c.spec.record.titleField] ?? ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    formatAmount(c.amountOf(entries[i]), c.currency),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: isPendingChange(entries[i])
                                          ? p.inkSoft
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${entries[i]['contractor'] ?? ''}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                  if (isPendingChange(entries[i]))
                                    Pill(
                                      text: s.t('pending'),
                                      tone: PillTone.accent,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 6),
          SectionCard(
            child: Text(s.t('stageLineHint'), style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}


/// Change orders against the original scope: what the job was sold at, what
/// has been approved since, what is still hanging, and the running total.
/// This is the argument at the end of a renovation, so it gets its own page.
class ChangeOrdersPage extends StatelessWidget {
  const ChangeOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final all = c.sortedRecords;
    final changes = all.where((r) => '${r['kind'] ?? ''}' == 'change').toList();
    final base = all
        .where((r) => '${r['kind'] ?? ''}' != 'change')
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final approved = changes
        .where((r) => r['approved'] == true)
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final pending = changes
        .where((r) => r['approved'] != true)
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final running = base + approved;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('changesTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 160),
        children: [
          Text(s.t('changesBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(base, c.currency),
                        label: s.t('originalScope'),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(approved, c.currency),
                        label: s.t('approvedChanges'),
                        size: 22,
                        color: p.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(pending, c.currency),
                        label: s.t('pendingChanges'),
                        size: 22,
                        color: p.accent,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(running, c.currency),
                        label: s.t('runningTotal'),
                        size: 22,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (changes.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('noChangesTitle'),
                body: s.t('noChangesBody'),
                icon: Icons.swap_horiz,
              ),
            )
          else
            for (final r in changes) ...[
              SectionCard(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecordEditorPage(record: r),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('${r[c.spec.record.titleField] ?? ''}',
                                style: theme.textTheme.titleMedium),
                          ),
                          Text(formatAmount(c.amountOf(r), c.currency),
                              style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Pill(
                            text: r['approved'] == true
                                ? s.t('approved')
                                : s.t('pending'),
                            tone: r['approved'] == true
                                ? PillTone.quiet
                                : PillTone.accent,
                          ),
                          const SizedBox(width: 8),
                          Text('${r[c.spec.record.groupField] ?? ''}',
                              style: theme.textTheme.bodySmall),
                          const Spacer(),
                          Text(
                            formatDate(
                                parseDate(r[c.spec.record.dateField]) ??
                                    DateTime.now(),
                                arabic),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      if ('${r['note'] ?? ''}'.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text('${r['note']}', style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 16),
          if (c.spec.profile != null) ...[
            SectionCard(
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.engineering_outlined, color: p.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('childCardTitle'),
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(s.t('childCardBody'),
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: p.inkSoft),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
