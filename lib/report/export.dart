import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../core/accounting.dart';
import '../data/store.dart';

/// Reports use the one shared accounting: committed is payments plus
/// approved changes only, quotes compare only, pending excluded. The
/// numbers in the file are the numbers on the screen.
Future<File?> buildCsvReport(
  AppController c,
  List<Map<String, dynamic>> records,
) async {
  try {
    final s = c.strings;
    final totals = computeTotals(records);
    final buffer = StringBuffer();
    buffer.writeln('# ${c.spec.name(c.arabic)}');
    buffer.writeln('# ${c.activeProject?['name'] ?? ''}');
    buffer.writeln(
        '# ${s.t('totalCommitted')},${totals.committed}');
    buffer.writeln('# ${s.t('totalPaid')},${totals.paid}');
    buffer.writeln('# ${s.t('totalOwed')},${totals.owed}');
    buffer.writeln('# ${s.t('pendingTotal')},${totals.pendingChanges}');
    buffer.writeln('# ${s.t('quotesTotal')},${totals.quotesTotal}');
    buffer.writeln('# ${s.t('forecast')},${totals.forecast}');
    buffer.writeln(
        'date,title,kind,contractor,room,category,amount,amountPaid,paid,approved,status,note');
    for (final record in records) {
      final date = parseDate(record['due']);
      buffer.writeln([
        date == null ? '' : isoDate(date),
        record['stage'] ?? '',
        record['kind'] ?? '',
        record['contractor'] ?? '',
        record['room'] ?? '',
        record['category'] ?? '',
        record['amount'] ?? '',
        record['amountPaid'] ?? '',
        record['paid'] ?? '',
        record['approved'] ?? '',
        record['status'] ?? '',
        record['note'] ?? '',
      ].map((v) => _csv('$v')).join(','));
    }
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '${c.spec.id}-records.csv'));
    await file.writeAsString(buffer.toString());
    return file;
  } catch (_) {
    return null;
  }
}

String _csv(String value) {
  final needsQuotes =
      value.contains(',') || value.contains('"') || value.contains('\n');
  final escaped = value.replaceAll('"', '""');
  return needsQuotes ? '"$escaped"' : escaped;
}

Future<File?> buildPdfReport(
  AppController c,
  List<Map<String, dynamic>> records,
) async {
  try {
    final arabic = c.arabic;
    final s = c.strings;
    final totals = computeTotals(records);
    final baseData = await rootBundle.load(arabic
        ? 'assets/fonts/almarai/Almarai-Regular.ttf'
        : 'assets/fonts/noto/NotoSans-Regular.ttf');
    final boldData = await rootBundle.load(arabic
        ? 'assets/fonts/almarai/Almarai-Bold.ttf'
        : 'assets/fonts/noto/NotoSans-Bold.ttf');
    final base = pw.Font.ttf(baseData);
    final bold = pw.Font.ttf(boldData);
    String money(num value) => formatAmount(value, c.currency);

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: base, bold: bold),
    );

    pw.Widget summaryRow(String label, num value) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
              pw.Text(money(value),
                  style: pw.TextStyle(font: bold, fontSize: 11)),
            ],
          ),
        );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(c.spec.name(arabic),
                    style: pw.TextStyle(font: bold, fontSize: 20)),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${c.activeProject?['name'] ?? ''} · ${DateTime.now().toIso8601String().substring(0, 10)}',
                  style: const pw.TextStyle(
                      fontSize: 10, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          summaryRow(s.t('originalScope'), totals.originalScope),
          summaryRow(s.t('approvedChanges'), totals.approvedChanges),
          summaryRow(s.t('totalCommitted'), totals.committed),
          summaryRow(s.t('totalPaid'), totals.paid),
          summaryRow(s.t('totalOwed'), totals.owed),
          summaryRow(s.t('pendingTotal'), totals.pendingChanges),
          summaryRow(s.t('quotesTotal'), totals.quotesTotal),
          summaryRow(s.t('expensesTotal'), totals.expensesTotal),
          summaryRow(s.t('forecast'), totals.forecast),
          pw.SizedBox(height: 6),
          pw.Text(s.t('committedNote'),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.Text(s.t('quotesNote'),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: [
              c.spec.record.one(arabic),
              s.t('kindPayment'),
              s.t('whoPaid'),
              s.t('room'),
              s.t('dueDate'),
              s.t('total'),
            ],
            data: [
              for (final record in records)
                [
                  '${record['stage'] ?? ''}',
                  c.spec.choiceText(
                      'kind', '${record['kind'] ?? ''}', arabic),
                  '${record['contractor'] ?? ''}',
                  '${record['room'] ?? ''}',
                  '${record['due'] ?? ''}',
                  money(recordAmount(record)),
                ],
            ],
            headerStyle: pw.TextStyle(font: bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.grey200),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            s.t('privacyBody'),
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '${c.spec.id}-records.pdf'));
    await file.writeAsBytes(await doc.save());
    return file;
  } catch (_) {
    return null;
  }
}

Future<File> backupFile(AppController c) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, '${c.spec.id}-backup.json'));
  await file.writeAsString(c.backupJson());
  return file;
}

Future<void> shareFile(File file, {required String subject}) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: subject),
  );
}
