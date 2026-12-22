import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/demo.dart';
import 'package:sultan/data/ledger.dart';
import 'package:sultan/data/store.dart';
import 'package:sultan/features/more/more_screen.dart';

void main() {
  setUpAll(initializeDateFormatting);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<Ledger> ledger() async => Ledger(await db.watchEntries().first);

  test('a zero budget removes the limit', () async {
    await db.setBudget(Category.food, const Money(5000));
    await db.setBudget(Category.food, const Money(7000));
    expect((await db.watchBudgets().first).single.limit, const Money(7000));
    await db.setBudget(Category.food, Money.zero);
    expect(await db.watchBudgets().first, isEmpty);
  });

  test('deleting a goal frees its money', () async {
    await db.putGoal(const Goal(id: 'g', name: 'g', target: Money(9000)));
    await db.putEntry(
      newEntry(
        kind: EntryKind.setAside,
        amount: const Money(4000),
        category: Category.goal,
        date: DateTime(2026),
        goalId: 'g',
      ),
    );
    expect((await ledger()).balance, const Money(-4000));
    await db.deleteGoal('g');
    expect((await ledger()).balance, Money.zero);
  });

  test('purifying records the donation and clears the reminder', () async {
    await db.putEntry(
      newEntry(
        kind: EntryKind.income,
        amount: const Money(2000),
        category: Category.otherIncome,
        date: DateTime(2026),
        purity: Purity.toPurify,
      ),
    );
    final before = await ledger();
    await db.purify(
      before.doubtful,
      newEntry(
        kind: EntryKind.expense,
        amount: before.toPurify,
        category: Category.charity,
        date: DateTime(2026, 1, 2),
      ),
    );
    final after = await ledger();
    expect(after.toPurify, Money.zero);
    expect(after.balance, Money.zero);
  });

  test('sample data is dated in the past and wipes clean', () async {
    final now = DateTime(2026, 3, 1, 9);
    await seedDemo(db, now, arabic: true);
    final entries = (await ledger()).entries;
    expect(entries, isNotEmpty);
    expect(entries.every((e) => !e.date.isAfter(now)), isTrue);
    await db.wipe();
    expect((await ledger()).entries, isEmpty);
    expect(await db.watchGamiyat().first, isEmpty);
  });

  test('CSV escapes quotes and disarms formulas', () async {
    await db.putEntry(
      newEntry(
        kind: EntryKind.expense,
        amount: const Money(12500),
        category: Category.food,
        date: DateTime(2026, 6, 1),
        note: '=1+1 "x"',
      ),
    );
    final csv = entriesToCsv(
      (await ledger()).entries,
      categoryName: (c) => c.name,
    );
    expect(
      csv.split('\r\n').last,
      '2026-06-01,expense,"food",-12.500,"\'=1+1 ""x"""',
    );
  });
}
