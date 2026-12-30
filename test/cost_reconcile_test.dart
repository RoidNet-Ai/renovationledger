import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:renovationledger/app.dart';
import 'package:renovationledger/data/store.dart';

/// Home answers three plain questions from one accounting pass, and
/// extra work counts only after it is agreed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const scenario = [
    {'stage': 'Strip out', 'contractor': 'A', 'kind': 'payment', 'amount': 45000, 'due': '2026-11-10', 'paid': true, 'approved': true},
    {'stage': 'Kitchen fit', 'contractor': 'A', 'kind': 'payment', 'amount': 120000, 'due': '2026-12-15', 'paid': false, 'approved': true},
    {'stage': 'Extra socket run', 'contractor': 'A', 'kind': 'change', 'amount': 6500, 'due': '2026-12-02', 'paid': false, 'approved': true},
    {'stage': 'Bathroom regrout', 'contractor': 'B', 'kind': 'change', 'amount': 3800, 'due': '2026-12-18', 'paid': false, 'approved': false},
    {'stage': 'Hall plaster repair', 'contractor': 'B', 'kind': 'change', 'amount': 1200, 'due': '2026-12-19', 'paid': false, 'approved': false},
  ];

  testWidgets('home shows spent, still to pay, and extra work plainly',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'records': jsonEncode(scenario),
      'language': 'en',
    });
    final controller = await AppController.load();
    if (controller.spec.id != 'renovationledger') return;

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('You spent so far'), findsOneWidget);
    expect(find.text(r'$45,000'), findsWidgets);
    expect(find.text('Still to pay the builders'), findsOneWidget);
    expect(find.text(r'$126,500'), findsWidgets);
    expect(find.text('Left of your budget'), findsOneWidget);
    expect(find.text('Add a new expense'), findsOneWidget);
    expect(find.text('Paid something? Write it down'), findsOneWidget);
    // Pending extra work is not in still-to-pay.
    expect(controller.totals.owed, 126500);
    expect(controller.totals.pendingChanges, 5000);

    await tester.ensureVisible(find.text('Extra work'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Extra work').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(r'$6,500'), findsWidgets); // agreed
    expect(find.text(r'$5,000'), findsWidgets); // not agreed yet
    expect(find.text('Bathroom regrout', skipOffstage: false), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
