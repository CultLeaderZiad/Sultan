import 'package:flutter_test/flutter_test.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/ledger.dart';
import 'package:sultan/data/store.dart';
import 'package:sultan/features/reports/recap.dart';
import 'package:sultan/features/sadaqah/sadaqah_screen.dart';

Entry entry(
  EntryKind kind,
  int amount, {
  int day = 1,
  Category category = Category.food,
  String note = '',
}) => newEntry(
  kind: kind,
  amount: Money(amount * 1000),
  category: category,
  date: DateTime(2026, 6, day, 12),
  note: note,
);

void main() {
  test('a recap counts only the days so far', () {
    final ledger = Ledger([
      entry(EntryKind.income, 4000),
      entry(EntryKind.setAside, 1000),
      entry(EntryKind.expense, 300, day: 2),
      entry(EntryKind.expense, 100, day: 3, category: Category.bills),
    ]);
    // 3000 over 30 days is 100 a day: day 2 is over, day 3 is exactly on it.
    final recap = Recap(ledger, DateTime(2026, 6), DateTime(2026, 6, 10));
    expect(recap.days, 10);
    expect(recap.daysWithin, 9);
    expect(recap.savedPercent, 25);
    expect(recap.topCategory, Category.food);
    expect(recap.topPercent, 75);
    expect(Recap(ledger, DateTime(2026, 6), DateTime(2026, 8, 1)).days, 30);
  });

  test('a recap never names charity and rounds like the reports', () {
    final recap = Recap(
      Ledger([
        entry(EntryKind.income, 4000),
        entry(EntryKind.expense, 653, category: Category.charity),
        entry(EntryKind.expense, 347),
      ]),
      DateTime(2026, 6),
      DateTime(2026, 6, 10),
    );
    expect(recap.topCategory, Category.food);
    expect(recap.topPercent, 35);
  });

  test('sadaqah leaves out zakat and purified income in both languages', () {
    Entry charity(String note) =>
        entry(EntryKind.expense, 50, category: Category.charity, note: note);
    final given = sadaqahEntries([
      charity(''),
      charity('Mosque'),
      charity('Zakat'),
      charity('زكاة المال'),
      charity('Purifying doubtful income'),
      charity('تطهير دخل فيه شبهة'),
      entry(EntryKind.expense, 50),
    ]);
    expect(given.map((e) => e.note), ['', 'Mosque']);
  });
}
