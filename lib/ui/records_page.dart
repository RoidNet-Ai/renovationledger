import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/accounting.dart';
import '../core/ads/native_ad_card.dart';
import '../core/ads/rewarded_ad.dart';
import '../core/billing.dart';
import 'artwork.dart';
import 'paywall.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

/// Every entry of the active project: search, filter by kind, coloured
/// cards, visible Edit/Delete, the free count and the rewarded entry
/// shown before the free tier runs out.
class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  String _query = '';
  String _kind = 'all';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final all = c.sortedProjectRecords;
    final filtered = all.where((record) {
      if (_kind != 'all' && recordKind(record) != _kind) return false;
      if (_query.trim().isEmpty) return true;
      final haystack = [
        record['stage'],
        record['contractor'],
        record['room'],
        record['note'],
        record['supplier'],
        record['owner'],
      ].join(' ').toLowerCase();
      return haystack.contains(_query.trim().toLowerCase());
    }).toList();

    final kinds = <({String id, String label})>[
      (id: 'all', label: s.t('allKinds')),
      (id: 'payment', label: s.t('kindPayment')),
      (id: 'expense', label: s.t('kindExpense')),
      (id: 'quote', label: s.t('kindQuote')),
      (id: 'change', label: s.t('kindChange')),
      (id: 'material', label: s.t('kindMaterial')),
      (id: 'task', label: s.t('kindTask')),
    ];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addEntryFlow(context),
        icon: const Icon(Icons.add),
        label: Text(s.t('addEntry')),
      ),
      body: fabSafeBody(
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            PageHeader(
              kicker: s.t('tabRecords'),
              title: '${c.activeProject?['name'] ?? s.t('tabRecords')}',
              subtitle: s.t('committedNote'),
            ),
            const SizedBox(height: 14),
            if (!Billing.isPro.value)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: blockColor(1).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.t('freeCount', {
                        'used': '${c.freeUsed}',
                        'limit': '${c.freeLimitEffective}',
                      }),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    ProgressLine(
                      value: c.freeLimitEffective == 0
                          ? 0
                          : c.freeUsed / c.freeLimitEffective,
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
                        } else if (context.mounted) {
                          await showPaywall(context);
                        }
                      },
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(s.t('rewardedAdd10')),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: s.t('searchHint'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < kinds.length; i++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(kinds[i].label),
                        selected: _kind == kinds[i].id,
                        selectedColor:
                            blockColor(i).withValues(alpha: 0.3),
                        onSelected: (_) =>
                            setState(() => _kind = kinds[i].id),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              SectionCard(
                child: EmptyState(
                  title: s.t('noRecordsTitle'),
                  body: s.t('firstEntryBody'),
                  icon: Icons.receipt_long,
                  action: FilledButton.icon(
                    onPressed: () => addEntryFlow(context),
                    icon: const Icon(Icons.add),
                    label: Text(s.t('addFirst')),
                  ),
                ),
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                RecordTile(record: filtered[i]),
                if (i == 3) NativeAdCard(arabic: c.arabic),
                if (recordKind(filtered[i]) == 'quote')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final quote = filtered[i];
                        await c.saveRecord({
                          'id': DateTime.now()
                              .microsecondsSinceEpoch
                              .toString(),
                          'createdAt': DateTime.now().toIso8601String(),
                          'kind': 'payment',
                          'stage': quote['stage'],
                          'contractor': quote['contractor'],
                          'amount': quote['amount'],
                          'room': quote['room'],
                          'due': quote['due'],
                          'paid': false,
                          'approved': true,
                          'note': s.t('acceptQuoteBody'),
                          'projectId': quote['projectId'],
                        });
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                          '${s.t('acceptQuote')}: ${filtered[i]['stage']}'),
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}
