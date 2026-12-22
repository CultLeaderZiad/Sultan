import 'package:uuid/uuid.dart';

import '../core/money.dart';
import 'database.dart';

/// Where the user's records live.
///
/// Two implementations: [AppDatabase] keeps them on the device, and
/// `CloudStore` keeps them in the user's Firestore. Screens only see this
/// interface, so signing in swaps the store without them noticing.
abstract interface class Store {
  Stream<List<Entry>> watchEntries();
  Stream<List<Budget>> watchBudgets();
  Stream<List<Goal>> watchGoals();
  Stream<List<Gamiya>> watchGamiyat();
  Stream<List<Holding>> watchHoldings();

  Future<void> putEntry(Entry entry);
  Future<void> deleteEntry(String id);

  /// A limit of zero removes the budget.
  Future<void> setBudget(Category category, Money limit);

  Future<void> putGoal(Goal goal);

  /// Deletes the goal with its deposits, so the money is available again.
  Future<void> deleteGoal(String id);

  Future<void> putGamiya(Gamiya gamiya);
  Future<void> deleteGamiya(String id);

  Future<void> putHolding(Holding holding);
  Future<void> deleteHolding(String id);

  /// Marks [doubtful] as given away and records the [donation], atomically.
  Future<void> purify(List<Entry> doubtful, Entry donation);

  Future<void> putAll(StoreData data);
  Future<void> wipe();
}

class StoreData {
  const StoreData({
    this.entries = const [],
    this.budgets = const [],
    this.goals = const [],
    this.gamiyat = const [],
    this.holdings = const [],
  });

  final List<Entry> entries;
  final List<Budget> budgets;
  final List<Goal> goals;
  final List<Gamiya> gamiyat;
  final List<Holding> holdings;

  bool get isEmpty =>
      entries.isEmpty &&
      budgets.isEmpty &&
      goals.isEmpty &&
      gamiyat.isEmpty &&
      holdings.isEmpty;
}

/// Ids are made on the device so that records can be created offline. Version 7
/// UUIDs sort by creation time.
String newId() => const Uuid().v7();

Entry newEntry({
  required EntryKind kind,
  required Money amount,
  required Category category,
  required DateTime date,
  String note = '',
  Purity purity = Purity.clean,
  String? goalId,
  String? gamiyaId,
}) => Entry(
  id: newId(),
  kind: kind,
  amount: amount,
  category: category,
  note: note,
  date: date,
  purity: purity,
  goalId: goalId,
  gamiyaId: gamiyaId,
);
