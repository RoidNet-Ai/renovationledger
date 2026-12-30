import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/accounting.dart';
import '../data/store.dart';
import 'artwork.dart';
import 'record_editor.dart';
import 'widgets.dart';

String kindLabel(BuildContext context, String kind) {
  final s = AppScope.of(context).strings;
  return switch (kind) {
    'payment' => s.t('kindPayment'),
    'expense' => s.t('kindExpense'),
    'quote' => s.t('kindQuote'),
    'change' => s.t('kindChange'),
    'material' => s.t('kindMaterial'),
    'task' => s.t('kindTask'),
    _ => s.t('kindPayment'),
  };
}

String statusLabel(BuildContext context, Map<String, dynamic> record) {
  final s = AppScope.of(context).strings;
  final kind = recordKind(record);
  if (kind == 'change' && record['approved'] != true) return s.t('pending');
  if (kind == 'change') return s.t('approved');
  if (kind == 'task') {
    return record['done'] == true ? s.t('done') : s.t('pending');
  }
  if (kind == 'material') {
    return switch ('${record['status'] ?? 'planned'}') {
      'ordered' => s.t('statusOrdered'),
      'bought' => s.t('statusBought'),
      _ => s.t('statusPlanned'),
    };
  }
  if (kind == 'quote') return s.t('quotes');
  final amount = recordAmount(record);
  final paid = paidPortion(record);
  if (amount > 0 && paid >= amount) return s.t('statusPaid');
  if (paid > 0) return s.t('statusPartial');
  return s.t('statusDue');
}

/// One entry as a coloured card with visible Edit and Delete buttons.
class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.record});
  final Map<String, dynamic> record;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final kind = recordKind(record);
    final color = colorForName(kind);
    final title = '${record['stage'] ?? ''}';
    final amount = recordAmount(record);
    final date = parseDate(record['due']);
    final photo = '${record['invoice'] ?? ''}';
    final meta = <String>[
      kindLabel(context, kind),
      if ('${record['contractor'] ?? ''}'.isNotEmpty)
        '${record['contractor']}',
      if ('${record['room'] ?? ''}'.isNotEmpty) '${record['room']}',
      if (date != null) formatDate(date, c.arabic),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  child: Icon(kindIcon(kind), color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900)),
                      Text(meta, style: theme.textTheme.bodyMedium),
                      if ('${record['note'] ?? ''}'.isNotEmpty)
                        Text('${record['note']}',
                            style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (kind != 'task')
                      Text(
                        formatAmount(amount, c.currency, arabic: c.arabic),
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ConstrainedBox(constraints: const BoxConstraints(maxWidth: 120), child: FittedBox(fit: BoxFit.scaleDown, child: Pill(text: statusLabel(context, record)))),
                  ],
                ),
              ],
            ),
            if (photo.isNotEmpty && File(photo).existsSync()) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(File(photo),
                    height: 160, width: double.infinity, fit: BoxFit.cover),
              ),
            ],
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (kind == 'change' && record['approved'] != true)
                  TextButton.icon(
                    onPressed: () async {
                      final updated = {...record, 'approved': true};
                      updated.remove('example');
                      await c.saveRecord(updated);
                    },
                    icon: const Icon(Icons.verified_outlined, size: 18),
                    label: Text(s.t('approveChange')),
                  ),
                if (kind == 'task')
                  TextButton.icon(
                    onPressed: () async {
                      final updated = {
                        ...record,
                        'done': record['done'] != true,
                      };
                      updated.remove('example');
                      await c.saveRecord(updated);
                    },
                    icon: const Icon(Icons.task_alt, size: 18),
                    label: Text(record['done'] == true
                        ? s.t('markNotDone')
                        : s.t('markDone')),
                  ),
                EditDeleteButtons(
                  onEdit: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RecordEditorPage(record: record),
                    ),
                  ),
                  onDelete: () async {
                    if (await confirmDelete(context, title)) {
                      await c.deleteRecord('${record['id']}');
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
