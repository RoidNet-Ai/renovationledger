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
import 'tools_page.dart';
import 'widgets.dart';

/// Home answers three plain questions and nothing else: how much did I
/// spend, how much is still to pay, how much of my budget is left.
/// One big button adds an expense, one adds a payment. Rooms, builders,
/// quotes and extra work live behind simple cards.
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
    final budget = c.budgetTarget;
    final left = budget - totals.committed;
    final due = c
        .upcoming(days: 60)
        .where((r) => isCommitted(r) && paidPortion(r) < recordAmount(r))
        .take(3)
        .toList();

    Widget bigNumber(int colorIndex, IconData icon, String label,
        String meaning, String value) {
      final color = blockColor(colorIndex);
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  Text(meaning, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    maxLines: 1,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      );
    }

    Widget navCard(int colorIndex, IconData icon, String label,
        String subtitle, Widget page) {
      final color = blockColor(colorIndex);
      return InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => page)),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(height: 8),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      // Room at the end so the last card never sits under the banner.
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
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
          // Artwork only, no words over the picture.
          HeroArt(motif: c.spec.motif, height: 170),
          const SizedBox(height: 16),
          bigNumber(
              0, Icons.shopping_bag, s.t('spentSoFar'),
              s.t('spentMeaning'), money(totals.paid)),
          const SizedBox(height: 12),
          bigNumber(1, Icons.schedule, s.t('stillToPay'), s.t('owedMeaning'),
              money(totals.owed)),
          const SizedBox(height: 12),
          bigNumber(2, Icons.savings, s.t('leftOfBudget'),
              s.t('budgetMeaning'), budget > 0 ? money(left) : '—'),
          if (budget <= 0) ...[
            const SizedBox(height: 8),
            Text(s.t('noBudgetYet'), style: theme.textTheme.bodyLarge),
          ],
          if (budget > 0 && left < 0) ...[
            const SizedBox(height: 8),
            Text(s.t('overBudgetBy', {'amount': money(-left)}),
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              textStyle: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            onPressed: () => addEntryFlow(context),
            icon: const Icon(Icons.payments),
            label: Text(s.t('addPaymentBtn')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) =>
                      const RecordEditorPage(initialKind: 'expense')),
            ),
            icon: const Icon(Icons.add),
            label: Text(s.t('addExpenseBtn')),
          ),

          const SizedBox(height: 16),
          Builder(builder: (context) {
            final roomTotals = totalsByRoom(c.projectRecords);
            String? topRoom;
            num topSpent = 0;
            roomTotals.forEach((name, v) {
              if (v.paid > topSpent) { topSpent = v.paid; topRoom = name; }
            });
            final String insight;
            if (budget > 0 && left < budget * 0.15) {
              insight = s.t('insightBudget');
            } else if (due.isNotEmpty) {
              insight = s.t('insightDue');
            } else if (topRoom != null) {
              insight = s.t('insightRoom', {'room': topRoom!});
            } else {
              insight = s.t('insightCalm');
            }
            final color = blockColor(5);
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                CircleAvatar(backgroundColor: color,
                    child: const Icon(Icons.lightbulb, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('insightTitle'),
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    Text(insight, style: theme.textTheme.bodyLarge),
                  ],
                )),
              ]),
            );
          }),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
            children: [
              navCard(3, Icons.meeting_room, s.t('homeRooms'),
                  s.t('roomsSub'), const RoomsPage()),
              navCard(4, Icons.handyman, s.t('homeBuilders'),
                  s.t('buildersSub'), const BuildersPage()),
              navCard(5, Icons.request_quote, s.t('homeQuotesReports'),
                  s.t('quotesSub'), const ToolsPage()),
              navCard(0, Icons.add_circle_outline, s.t('homeExtraWork'),
                  s.t('extraSub'), const ChangeOrdersPage()),
            ],
          ),
          if (due.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(s.t('homeDueSoon'), style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            for (final record in due) RecordTile(record: record),
          ],
          const SizedBox(height: 16),
          NativeAdCard(arabic: c.arabic),
        ],
      ),
    );
  }
}

/// Rooms, one clear card each: name, what you spent, of its budget.
class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    final roomTotals = totalsByRoom(c.projectRecords);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('homeRooms'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeroArt(motif: 'house', height: 140),
            const SizedBox(height: 16),
            if (c.projectRooms.isEmpty)
              SectionCard(
                child: EmptyState(
                  title: s.t('noRecordsTitle'),
                  body: s.t('homeEmptyBody'),
                  icon: Icons.meeting_room,
                ),
              ),
            for (var i = 0; i < c.projectRooms.length; i++) ...[
              Builder(builder: (context) {
                final room = c.projectRooms[i];
                final name = '${room['name'] ?? ''}';
                final budget =
                    room['budget'] is num ? room['budget'] as num : 0;
                final spent = roomTotals[name]?.committed ?? 0;
                final color = blockColor(i);
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(22),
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
                          Text(money(spent),
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900)),
                        ],
                      ),
                      if (budget > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value:
                                (spent / budget).clamp(0.0, 1.0).toDouble(),
                            minHeight: 12,
                            backgroundColor: color.withValues(alpha: 0.18),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.t('roomSpentOf', {
                            'spent': money(spent),
                            'budget': money(budget),
                          }),
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          s.t('roomPct', {
                            'pct': '${(spent / budget * 100).round()}',
                          }),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

/// What you still owe each builder, in plain words.
class BuildersPage extends StatelessWidget {
  const BuildersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    String money(num value) =>
        formatAmount(value, c.currency, arabic: c.arabic);
    final owed = owedByContractor(c.projectRecords)
      ..removeWhere((_, value) => value <= 0);
    final paidTo = <String, num>{};
    for (final r in c.projectRecords) {
      if (!isCommitted(r)) continue;
      final name = '${r['contractor'] ?? ''}'.trim();
      if (name.isEmpty) continue;
      paidTo[name] = (paidTo[name] ?? 0) + paidPortion(r);
    }
    var i = 0;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('homeBuilders'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeroArt(motif: 'hammer', height: 140),
            const SizedBox(height: 16),
            if (owed.isEmpty)
              SectionCard(
                child: EmptyState(
                  title: s.t('nothingOwed'),
                  body: s.t('noDueBody'),
                  icon: Icons.celebration,
                ),
              ),
            for (final entry in owed.entries) ...[
              Builder(builder: (context) {
                final color = blockColor(i++);
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: color,
                        child:
                            const Icon(Icons.handyman, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.key,
                                style: theme.textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            Text(
                              s.t('builderPaidLeft', {
                                'paid': money(paidTo[entry.key] ?? 0),
                                'left': money(entry.value),
                              }),
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      Text(money(entry.value),
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900)),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

/// Extra work: agreed counts in the total, not agreed does not.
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
      appBar: AppBar(title: Text(s.t('homeExtraWork'))),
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HeroArt(motif: 'hammer', height: 140),
              const SizedBox(height: 14),
              Text(s.t('extraHelp'),
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.0,
                children: [
                  ColorBlock(
                    color: blockColor(0),
                    icon: Icons.check_circle,
                    value: money(totals.approvedChanges),
                    label: s.t('extraAgreed'),
                  ),
                  ColorBlock(
                    color: blockColor(1),
                    icon: Icons.help_outline,
                    value: money(totals.pendingChanges),
                    label: s.t('extraNotAgreed'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (changes.isEmpty)
                SectionCard(
                  child: EmptyState(
                    title: s.t('noChangesTitle'),
                    body: s.t('noChangesBody'),
                    icon: Icons.add_circle_outline,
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
