import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/accounting.dart';
import '../core/ads/native_ad_card.dart';
import '../data/store.dart';
import 'artwork.dart';
import 'profile_page.dart';
import 'project_wizard.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

/// Home: the whole renovation money picture on one alive screen.
/// Project switcher, house art, budget ring, coloured total blocks,
/// the reconcile line, pending changes, rooms with budget against
/// actual, what each contractor is still owed, and what is due next.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final totals = c.totals;
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    final records = c.projectRecords;
    final pending = records.where(isPendingChange).toList()
      ..sort((a, b) => '${a['due']}'.compareTo('${b['due']}'));
    final roomTotals = totalsByRoom(records);
    final owed = owedByContractor(records);
    final due = c.upcoming(days: 60)
        .where((r) => isCommitted(r) && paidPortion(r) < recordAmount(r))
        .take(5)
        .toList();
    final budget = c.budgetWithSafety;
    final paidFraction =
        totals.committed == 0 ? 0.0 : totals.paid / totals.committed;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        PageHeader(
          kicker: s.t('tabHome'),
          title: '${c.activeProject?['name'] ?? c.spec.name(c.arabic)}',
          subtitle: c.spec.tagline(c.arabic),
          trailing: IconButton.filledTonal(
            icon: const Icon(Icons.folder_open),
            tooltip: s.t('projectDetails'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < c.projects.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    avatar: Icon(Icons.home_work,
                        size: 18, color: blockColor(i)),
                    label: Text('${c.projects[i]['name'] ?? ''}'),
                    selected: c.projects[i]['id'] == c.activeProject?['id'],
                    selectedColor: blockColor(i).withValues(alpha: 0.28),
                    onSelected: (_) =>
                        c.setActiveProject('${c.projects[i]['id']}'),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: Text(s.t('addProject')),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const ProjectWizardPage()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        HeroArt(motif: c.spec.motif, caption: s.t('stageLineHint')),
        const SizedBox(height: 16),
        SectionCard(
          child: Row(
            children: [
              ProgressRing(
                fraction: paidFraction.toDouble(),
                centerText: money(totals.paid),
                label: s.t('paidOf', {
                  'paid': money(totals.paid),
                  'total': money(totals.committed),
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Figure(
                      value: money(totals.committed),
                      label: s.t('committed'),
                      size: 30,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.t('stillOwedLine', {'owed': money(totals.owed)}),
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(s.t('committedNote'),
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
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
            ColorBlock(
              color: blockColor(0),
              icon: Icons.payments,
              value: money(totals.originalScope),
              label: s.t('originalScope'),
            ),
            ColorBlock(
              color: blockColor(1),
              icon: Icons.change_circle,
              value: money(totals.approvedChanges),
              label: s.t('approvedChanges'),
            ),
            ColorBlock(
              color: blockColor(2),
              icon: Icons.schedule,
              value: money(totals.pendingChanges),
              label: s.t('pendingChanges'),
            ),
            ColorBlock(
              color: blockColor(3),
              icon: Icons.trending_up,
              value: money(totals.forecast),
              label: s.t('forecast'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('reconcile', {
            'original': money(totals.originalScope),
            'approved': money(totals.approvedChanges),
            'committed': money(totals.committed),
          }),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (budget > 0) ...[
                Text(
                  '${s.t('budgetWithSafety')}: ${money(budget)}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ProgressLine(
                  value: (totals.committed / budget).toDouble(),
                  height: 14,
                ),
                const SizedBox(height: 6),
                Text(
                  totals.committed > budget
                      ? '${s.t('overBudget')}: ${money(totals.committed - budget)}'
                      : '${s.t('budgetLeft')}: ${money(budget - totals.committed)}',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
              ],
              Text(s.t('forecastNote'), style: theme.textTheme.bodyMedium),
              if (pending.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  s.t('pendingNoteMany', {
                    'parts': pending
                        .map((r) => money(recordAmount(r)))
                        .join(' + '),
                    'pending': money(totals.pendingChanges),
                  }),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ],
          ),
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(s.t('pendingChanges'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          for (final record in pending) RecordTile(record: record),
        ],
        const SizedBox(height: 8),
        Text(s.t('quickAdd'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final kind in [
              'payment',
              'expense',
              'quote',
              'change',
              'material',
              'task',
            ])
              ActionChip(
                avatar: Icon(kindIcon(kind),
                    size: 18, color: colorForName(kind)),
                label: Text(kindLabel(context, kind)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecordEditorPage(initialKind: kind),
                  ),
                ),
              ),
          ],
        ),
        if (c.projectRooms.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(s.t('rooms'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          for (var i = 0; i < c.projectRooms.length; i++) ...[
            _RoomCard(
              room: c.projectRooms[i],
              color: blockColor(i),
              actual: roomTotals['${c.projectRooms[i]['name']}']?.committed ?? 0,
              expenses: roomTotals['${c.projectRooms[i]['name']}']?.expenses ?? 0,
            ),
            const SizedBox(height: 10),
          ],
        ],
        if (owed.isNotEmpty) ...[
          const SizedBox(height: 10),
          SectionCard(
            title: s.t('contractorStatement'),
            child: BarRows(
              rows: [
                for (final entry in owed.entries)
                  (
                    label: entry.key,
                    value: entry.value,
                    valueText: money(entry.value),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        NativeAdCard(arabic: c.arabic),
        SectionCard(
          title: s.t('paymentsDue'),
          child: due.isEmpty
              ? EmptyState(
                  title: s.t('noDueTitle'),
                  body: s.t('noDueBody'),
                  icon: Icons.celebration,
                )
              : Column(
                  children: [
                    for (final record in due)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: blockColor(2),
                          child: const Icon(Icons.schedule,
                              color: Colors.white),
                        ),
                        title: Text('${record['stage'] ?? ''}',
                            style: theme.textTheme.titleMedium),
                        subtitle: Text(
                          '${record['contractor'] ?? ''} · ${formatDate(parseDate(record['due']) ?? DateTime.now(), c.arabic)}',
                        ),
                        trailing: Text(
                          money(recordAmount(record) - paidPortion(record)),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChangeOrdersPage()),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: blockColor(4),
                  child: const Icon(Icons.change_circle, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('changesTitle'),
                          style: theme.textTheme.titleLarge),
                      Text(s.t('changesBody'),
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.color,
    required this.actual,
    required this.expenses,
  });

  final Map<String, dynamic> room;
  final Color color;
  final num actual;
  final num expenses;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final name = '${room['name'] ?? ''}';
    final budget = room['budget'] is num ? room['budget'] as num : 0;
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(roomIcon(name), color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(name,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900)),
              ),
              Text(money(actual),
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 8),
          if (budget > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (actual / budget).clamp(0.0, 1.0).toDouble(),
                minHeight: 12,
                backgroundColor: color.withValues(alpha: 0.18),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${s.t('roomBudget')}: ${money(budget)} · ${s.t('budgetLeft')}: ${money(budget - actual)}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
          if (expenses > 0)
            Text(
              '${s.t('expensesTotal')}: ${money(expenses)}',
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}

/// Change orders: approved move the total, pending never do.
class ChangeOrdersPage extends StatelessWidget {
  const ChangeOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final totals = c.totals;
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    final changes = c.sortedProjectRecords
        .where((r) => recordKind(r) == 'change')
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('changesTitle'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const RecordEditorPage(initialKind: 'change'),
          ),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('kindChange')),
      ),
      body: fabSafeBody(
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            const HeroArt(motif: 'hammer', height: 140),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                ColorBlock(
                  color: blockColor(0),
                  icon: Icons.home_work,
                  value: money(totals.originalScope),
                  label: s.t('originalScope'),
                ),
                ColorBlock(
                  color: blockColor(1),
                  icon: Icons.verified,
                  value: money(totals.approvedChanges),
                  label: s.t('approvedChanges'),
                ),
                ColorBlock(
                  color: blockColor(2),
                  icon: Icons.schedule,
                  value: money(totals.pendingChanges),
                  label: s.t('pendingChanges'),
                ),
                ColorBlock(
                  color: blockColor(3),
                  icon: Icons.summarize,
                  value: money(totals.committed),
                  label: s.t('runningTotal'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(s.t('changesBody'),
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 14),
            if (changes.isEmpty)
              SectionCard(
                child: EmptyState(
                  title: s.t('noChangesTitle'),
                  body: s.t('noChangesBody'),
                  icon: Icons.change_circle,
                ),
              )
            else
              for (final record in changes) RecordTile(record: record),
            ],
          ),
        ),
      ),
    );
  }
}
