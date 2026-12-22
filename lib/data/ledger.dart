import '../core/dates.dart';
import '../core/money.dart';
import 'database.dart';

/// Everything the app derives from the raw entries. Pure functions only: no
/// Flutter, no database, no clock. "Today" is always passed in.
class Ledger {
  const Ledger(this.entries);

  final List<Entry> entries;

  Iterable<Entry> inMonth(DateTime month) =>
      entries.where((e) => sameMonth(e.date, month));

  Money totalFor(EntryKind kind, DateTime month) =>
      inMonth(month).where((e) => e.kind == kind).map((e) => e.amount).sum;

  /// Every movement up to now: the cash you should have on hand.
  Money get balance =>
      entries.map((e) => Money(e.amount.milli * e.kind.sign)).sum;

  Money spentOn(Category category, DateTime month) =>
      inMonth(month)
          .where((e) => e.kind == EntryKind.expense && e.category == category)
          .map((e) => e.amount)
          .sum;

  Map<Category, Money> spendingByCategory(DateTime month) {
    final totals = <Category, Money>{};
    for (final e in inMonth(month).where((e) => e.kind == EntryKind.expense)) {
      totals[e.category] = (totals[e.category] ?? Money.zero) + e.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.milli.compareTo(a.value.milli));
    return Map.fromEntries(sorted);
  }

  Money spentOnDay(DateTime day) => entries
      .where(
        (e) => e.kind == EntryKind.expense && daysBetween(e.date, day) == 0,
      )
      .map((e) => e.amount)
      .sum;

  /// Spending for each day of [month], starting from the 1st.
  List<Money> dailySpending(DateTime month) {
    final days = List.filled(daysInMonth(month), Money.zero);
    for (final e in inMonth(month).where((e) => e.kind == EntryKind.expense)) {
      days[e.date.day - 1] += e.amount;
    }
    return days;
  }

  /// This month's income, less what was set aside, split evenly by day.
  Money evenDailyShare(DateTime month) =>
      (totalFor(EntryKind.income, month) - totalFor(EntryKind.setAside, month))
          .dividedBy(daysInMonth(month));

  List<Entry> get doubtful =>
      entries.where((e) => e.purity == Purity.toPurify).toList();

  Money get toPurify => doubtful.map((e) => e.amount).sum;

  Money savedInGoal(String goalId) => entries
      .where((e) => e.goalId == goalId)
      .map((e) => Money(-e.amount.milli * e.kind.sign))
      .sum;

  GamiyaStatus gamiyaStatus(Gamiya gamiya, DateTime today) {
    final own = entries.where((e) => e.gamiyaId == gamiya.id);
    return GamiyaStatus(
      gamiya: gamiya,
      paidRounds: own.where((e) => e.kind == EntryKind.setAside).length,
      received: own.any((e) => e.kind == EntryKind.release),
      today: today,
    );
  }

  /// The daily allowance for the rest of the month.
  ///
  /// [reserved] is money already promised this month, such as unpaid gam'iya
  /// shares. Today's own spending is added back before dividing, so buying
  /// lunch lowers today's figure and not tomorrow's plan.
  DailyAllowance allowance(DateTime today, {Money reserved = Money.zero}) {
    final month = inMonth(today);
    final net = month.map((e) => Money(e.amount.milli * e.kind.sign)).sum;
    final spentToday = spentOnDay(today);
    final daysLeft = daysInMonth(today) - today.day + 1;
    final perDay = (net - reserved + spentToday).dividedBy(daysLeft);
    return DailyAllowance(
      perDay: perDay,
      spentToday: spentToday,
      monthRemaining: net - reserved,
      daysLeft: daysLeft,
      hasIncome: month.any((e) => e.kind == EntryKind.income),
    );
  }
}

class DailyAllowance {
  const DailyAllowance({
    required this.perDay,
    required this.spentToday,
    required this.monthRemaining,
    required this.daysLeft,
    required this.hasIncome,
  });

  final Money perDay;
  final Money spentToday;
  final Money monthRemaining;
  final int daysLeft;
  final bool hasIncome;

  Money get leftToday => perDay - spentToday;
}

class GamiyaStatus {
  const GamiyaStatus({
    required this.gamiya,
    required this.paidRounds,
    required this.received,
    required this.today,
  });

  final Gamiya gamiya;
  final int paidRounds;
  final bool received;
  final DateTime today;

  Money get pot => gamiya.share.times(gamiya.members);
  Money get paid => gamiya.share.times(paidRounds);
  bool get finished => paidRounds >= gamiya.members && received;
  DateTime dateOfRound(int round) => addMonths(gamiya.startDate, round - 1);
  DateTime get payoutDate => dateOfRound(gamiya.myTurn);

  /// Null once every round is paid.
  DateTime? get nextPayment =>
      paidRounds >= gamiya.members ? null : dateOfRound(paidRounds + 1);

  bool get isOverdue =>
      nextPayment != null && daysBetween(nextPayment!, today) > 0;
  bool get canCollect => !received && daysBetween(payoutDate, today) >= 0;

  /// Rounds that fall due by the end of this month and are not paid yet.
  Money get dueThisMonth {
    var rounds = 0;
    final monthEnd = DateTime(today.year, today.month + 1, 0);
    for (var r = paidRounds + 1; r <= gamiya.members; r++) {
      if (dateOfRound(r).isAfter(monthEnd)) break;
      rounds++;
    }
    return gamiya.share.times(rounds);
  }

  /// Positive: the circle owes you. Negative: you owe the circle.
  Money get position => received ? paid - pot : paid;
}
