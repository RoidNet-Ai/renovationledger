import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:renovationledger/core/l10n.dart';

/// Muhammad, 2026-12-30: Arabic must be the Arabic people actually use,
/// clear common phrases, never literal translation or accounting jargon.
void main() {
  const banned = [
    'ملتزم',
    'معلّق',
    'معلقة',
    'احتياطي الأمان',
    'أمر تغيير',
    'أوامر التغيير',
    'القيود',
    'سجلاتك',
    'التوقع =',
    'اعتمد',
    'معتمد',
  ];

  test('Arabic UI strings carry no banned jargon', () {
    for (final entry in baseStrings['ar']!.entries) {
      for (final word in banned) {
        expect(entry.value.contains(word), isFalse,
            reason: '${entry.key} contains "$word": ${entry.value}');
      }
    }
  });

  test('spec Arabic strings and example carry no banned jargon', () {
    final spec =
        jsonDecode(File('assets/spec.json').readAsStringSync()) as Map;
    final arStrings = (spec['strings'] as Map)['ar'] as Map;
    for (final entry in arStrings.entries) {
      for (final word in banned) {
        expect('${entry.value}'.contains(word), isFalse,
            reason: 'spec ${entry.key} contains "$word"');
      }
    }
    expect('${spec['taglineAr']}'.contains('أمر تغيير'), isFalse);
    final exampleAr = (spec['exampleI18n'] as Map)['ar'] as List;
    for (final row in exampleAr) {
      for (final entry in (row as Map).entries) {
        if (entry.key == 'kind' || entry.key == 'due') continue;
        final value = entry.value;
        if (value is String) {
          // No English sentences in the Arabic example.
          expect(RegExp(r'[A-Za-z]{3,}').hasMatch(value), isFalse,
              reason: 'English in Arabic example: $value');
        }
      }
    }
  });

  test('home plain labels exist in both languages', () {
    for (final key in [
      'spentSoFar',
      'stillToPay',
      'leftOfBudget',
      'addExpenseBtn',
      'addPaymentBtn',
    ]) {
      expect(baseStrings['ar']![key], isNotNull, reason: key);
      expect(baseStrings['en']![key], isNotNull, reason: key);
    }
    expect(baseStrings['ar']!['spentSoFar'], 'صرفت حتى الآن');
    expect(baseStrings['ar']!['stillToPay'], 'باقي عليك للمقاولين');
    expect(baseStrings['ar']!['tabRecords'], 'مصاريفي');
  });

  test('purpose is plain in both languages, no accounting jargon', () {
    expect(baseStrings['ar']!['intro1Title'], 'دفتر ترميم بيتك');
    expect(baseStrings['en']!['intro1Title'],
        'Your home renovation notebook');
    expect(baseStrings['ar']!['purposeLine'],
        'مصاريف ترميم بيتك في مكان واحد');
    expect(baseStrings['en']!['purposeLine'],
        'All your renovation costs in one place');
    expect(baseStrings['ar']!['kindQ'], 'ماذا دفعت؟');
    expect(baseStrings['en']!['kindQ'], 'What did you pay for?');
    const bannedEn = ['committed', 'pending change', 'change order', 'ledger'];
    for (final entry in baseStrings['en']!.entries) {
      for (final word in bannedEn) {
        expect(entry.value.toLowerCase().contains(word), isFalse,
            reason: '${entry.key} contains "$word": ${entry.value}');
      }
    }
    const bannedAr2 = ['ملتزم', 'معلّق', 'قيود', 'احتياطي', 'التوقع', 'لسا', 'فلوس', 'تقدر', 'قبل ما', 'بالغلط'];
    for (final entry in baseStrings['ar']!.entries) {
      for (final word in bannedAr2) {
        expect(entry.value.contains(word), isFalse,
            reason: '${entry.key} contains "$word"');
      }
    }
  });
}
