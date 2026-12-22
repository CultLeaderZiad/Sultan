import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sultan/cloud/cloud_store.dart';
import 'package:sultan/core/money.dart';
import 'package:sultan/data/database.dart';
import 'package:sultan/data/demo.dart';
import 'package:sultan/data/ledger.dart';
import 'package:sultan/data/store.dart';
import 'package:sultan/features/advisor/advisor.dart';
import 'package:sultan/features/invest/portfolio.dart';
import 'package:sultan/features/prayer/prayer.dart';
import 'package:sultan/features/zakat/zakat.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late CloudStore store;
  setUp(() {
    firestore = FakeFirebaseFirestore();
    store = CloudStore(firestore, 'me');
  });

  test('every kind of record survives the trip to Firestore', () async {
    await seedDemo(store, DateTime(2026, 6, 21), arabic: true);
    final entries = await store.watchEntries().first;
    expect(entries.length, greaterThan(200));
    expect(await store.watchBudgets().first, hasLength(5));
    expect(await store.watchGoals().first, hasLength(2));
    expect((await store.watchGamiyat().first).single.members, 10);
    expect(await store.watchHoldings().first, hasLength(3));

    final entry = entries.first.copyWith(note: 'changed');
    await store.putEntry(entry);
    expect(await store.watchEntries().first, contains(entry));
  });

  test('entries come newest first', () async {
    for (final day in [2, 9, 5]) {
      await store.putEntry(
        newEntry(
          kind: EntryKind.expense,
          amount: const Money(1),
          category: Category.food,
          date: DateTime(2026, 6, day),
        ),
      );
    }
    final days = (await store.watchEntries().first).map((e) => e.date.day);
    expect(days, [9, 5, 2]);
  });

  test('a record from a newer version is skipped, not fatal', () async {
    await store.putGoal(const Goal(id: 'a', name: 'a', target: Money(1)));
    await firestore.doc('users/me/entries/x').set({
      'kind': 'teleport',
      'amount': 5,
      'date': Timestamp.now(),
    });
    expect(await store.watchEntries().first, isEmpty);
    expect(await store.watchGoals().first, hasLength(1));
  });

  test('deleting a goal takes its deposits and nothing else', () async {
    Entry deposit(String goal) => newEntry(
      kind: EntryKind.setAside,
      amount: const Money(1),
      category: Category.goal,
      date: DateTime(2026),
      goalId: goal,
    );
    await store.putGoal(const Goal(id: 'a', name: 'a', target: Money(1)));
    await store.putEntry(deposit('a'));
    await store.putEntry(deposit('b'));
    await store.deleteGoal('a');
    await pumpEventQueue();
    expect(await store.watchGoals().first, isEmpty);
    expect((await store.watchEntries().first).single.goalId, 'b');
  });

  test('what the advisor receives has totals but no notes', () {
    final summary = monthSummary(
      Ledger([
        newEntry(
          kind: EntryKind.expense,
          amount: const Money(250000),
          category: Category.health,
          date: DateTime(2026, 6, 2),
          note: 'private',
        ),
      ]),
      DateTime(2026, 6),
      Currency.egp,
    );
    expect(summary, contains('health 250'));
    expect(summary, isNot(contains('private')));
  });

  test('a missing gold price does not look like a loss', () {
    const gold = Holding(
      id: 'g',
      kind: HoldingKind.gold,
      name: 'g',
      grams: 10,
      karat: 21,
      cost: Money(40000000),
      worth: Money.zero,
    );
    const shares = Holding(
      id: 's',
      kind: HoldingKind.shares,
      name: 's',
      cost: Money(1000000),
      worth: Money(1200000),
    );
    expect(Portfolio([gold, shares], null).gain, const Money(200000));
    const prices = MetalPrices(gold: 4800, silver: 50);
    expect(
      Portfolio([gold, shares], prices).worth,
      const Money(42000000 + 1200000),
    );
  });

  group('prayer times', () {
    test('match Cairo within two minutes', () {
      // 21 June 2026, UTC+3. Solar noon is 12:57, sunset 19:59.
      final t = prayerTimes(City.cairo, DateTime(2026, 6, 21));
      final noon = DateTime.utc(2026, 6, 21, 9, 57);
      final sunset = DateTime.utc(2026, 6, 21, 16, 59);
      expect(t[Prayer.dhuhr]!.difference(noon).inMinutes.abs(), lessThan(3));
      expect(
        t[Prayer.maghrib]!.difference(sunset).inMinutes.abs(),
        lessThan(3),
      );
    });

    test('are in order in every city, and Fajr follows Isha', () {
      for (final city in City.values) {
        final times = prayerTimes(city, DateTime(2026, 12, 22)).values.toList();
        for (var i = 1; i < times.length; i++) {
          expect(times[i].isAfter(times[i - 1]), isTrue, reason: city.en);
        }
        final late = times.last.add(const Duration(minutes: 1));
        final (prayer, at) = nextPrayer(city, late);
        expect(prayer, Prayer.fajr);
        expect(at.isAfter(late), isTrue);
      }
    });
  });
}
