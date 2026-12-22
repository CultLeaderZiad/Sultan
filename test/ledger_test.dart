import 'package:flutter_test/flutter_test.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/ledger.dart';
import 'package:sultan/features/plan/goals_tab.dart';

var _id = 0;
Entry entry(
  EntryKind kind,
  int units,
  DateTime date, {
  Category category = Category.food,
  String? goal,
  String? gamiya,
}) => Entry(
  id: '${++_id}',
  kind: kind,
  amount: Money(units * 1000),
  category: category,
  note: '',
  date: date,
  purity: Purity.clean,
  goalId: goal,
  gamiyaId: gamiya,
);

void main() {
  // 30 days in the month, 10 left counting today.
  final today = DateTime(2026, 6, 21, 15);

  group('daily allowance', () {
    test('splits what is left over the remaining days', () {
      final a = Ledger([
        entry(EntryKind.income, 3000, DateTime(2026, 6, 1)),
        entry(EntryKind.expense, 1000, DateTime(2026, 6, 5)),
      ]).allowance(today);
      expect(a.daysLeft, 10);
      expect(a.leftToday, const Money(200000));
    });

    test('spending today lowers today, not the daily rate', () {
      final a = Ledger([
        entry(EntryKind.income, 2000, DateTime(2026, 6, 1)),
        entry(EntryKind.expense, 50, today),
      ]).allowance(today);
      expect(a.perDay, const Money(200000));
      expect(a.leftToday, const Money(150000));
    });

    test('holds back savings and promised money', () {
      final a = Ledger([
        entry(EntryKind.income, 3000, DateTime(2026, 6, 1)),
        entry(EntryKind.setAside, 500, DateTime(2026, 6, 2)),
      ]).allowance(today, reserved: const Money(500000));
      expect(a.leftToday, const Money(200000));
    });

    test('ignores other months', () {
      final a = Ledger([
        entry(EntryKind.income, 9000, DateTime(2026, 5, 31, 23, 59)),
      ]).allowance(today);
      expect(a.hasIncome, isFalse);
      expect(a.leftToday, Money.zero);
    });

    test('works on the last day of the month', () {
      final last = DateTime(2026, 6, 30);
      final a = Ledger([entry(EntryKind.income, 70, last)]).allowance(last);
      expect(a.daysLeft, 1);
      expect(a.leftToday, const Money(70000));
    });
  });

  test('savings never appear in spending reports', () {
    final ledger = Ledger([
      entry(EntryKind.expense, 100, today),
      entry(EntryKind.expense, 300, today, category: Category.home),
      entry(EntryKind.setAside, 900, today, category: Category.goal, goal: '1'),
    ]);
    expect(ledger.spendingByCategory(today), {
      Category.home: const Money(300000),
      Category.food: const Money(100000),
    });
    expect(ledger.savedInGoal('1'), const Money(900000));
  });

  group("gam'iya", () {
    final gamiya = Gamiya(
      id: '1',
      name: 'g',
      share: const Money(1000000),
      members: 10,
      myTurn: 6,
      startDate: DateTime(2026, 1, 31),
    );
    Ledger paid(int rounds, {bool received = false}) => Ledger([
      for (var i = 0; i < rounds; i++)
        entry(EntryKind.setAside, 1000, DateTime(2026, 1 + i), gamiya: '1'),
      if (received) entry(EntryKind.release, 10000, today, gamiya: '1'),
    ]);

    test('clamps the due day in short months', () {
      final s = paid(0).gamiyaStatus(gamiya, today);
      expect(s.dateOfRound(2), DateTime(2026, 2, 28));
      expect(s.payoutDate, DateTime(2026, 6, 30));
    });

    test('counts missed rounds as due', () {
      final s = paid(3).gamiyaStatus(gamiya, today);
      expect(s.nextPayment, DateTime(2026, 4, 30));
      expect(s.isOverdue, isTrue);
      expect(s.dueThisMonth, const Money(3000000));
    });

    test('is owed to you before the payout, and by you after it', () {
      expect(paid(5).gamiyaStatus(gamiya, today).position.milli, 5000000);
      expect(
        paid(6, received: true).gamiyaStatus(gamiya, today).position.milli,
        -4000000,
      );
    });

    test('can be collected from the payout date, once', () {
      expect(paid(5).gamiyaStatus(gamiya, today).canCollect, isFalse);
      final due = DateTime(2026, 6, 30, 9);
      expect(paid(6).gamiyaStatus(gamiya, due).canCollect, isTrue);
      expect(
        paid(6, received: true).gamiyaStatus(gamiya, due).canCollect,
        isFalse,
      );
    });
  });

  test('goal share is spread over the months left, at least one', () {
    const left = Money(6000000);
    expect(
      monthlyShare(left, today, DateTime(2026, 12, 1)),
      const Money(1000000),
    );
    expect(monthlyShare(left, today, DateTime(2026, 6, 25)), left);
  });
}
