import 'package:flutter_test/flutter_test.dart';

import 'package:renovationledger/core/accounting.dart';

void main() {
  test('only payments and approved changes are committed', () {
    final totals = computeTotals([
      {'kind': 'payment', 'amount': 1000, 'paid': true, 'contractor': 'A'},
      {'kind': 'payment', 'amount': 2000, 'paid': false, 'amountPaid': 500, 'contractor': 'A'},
      {'kind': 'change', 'amount': 300, 'approved': true, 'paid': false, 'contractor': 'B'},
      {'kind': 'change', 'amount': 999, 'approved': false, 'contractor': 'B'},
      {'kind': 'quote', 'amount': 5000, 'contractor': 'C'},
      {'kind': 'expense', 'amount': 400, 'category': 'paint'},
      {'kind': 'material', 'amount': 250, 'status': 'planned'},
      {'kind': 'task', 'amount': 0},
    ]);
    expect(totals.originalScope, 3000);
    expect(totals.approvedChanges, 300);
    expect(totals.committed, 3300);
    expect(totals.paid, 1500);
    expect(totals.owed, 1800);
    expect(totals.pendingChanges, 999);
    expect(totals.pendingCount, 1);
    expect(totals.quotesTotal, 5000);
    expect(totals.expensesTotal, 400);
    expect(totals.materialsPlanned, 250);
    expect(totals.forecast, 3300 + 999 + 250);
  });

  test('owed per contractor uses committed items only', () {
    final owed = owedByContractor([
      {'kind': 'payment', 'amount': 1000, 'paid': false, 'contractor': 'A'},
      {'kind': 'quote', 'amount': 9000, 'contractor': 'A'},
      {'kind': 'change', 'amount': 500, 'approved': false, 'contractor': 'A'},
      {'kind': 'expense', 'amount': 700, 'contractor': 'A'},
    ]);
    expect(owed['A'], 1000);
  });
}
