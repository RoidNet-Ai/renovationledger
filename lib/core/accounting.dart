/// The one shared accounting rule for every screen, the CSV and the PDF.
///
/// Committed money is ONLY stage payments plus approved change orders.
/// Quotes are comparison-only and never enter any total. Pending
/// (unapproved) change orders are shown separately and excluded.
/// Expenses, materials and labour notes are tracked for information and
/// forecasts; they never add to committed, so the same money is never
/// counted twice (a material bought inside a stage payment stays one
/// amount). Paid is the paid portion of committed items only.
library;

num recordAmount(Map<String, dynamic> record) {
  final value = record['amount'];
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

String recordKind(Map<String, dynamic> record) =>
    '${record['kind'] ?? 'payment'}';

bool isCommitted(Map<String, dynamic> record) {
  final kind = recordKind(record);
  if (kind == 'payment') return true;
  if (kind == 'change') return record['approved'] == true;
  return false;
}

bool isPendingChange(Map<String, dynamic> record) =>
    recordKind(record) == 'change' && record['approved'] != true;

/// The paid part of one committed item: an explicit partial amount wins,
/// otherwise the paid flag means the whole amount.
num paidPortion(Map<String, dynamic> record) {
  if (!isCommitted(record)) return 0;
  final partial = record['amountPaid'];
  if (partial is num && partial > 0) {
    final amount = recordAmount(record);
    return partial > amount ? amount : partial;
  }
  if (partial is String) {
    final parsed = num.tryParse(partial) ?? 0;
    if (parsed > 0) {
      final amount = recordAmount(record);
      return parsed > amount ? amount : parsed;
    }
  }
  return record['paid'] == true ? recordAmount(record) : 0;
}

class LedgerTotals {
  const LedgerTotals({
    required this.originalScope,
    required this.approvedChanges,
    required this.committed,
    required this.paid,
    required this.owed,
    required this.pendingChanges,
    required this.pendingCount,
    required this.quotesTotal,
    required this.expensesTotal,
    required this.materialsPlanned,
    required this.forecast,
  });

  /// Stage payments only: the original scope as agreed.
  final num originalScope;

  /// Approved change orders only.
  final num approvedChanges;

  /// originalScope + approvedChanges. Nothing else ever enters.
  final num committed;

  /// Paid portion of committed items.
  final num paid;

  /// committed - paid.
  final num owed;

  /// Unapproved change orders: visible, excluded from committed.
  final num pendingChanges;
  final int pendingCount;

  /// Quotes, for comparison only.
  final num quotesTotal;

  /// Day-to-day expenses, information only (never double-counted).
  final num expensesTotal;

  /// Materials not yet bought or not yet paid for, information only.
  final num materialsPlanned;

  /// committed + pending changes + planned materials. A planning figure,
  /// labelled as a forecast everywhere it appears.
  final num forecast;
}

LedgerTotals computeTotals(List<Map<String, dynamic>> records) {
  num original = 0;
  num approved = 0;
  num paid = 0;
  num pending = 0;
  var pendingCount = 0;
  num quotes = 0;
  num expenses = 0;
  num materialsPlanned = 0;
  for (final record in records) {
    final amount = recordAmount(record);
    switch (recordKind(record)) {
      case 'payment':
        original += amount;
        paid += paidPortion(record);
      case 'change':
        if (record['approved'] == true) {
          approved += amount;
          paid += paidPortion(record);
        } else {
          pending += amount;
          pendingCount++;
        }
      case 'quote':
        quotes += amount;
      case 'expense':
      case 'labor':
        expenses += amount;
      case 'material':
        final status = '${record['status'] ?? 'planned'}';
        if (status != 'bought' && record['paid'] != true) {
          final qty = record['qty'];
          final unitPrice = record['unitPrice'];
          if (amount > 0) {
            materialsPlanned += amount;
          } else if (qty is num && unitPrice is num) {
            materialsPlanned += qty * unitPrice;
          }
        }
      default:
        break;
    }
  }
  final committed = original + approved;
  return LedgerTotals(
    originalScope: original,
    approvedChanges: approved,
    committed: committed,
    paid: paid,
    owed: committed - paid,
    pendingChanges: pending,
    pendingCount: pendingCount,
    quotesTotal: quotes,
    expensesTotal: expenses,
    materialsPlanned: materialsPlanned,
    forecast: committed + pending + materialsPlanned,
  );
}

/// What is still owed to each contractor, from committed items only.
Map<String, num> owedByContractor(List<Map<String, dynamic>> records) {
  final map = <String, num>{};
  for (final record in records) {
    if (!isCommitted(record)) continue;
    final name = '${record['contractor'] ?? ''}'.trim();
    if (name.isEmpty) continue;
    map[name] =
        (map[name] ?? 0) + recordAmount(record) - paidPortion(record);
  }
  final entries = map.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return {for (final e in entries) e.key: e.value};
}

/// Committed, paid and owed per room or area.
Map<String, ({num committed, num paid, num owed, num expenses})> totalsByRoom(
  List<Map<String, dynamic>> records,
) {
  final map = <String, ({num committed, num paid, num owed, num expenses})>{};
  for (final record in records) {
    final room = '${record['room'] ?? ''}'.trim();
    if (room.isEmpty) continue;
    final current =
        map[room] ?? (committed: 0, paid: 0, owed: 0, expenses: 0);
    if (isCommitted(record)) {
      final amount = recordAmount(record);
      final paidPart = paidPortion(record);
      map[room] = (
        committed: current.committed + amount,
        paid: current.paid + paidPart,
        owed: current.owed + amount - paidPart,
        expenses: current.expenses,
      );
    } else if (recordKind(record) == 'expense' ||
        recordKind(record) == 'labor') {
      map[room] = (
        committed: current.committed,
        paid: current.paid,
        owed: current.owed,
        expenses: current.expenses + recordAmount(record),
      );
    }
  }
  return map;
}

/// Expense spend per category, information only.
Map<String, num> expensesByCategory(List<Map<String, dynamic>> records) {
  final map = <String, num>{};
  for (final record in records) {
    final kind = recordKind(record);
    if (kind != 'expense' && kind != 'labor' && kind != 'material') continue;
    final category = '${record['category'] ?? ''}'.trim();
    if (category.isEmpty) continue;
    map[category] = (map[category] ?? 0) + recordAmount(record);
  }
  final entries = map.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return {for (final e in entries) e.key: e.value};
}
