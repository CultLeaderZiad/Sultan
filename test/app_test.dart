import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sultan/app/app.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/demo.dart';
import 'package:sultan/data/metal_price_service.dart';
import 'package:sultan/data/providers.dart';

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 6, 21, 12);

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    bool arabic = true,
    bool onboarded = true,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({
      'arabic': arabic,
      'onboarded': onboarded,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          nowProvider.overrideWithValue(now),
          metalPriceServiceProvider.overrideWithValue(
            MetalPriceService(MockClient((_) async => http.Response('', 503))),
          ),
        ],
        child: const SultanApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Unmounts the app so drift's stream timers finish inside the test.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('first run asks for a name, then opens home', (tester) async {
    await pumpApp(tester, onboarded: false);
    expect(find.text('كن سلطان مالك'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'عمر');
    await tester.ensureVisible(find.text('ابدأ'));
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(find.text('أهلاً عمر'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an expense typed in Arabic digits is saved', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('سجّل مصروف'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب مبلغ أكبر من صفر'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '١٢٥٫٥');
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    final saved = (await tester.runAsync(() => db.watchEntries().first))!;
    expect(saved.single.amount.milli, 125500);
    await close(tester);
  });

  testWidgets('a swiped entry can be brought back', (tester) async {
    await tester.runAsync(() => seedDemo(db, now, arabic: false));
    await pumpApp(tester, arabic: false);
    await tester.tap(find.text('Entries'));
    await tester.pumpAndSettle();
    final before = (await tester.runAsync(() => db.watchEntries().first))!;
    await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Entry deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final after = (await tester.runAsync(() => db.watchEntries().first))!;
    expect(after.length, before.length);
    await close(tester);
  });

  // Layout overflows fail these tests by themselves.
  for (final arabic in [true, false]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('every screen fits: arabic=$arabic, text x$scale', (
        tester,
      ) async {
        await tester.runAsync(() => seedDemo(db, now, arabic: arabic));
        await pumpApp(tester, arabic: arabic, textScale: scale);
        final nav = find.byType(NavigationDestination);
        for (var i = 1; i < 5; i++) {
          await tester.tap(nav.at(i));
          await tester.pumpAndSettle();
          if (i == 2) {
            for (final tab in [1, 2]) {
              await tester.tap(find.byType(Tab).at(tab));
              await tester.pumpAndSettle();
            }
          }
        }
        for (final icon in [
          Icons.cloud_outlined,
          Icons.diamond_outlined,
          Icons.auto_awesome_outlined,
          Icons.forum_outlined,
          Icons.bar_chart,
          Icons.favorite_outline,
          Icons.menu_book_outlined,
        ]) {
          await tester.ensureVisible(find.byIcon(icon));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(icon));
          await tester.pumpAndSettle();
          final context = tester.element(find.byType(AppBar).last);
          Navigator.of(context).pop();
          await tester.pumpAndSettle();
        }
        await close(tester);
      });
    }
  }
}
