import '../core/dates.dart';
import '../core/money.dart';
import '../features/zakat/zakat.dart';
import 'database.dart';
import 'store.dart';

/// Fills an empty database with six months of plausible sample data.
Future<void> seedDemo(Store store, DateTime now, {required bool arabic}) async {
  String t(String ar, String en) => arabic ? ar : en;
  Money m(int units) => Money(units * 1000);
  final today = dateOnly(now);

  final umrah = newId();
  final laptop = newId();
  final gamiya = newId();
  final rows = <Entry>[];
  void add(
    DateTime date,
    EntryKind kind,
    Category category,
    int units, {
    String note = '',
    String? goal,
    String? circle,
    Purity purity = Purity.clean,
  }) {
    if (date.isAfter(now)) return;
    rows.add(
      newEntry(
        kind: kind,
        amount: m(units),
        category: category,
        date: date,
        note: note,
        goalId: goal,
        gamiyaId: circle,
        purity: purity,
      ),
    );
  }

  const spend = EntryKind.expense;
  for (var back = 5; back >= 0; back--) {
    DateTime day(int d) => DateTime(today.year, today.month - back, d, 12);
    final drift = (5 - back) * 60;
    add(
      day(1),
      EntryKind.income,
      Category.salary,
      18000,
      note: t('مرتب الشهر', 'Monthly salary'),
    );
    if (back.isEven) {
      add(
        day(1),
        EntryKind.income,
        Category.freelance,
        4500 + drift * 4,
        note: t('تصميم موقع', 'Website design'),
      );
    }
    add(day(2), spend, Category.home, 4200, note: t('إيجار', 'Rent'));
    add(
      day(2),
      EntryKind.setAside,
      Category.goal,
      2500,
      goal: umrah,
      note: t('عمرة رمضان', 'Umrah in Ramadan'),
    );
    if (back.isOdd) {
      add(
        day(3),
        EntryKind.setAside,
        Category.goal,
        3000,
        goal: laptop,
        note: t('لابتوب للشغل', 'Work laptop'),
      );
    }
    add(
      day(3),
      spend,
      Category.bills,
      640 + drift,
      note: t('كهرباء ونت', 'Power and internet'),
    );
    add(
      day(4),
      spend,
      Category.family,
      1000,
      note: t('مصروف البيت لأمي', 'For my mother'),
    );
    add(
      day(5),
      spend,
      Category.charity,
      300,
      note: t('كفالة يتيم', 'Orphan sponsorship'),
    );
    for (var d = 1; d <= daysInMonth(day(1)); d++) {
      if (d % 7 == 6) {
        add(
          day(d),
          spend,
          Category.outings,
          260 + drift + d,
          note: t('قهوة مع الشباب', 'Coffee with friends'),
        );
      }
      if (d % 3 != 0) {
        add(
          day(d),
          spend,
          Category.food,
          95 + (d * 37) % 90,
          note: d.isEven ? t('غدا', 'Lunch') : t('سوبر ماركت', 'Groceries'),
        );
      }
      if (d % 2 == 0) add(day(d), spend, Category.transport, 45 + d % 4 * 10);
    }
    add(
      day(18),
      spend,
      Category.shopping,
      780 + drift,
      note: t('هدوم', 'Clothes'),
    );
  }
  for (var back = 3; back >= 1; back--) {
    add(
      DateTime(today.year, today.month - back, 25, 12),
      EntryKind.setAside,
      Category.gamiya,
      1500,
      circle: gamiya,
      note: t('جمعية الشغل', 'Office gam\'iya'),
    );
  }
  add(
    DateTime(today.year, today.month, 1, 13),
    EntryKind.income,
    Category.otherIncome,
    215,
    purity: Purity.toPurify,
    note: t('فوايد حساب التوفير', 'Savings account interest'),
  );
  await store.putAll(
    StoreData(
      entries: rows,
      budgets: [
        for (final (category, limit) in [
          (Category.food, 3000),
          (Category.transport, 900),
          (Category.outings, 1000),
          (Category.bills, 1000),
          (Category.shopping, 1200),
        ])
          Budget(category: category, limit: m(limit)),
      ],
      goals: [
        Goal(
          id: umrah,
          name: t('عمرة رمضان', 'Umrah in Ramadan'),
          target: m(60000),
          deadline: addMonths(today, 9),
        ),
        Goal(
          id: laptop,
          name: t('لابتوب للشغل', 'Work laptop'),
          target: m(32000),
        ),
      ],
      gamiyat: [
        Gamiya(
          id: gamiya,
          name: t('جمعية الشغل', 'Office gam\'iya'),
          share: m(1500),
          members: 10,
          myTurn: 6,
          startDate: DateTime(today.year, today.month - 3, 25),
        ),
      ],
      holdings: [
        Holding(
          id: newId(),
          kind: HoldingKind.gold,
          name: t('سبيكة', 'Gold bar'),
          grams: 60,
          karat: 24,
          cost: m(310000),
          worth: Money.zero,
        ),
        Holding(
          id: newId(),
          kind: HoldingKind.gold,
          name: t('جنيهات دهب', 'Gold coins'),
          grams: 40,
          karat: 21,
          cost: m(204000),
          worth: Money.zero,
        ),
        Holding(
          id: newId(),
          kind: HoldingKind.shares,
          name: t('صندوق أسهم متوافق', 'Halal equity fund'),
          cost: m(25000),
          worth: m(29400),
        ),
      ],
    ),
  );
}

ZakatAssets demoZakat(DateTime now) => ZakatAssets(
  cash: const Money(85000000),
  goldGrams: const {21: 40, 24: 60},
  hawlStart: dateOnly(now).subtract(const Duration(days: 230)),
);
