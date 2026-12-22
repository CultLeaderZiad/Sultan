import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/money.dart';
import 'store.dart';

part 'database.g.dart';

/// How an entry moves money.
///
/// Setting money aside is not spending: it lowers what is available today, but
/// it must not show up in spending reports.
enum EntryKind {
  income(1),
  expense(-1),

  /// Paid into a goal or a gam'iya.
  setAside(-1),

  /// Taken back out of a goal, or a gam'iya payout.
  release(1);

  const EntryKind(this.sign);
  final int sign;
}

enum Category {
  food,
  home,
  transport,
  bills,
  health,
  education,
  family,
  shopping,
  outings,
  charity,
  otherExpense,
  salary,
  freelance,
  business,
  gift,
  otherIncome,
  goal,
  gamiya;

  static const expenses = [
    food,
    home,
    transport,
    bills,
    health,
    education,
    family,
    shopping,
    outings,
    charity,
    otherExpense,
  ];
  static const incomes = [salary, freelance, business, gift, otherIncome];
}

/// Whether income came from a doubtful source and must be given away.
enum Purity { clean, toPurify, purified }

class MoneyConverter extends TypeConverter<Money, int> {
  const MoneyConverter();
  @override
  Money fromSql(int fromDb) => Money(fromDb);
  @override
  int toSql(Money value) => value.milli;
}

@DataClassName('Entry')
@TableIndex(name: 'entries_date', columns: {#date})
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amount => integer().map(const MoneyConverter())();
  TextColumn get category => textEnum<Category>()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  TextColumn get purity =>
      textEnum<Purity>().withDefault(Constant(Purity.clean.name))();
  TextColumn get goalId => text().nullable()();
  TextColumn get gamiyaId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Budgets extends Table {
  TextColumn get category => textEnum<Category>()();
  IntColumn get limit => integer().map(const MoneyConverter())();
  @override
  Set<Column> get primaryKey => {category};
}

class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get target => integer().map(const MoneyConverter())();
  DateTimeColumn get deadline => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A gam'iya (rotating savings circle): everyone pays a share each month and
/// one member takes the whole pot, in turn.
@DataClassName('Gamiya')
class Gamiyat extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get share => integer().map(const MoneyConverter())();
  IntColumn get members => integer()();
  IntColumn get myTurn => integer()();
  DateTimeColumn get startDate => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

enum HoldingKind { gold, silver, shares, sukuk, realEstate, other }

/// Something owned as an investment.
class Holdings extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<HoldingKind>()();
  TextColumn get name => text()();

  /// Gold and silver only; their value follows the metal price.
  RealColumn get grams => real().nullable()();
  IntColumn get karat => integer().nullable()();
  IntColumn get cost => integer().map(const MoneyConverter())();

  /// What it is worth now, as last entered. Ignored for metals.
  IntColumn get worth => integer().map(const MoneyConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// The on-device store, used until the user signs in.
@DriftDatabase(tables: [Entries, Budgets, Goals, Gamiyat, Holdings])
class AppDatabase extends _$AppDatabase implements Store {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'sultan',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  Stream<List<Entry>> watchEntries() =>
      (select(entries)..orderBy([
            (e) => OrderingTerm.desc(e.date),
            (e) => OrderingTerm.desc(e.id),
          ]))
          .watch();
  @override
  Stream<List<Budget>> watchBudgets() => select(budgets).watch();
  @override
  Stream<List<Goal>> watchGoals() =>
      (select(goals)..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();
  @override
  Stream<List<Gamiya>> watchGamiyat() =>
      (select(gamiyat)..orderBy([(g) => OrderingTerm.asc(g.id)])).watch();
  @override
  Stream<List<Holding>> watchHoldings() =>
      (select(holdings)..orderBy([(h) => OrderingTerm.asc(h.id)])).watch();

  @override
  Future<void> putEntry(Entry entry) =>
      into(entries).insertOnConflictUpdate(entry);
  @override
  Future<void> deleteEntry(String id) =>
      (delete(entries)..where((e) => e.id.equals(id))).go();

  @override
  Future<void> setBudget(Category category, Money limit) => limit.isZero
      ? (delete(budgets)..where((b) => b.category.equalsValue(category))).go()
      : into(budgets)
            .insertOnConflictUpdate(Budget(category: category, limit: limit));

  @override
  Future<void> putGoal(Goal goal) => into(goals).insertOnConflictUpdate(goal);
  @override
  Future<void> deleteGoal(String id) => transaction(() async {
    await (delete(entries)..where((e) => e.goalId.equals(id))).go();
    await (delete(goals)..where((g) => g.id.equals(id))).go();
  });

  @override
  Future<void> putGamiya(Gamiya gamiya) =>
      into(gamiyat).insertOnConflictUpdate(gamiya);
  @override
  Future<void> deleteGamiya(String id) => transaction(() async {
    await (delete(entries)..where((e) => e.gamiyaId.equals(id))).go();
    await (delete(gamiyat)..where((g) => g.id.equals(id))).go();
  });

  @override
  Future<void> putHolding(Holding holding) =>
      into(holdings).insertOnConflictUpdate(holding);
  @override
  Future<void> deleteHolding(String id) =>
      (delete(holdings)..where((h) => h.id.equals(id))).go();

  @override
  Future<void> purify(List<Entry> doubtful, Entry donation) => putAll(
    StoreData(
      entries: [
        for (final e in doubtful) e.copyWith(purity: Purity.purified),
        donation,
      ],
    ),
  );

  @override
  Future<void> putAll(StoreData data) => batch((b) {
    b
      ..insertAllOnConflictUpdate(entries, data.entries)
      ..insertAllOnConflictUpdate(budgets, data.budgets)
      ..insertAllOnConflictUpdate(goals, data.goals)
      ..insertAllOnConflictUpdate(gamiyat, data.gamiyat)
      ..insertAllOnConflictUpdate(holdings, data.holdings);
  });

  Future<StoreData> readAll() async => StoreData(
    entries: await select(entries).get(),
    budgets: await select(budgets).get(),
    goals: await select(goals).get(),
    gamiyat: await select(gamiyat).get(),
    holdings: await select(holdings).get(),
  );

  @override
  Future<void> wipe() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
