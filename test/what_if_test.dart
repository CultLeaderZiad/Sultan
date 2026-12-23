import 'package:flutter_test/flutter_test.dart';
import 'package:sultan/core/dates.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/ledger.dart';
import 'package:sultan/data/store.dart';
import 'package:sultan/features/home/what_if.dart';
import 'package:sultan/features/plan/goals_tab.dart';
import 'package:sultan/features/transactions/entry_sheet.dart';

Money egp(int n) => Money(n * 1000);

DailyAllowance allowance({int daysLeft = 9}) => DailyAllowance(
  perDay: egp(900),
  spentToday: egp(100),
  monthRemaining: egp(900 * daysLeft - 100),
  daysLeft: daysLeft,
  hasIncome: true,
);

void main() {
  test('a purchase inside today leaves the daily figure alone', () {
    final effect = PurchaseEffect(allowance(), egp(800));
    expect(effect.fitsToday, isTrue);
    expect(effect.leftToday, Money.zero);
    expect(effect.perDayFromTomorrow, egp(900));
  });

  test('a larger purchase is spread over the days after today', () {
    final effect = PurchaseEffect(allowance(), egp(1600));
    expect(effect.fitsToday, isFalse);
    expect(effect.leftToday, egp(-800));
    expect(effect.perDayFromTomorrow, egp(800));
  });

  test('matches what the ledger says once the purchase is recorded', () {
    final day = DateTime(2026, 6, 10, 12);
    Entry entry(EntryKind kind, int amount) => newEntry(
      kind: kind,
      amount: egp(amount),
      category: Category.food,
      date: day,
    );
    final before = [entry(EntryKind.income, 21000)];
    final effect = PurchaseEffect(Ledger(before).allowance(day), egp(3000));
    final after = [...before, entry(EntryKind.expense, 3000)];
    final tomorrow = Ledger(after).allowance(DateTime(2026, 6, 11, 12));
    expect(effect.leftToday, Ledger(after).allowance(day).leftToday);
    expect(effect.perDayFromTomorrow, tomorrow.perDay);
  });

  test('the last day has no tomorrow to spread over', () {
    final effect = PurchaseEffect(allowance(daysLeft: 1), egp(1000));
    expect(effect.perDayFromTomorrow, isNull);
    expect(effect.monthRemaining, egp(-200));
  });

  test('a season always falls after today', () {
    final ramadan = nextHijri(DateTime(2026, 12, 23), 9, 1);
    expect(HijriDate.fromGregorian(ramadan).month, 9);
    expect(ramadan.isAfter(DateTime(2026, 12, 23)), isTrue);
    expect(nextHijri(ramadan, 9, 1).isAfter(ramadan), isTrue);
  });

  test('repeats are different entries of one kind, newest first', () {
    Entry entry(String note, {EntryKind kind = EntryKind.expense}) => newEntry(
      kind: kind,
      amount: egp(10),
      category: Category.food,
      date: DateTime(2026),
      note: note,
    );
    final repeats = recentRepeats([
      entry('a'),
      entry('a'),
      entry('pay', kind: EntryKind.income),
      entry('b'),
      entry('c'),
      entry('d'),
    ], EntryKind.expense);
    expect(repeats.map((e) => e.note), ['a', 'b', 'c']);
  });
}
