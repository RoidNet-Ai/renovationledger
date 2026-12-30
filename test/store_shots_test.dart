// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: nothing is
// compared by the suite, nothing is painted into the image.
//
//   flutter test test/store_shots_test.dart
//
// Records are seeded through the same prefs keys the app reads, so every screen
// shows a job that is part paid and part owed. The fonts come from store/fonts,
// because this app ships no font assets and a widget test draws boxes without
// them.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:renovationledger/app.dart';
import 'package:renovationledger/core/theme.dart';
import 'package:renovationledger/data/store.dart';
import 'package:renovationledger/ui/profile_page.dart';
import 'package:renovationledger/ui/project_wizard.dart';
import 'package:renovationledger/ui/record_editor.dart';
import 'package:renovationledger/ui/signature_page.dart';
import 'package:renovationledger/ui/tools_page.dart';

/// A kitchen and bathroom job, three months in: the original scope, two
/// approved changes, one change still hanging, most of it paid.
const _entriesEn = [
  {'id': '1', 'stage': 'Demolition and strip-out', 'contractor': 'Aydın Construction', 'kind': 'payment', 'amount': 2400, 'due': '2026-09-18', 'paid': true, 'approved': false, 'note': 'Two days, skips included.'},
  {'id': '2', 'stage': 'Rough plumbing', 'contractor': 'Kaya Plumbing', 'kind': 'quote', 'amount': 5200, 'due': '2026-10-02', 'paid': true, 'approved': false, 'note': 'Pressure tested before closing.'},
  {'id': '3', 'stage': 'Electrical first fix', 'contractor': 'Demir Electric', 'kind': 'payment', 'amount': 3100, 'due': '2026-10-21', 'paid': true, 'approved': false, 'note': 'Rewire of the old ring.'},
  {'id': '4', 'stage': 'Plaster and screed', 'contractor': 'Aydın Construction', 'kind': 'payment', 'amount': 4600, 'due': '2026-11-06', 'paid': true, 'approved': false, 'note': 'Ceilings made good.'},
  {'id': '5', 'stage': 'Kitchen units', 'contractor': 'Orion Kitchens', 'kind': 'quote', 'amount': 9800, 'due': '2026-11-27', 'paid': true, 'approved': false, 'note': 'Deposit and delivery.'},
  {'id': '6', 'stage': 'Worktop, quartz upgrade', 'contractor': 'Orion Kitchens', 'kind': 'change', 'amount': 1450, 'due': '2026-12-04', 'paid': true, 'approved': true, 'note': 'Upgrade from laminate, agreed on site.'},
  {'id': '7', 'stage': 'Tiling, bathroom', 'contractor': 'Yıldız Tiling', 'kind': 'labor', 'amount': 2800, 'due': '2026-12-22', 'paid': false, 'approved': false, 'note': 'Starts Monday, two weeks.'},
  {'id': '8', 'stage': 'Tiles and adhesive', 'contractor': 'Build Depot', 'kind': 'material', 'amount': 1250, 'due': '2026-12-23', 'paid': false, 'approved': false, 'note': 'Delivery Thursday.'},
  {'id': '9', 'stage': 'Second fix and sockets', 'contractor': 'Demir Electric', 'kind': 'payment', 'amount': 1900, 'due': '2027-01-09', 'paid': false, 'approved': false, 'note': 'After tiling.'},
  {'id': '11', 'stage': 'Two sockets in the island', 'contractor': 'Demir Electric', 'kind': 'change', 'amount': 380, 'due': '2026-12-30', 'paid': false, 'approved': false, 'note': 'Asked for this week, no figure yet.'},
  {'id': '10', 'stage': 'Shower niche, extra', 'contractor': 'Yıldız Tiling', 'kind': 'change', 'amount': 620, 'due': '2026-12-28', 'paid': false, 'approved': false, 'note': 'Not approved yet: builder asked on Friday.'},
];

const _entriesAr = [
  {'id': '1', 'stage': 'الهدم والإزالة', 'contractor': 'إنشاءات أيدن', 'kind': 'payment', 'amount': 2400, 'due': '2026-09-18', 'paid': true, 'approved': false, 'note': 'يومان مع الحاويات.'},
  {'id': '2', 'stage': 'تمديدات السباكة', 'contractor': 'سباكة كايا', 'kind': 'quote', 'amount': 5200, 'due': '2026-10-02', 'paid': true, 'approved': false, 'note': 'اختبار ضغط قبل الإغلاق.'},
  {'id': '3', 'stage': 'الكهرباء، التمديد الأول', 'contractor': 'كهرباء دمير', 'kind': 'payment', 'amount': 3100, 'due': '2026-10-21', 'paid': true, 'approved': false, 'note': 'إعادة تأسيس الدارة القديمة.'},
  {'id': '4', 'stage': 'الجبس والأرضية', 'contractor': 'إنشاءات أيدن', 'kind': 'payment', 'amount': 4600, 'due': '2026-11-06', 'paid': true, 'approved': false, 'note': 'تسوية الأسقف.'},
  {'id': '5', 'stage': 'وحدات المطبخ', 'contractor': 'مطابخ أوريون', 'kind': 'quote', 'amount': 9800, 'due': '2026-11-27', 'paid': true, 'approved': false, 'note': 'دفعة الحجز والتسليم.'},
  {'id': '6', 'stage': 'سطح العمل، ترقية الكوارتز', 'contractor': 'مطابخ أوريون', 'kind': 'change', 'amount': 1450, 'due': '2026-12-04', 'paid': true, 'approved': true, 'note': 'ترقية من اللامينيت، اتُّفق عليها في الموقع.'},
  {'id': '7', 'stage': 'بلاط الحمام', 'contractor': 'بلاط يلدز', 'kind': 'labor', 'amount': 2800, 'due': '2026-12-22', 'paid': false, 'approved': false, 'note': 'يبدأ الاثنين، أسبوعان.'},
  {'id': '8', 'stage': 'البلاط واللاصق', 'contractor': 'مستودع البناء', 'kind': 'material', 'amount': 1250, 'due': '2026-12-23', 'paid': false, 'approved': false, 'note': 'التسليم الخميس.'},
  {'id': '9', 'stage': 'التشطيب الثاني والمقابس', 'contractor': 'كهرباء دمير', 'kind': 'payment', 'amount': 1900, 'due': '2027-01-09', 'paid': false, 'approved': false, 'note': 'بعد البلاط.'},
  {'id': '11', 'stage': 'مقبسان في الجزيرة', 'contractor': 'كهرباء دمير', 'kind': 'change', 'amount': 380, 'due': '2026-12-30', 'paid': false, 'approved': false, 'note': 'طُلب هذا الأسبوع، بلا رقم بعد.'},
  {'id': '10', 'stage': 'تجويف الدش، عمل إضافي', 'contractor': 'بلاط يلدز', 'kind': 'change', 'amount': 620, 'due': '2026-12-28', 'paid': false, 'approved': false, 'note': 'لم يُعتمد بعد: طلبه المقاول الجمعة.'},
];

/// The job sheet, as the profile shows it: this renovation's own name, budget,
/// contingency and rooms.
const _projectEn = {
  'id': 'p1',
  'name': 'Flat renovation, Kadıköy',
  'budget': 42000,
  'contingencyPct': 10,
  'rooms': [
    {'name': 'Kitchen', 'budget': 22000},
    {'name': 'Bathroom', 'budget': 12000},
    {'name': 'Living room', 'budget': 8000},
  ],
};

const _projectAr = {
  'id': 'p1',
  'name': 'ترميم الشقة، قاضي كوي',
  'budget': 42000,
  'contingencyPct': 10,
  'rooms': [
    {'name': 'المطبخ', 'budget': 22000},
    {'name': 'الحمام', 'budget': 12000},
    {'name': 'الصالة', 'budget': 8000},
  ],
};

/// A job a few weeks in: the first chapter of the clauses read, the second
/// half read, so the library's bars are not all at zero.
const _tasks = <String, bool>{
  'a1t1': true, 'a1t2': true, 'a2t1': true, 'a2t2': true, 'a3t1': true, 'a3t2': true,
  'a3t3': true, 'a4t1': true, 'b9t1': true, 'b9t2': true, 'b1t1': true, 'b1t2': true,
  'b1t3': true, 'b2t1': true, 'b2t2': true, 'b3t1': true, 'c1t1': true, 'c1t2': true,
};

/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
const String _captureSubdir = String.fromEnvironment('CAPTURE_SUBDIR', defaultValue: 'captures');

/// The capture pass's device pixel ratio: 3 on a phone, 2 on an iPad, whose
/// 2064x2752 is 1032x1376 points. It is the same number the image is written
/// at, so a capture is exactly the window the test asked for.
const int _dpr = int.fromEnvironment('SHOT_DPR', defaultValue: 3);

String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/$_captureSubdir';
    d = d.parent;
  }
  return 'store/$_captureSubdir';
}

Future<ByteData> _fontBytes(String name) async {
  final bytes = await File('store/fonts/$name').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(_fontBytes('NotoSans-Regular.ttf'))
    ..addFont(_fontBytes('NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'))
    ..addFont(_fontBytes('Almarai-ExtraBold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppController> _boot({required bool arabic}) async {
  // Every capture is its own pump, and the app is booted again for each
  // language. Without the reset the second boot hangs on a getInstance() whose
  // completer the previous boot already completed.
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(arabic ? _entriesAr : _entriesEn),
    'projects': jsonEncode([arabic ? _projectAr : _projectEn]),
    'active_project': 'p1',
    'tasks': jsonEncode(_tasks),
    'intro_seen': true,
    'language': arabic ? 'ar' : 'en',
    'currency': 'USD',
  });
  return AppController.load();
}

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final path = '${captureDir()}/$name.png';
  if (File(path).existsSync()) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr.toDouble());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

/// The app's own theme and scope around one page, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _pumpPage(
  WidgetTester tester,
  AppController controller,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: AppScope(
        controller: controller,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(controller.spec, Brightness.light,
              arabic: controller.arabic),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed.
  testWidgets('capture en and ar frames', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final parts = const String.fromEnvironment('SHOT_SIZE', defaultValue: '1170x2900').split('x');
    tester.view.physicalSize = Size(double.parse(parts[0]), double.parse(parts[1]));
    tester.view.devicePixelRatio = _dpr.toDouble();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final controller = await _boot(arabic: arabic);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Tab one: the stage line, which is what this app opens on.
      await _shoot(tester, key, 'tab_signature$suffix');

      final nav = controller.spec.nav;
      for (var i = 1; i < nav.length; i++) {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await _shoot(tester, key, 'tab_${nav[i]}$suffix');
      }

      // The change orders, one tap from the stage line.
      final changesKey = GlobalKey();
      await _pumpPage(tester, controller, changesKey, const ChangeOrdersPage());
      await _shoot(tester, changesKey, 'changes$suffix');

      // The budget calculator, opened with the job's own numbers in it.
      final toolKey = GlobalKey();
      await _pumpPage(
        tester,
        controller,
        toolKey,
        ToolPage(tool: controller.spec.tools.first),
      );
      // A calculator with empty fields is not a frame: it says "fill the
      // fields". The job's own numbers go in, and the result is the app's.
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '32500');
      await tester.enterText(fields.at(1), '26550');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _shoot(tester, toolKey, 'tool_remaining$suffix');

      // Two more of the job's own calculators, each opened with this
      // renovation's numbers in it: paint for the walls, tiles for the floor.
      for (final shot in const [('paint', '168', '12'), ('stage', '42000', '25')]) {
        final calcKey = GlobalKey();
        final tool = controller.spec.tools.firstWhere((t) => t.id == shot.$1);
        await _pumpPage(tester, controller, calcKey, ToolPage(tool: tool));
        final inputs = find.byType(TextField);
        await tester.enterText(inputs.at(0), shot.$2);
        await tester.enterText(inputs.at(1), shot.$3);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await _shoot(tester, calcKey, 'tool_${shot.$1}$suffix');
      }

      // The edit form for one change order, opened with that order's own
      // answers in it: the wizard the user fills, never an empty one.
      final editKey = GlobalKey();
      await _pumpPage(
        tester,
        controller,
        editKey,
        RecordEditorPage(
          record: Map<String, dynamic>.from(
              arabic ? _entriesAr[5] : _entriesEn[5]),
        ),
      );
      await _shoot(tester, editKey, 'record_editor$suffix');

      // The job sheet: this renovation's own name, budget and rooms.
      final projectKey = GlobalKey();
      await _pumpPage(tester, controller, projectKey,
          ProjectWizardPage(project: arabic ? _projectAr : _projectEn));
      await _shoot(tester, projectKey, 'project$suffix');

      // What the app holds about the job, which is where a contractor's
      // questions get answered from.
      final profileKey = GlobalKey();
      await _pumpPage(tester, controller, profileKey, const ProfilePage());
      await _shoot(tester, profileKey, 'profile$suffix');

      // The record editor is not captured: it calls AppScope.of in initState,
      // which throws before it draws (an engine-level defect, reported). A
      // frame of a screen that cannot open is not art.

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  }, timeout: const Timeout(Duration(seconds: 240)));
}
