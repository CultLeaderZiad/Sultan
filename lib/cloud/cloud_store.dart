import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/money.dart';
import '../data/database.dart';
import '../data/store.dart';
import 'codec.dart';

/// The signed-in user's records, under `users/{uid}`.
///
/// Firestore applies writes to its local cache at once and sends them when
/// there is a connection, but the returned future only completes when the
/// server answers. Offline that is never, so writes here are not awaited:
/// failures arrive on [errors] instead.
class CloudStore implements Store {
  CloudStore(this._db, this.uid);

  final FirebaseFirestore _db;
  final String uid;
  final _errors = StreamController<Object>.broadcast();

  /// Writes the server refused. Firestore has already rolled them back.
  Stream<Object> get errors => _errors.stream;

  Future<void> dispose() => _errors.close();

  DocumentReference<Json> get profile => _db.collection('users').doc(uid);
  CollectionReference<Json> get _entries => profile.collection('entries');
  CollectionReference<Json> get _budgets => profile.collection('budgets');
  CollectionReference<Json> get _goals => profile.collection('goals');
  CollectionReference<Json> get _gamiyat => profile.collection('gamiyat');
  CollectionReference<Json> get _holdings => profile.collection('holdings');

  Future<void> _send(Future<void> write) async {
    unawaited(
      write.catchError((Object e) {
        if (!_errors.isClosed) _errors.add(e);
      }),
    );
  }

  Stream<List<T>> _watch<T>(
    CollectionReference<Json> collection,
    T? Function(String id, Json data) decode,
  ) => collection.snapshots().map(
    // Skips records written by a newer version of the app.
    (s) => [for (final d in s.docs) ?decode(d.id, d.data())],
  );

  @override
  Stream<List<Entry>> watchEntries() => _watch(_entries, decodeEntry).map(
    (list) => list
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      }),
  );
  @override
  Stream<List<Budget>> watchBudgets() => _watch(_budgets, decodeBudget);
  @override
  Stream<List<Goal>> watchGoals() => _watch(_goals, decodeGoal);
  @override
  Stream<List<Gamiya>> watchGamiyat() => _watch(_gamiyat, decodeGamiya);
  @override
  Stream<List<Holding>> watchHoldings() => _watch(_holdings, decodeHolding);

  @override
  Future<void> putEntry(Entry e) =>
      _send(_entries.doc(e.id).set(encodeEntry(e)));
  @override
  Future<void> deleteEntry(String id) => _send(_entries.doc(id).delete());

  @override
  Future<void> setBudget(Category category, Money limit) {
    final doc = _budgets.doc(category.name);
    return _send(limit.isZero ? doc.delete() : doc.set({'limit': limit.milli}));
  }

  @override
  Future<void> putGoal(Goal g) => _send(_goals.doc(g.id).set(encodeGoal(g)));
  @override
  Future<void> putGamiya(Gamiya g) =>
      _send(_gamiyat.doc(g.id).set(encodeGamiya(g)));
  @override
  Future<void> putHolding(Holding h) =>
      _send(_holdings.doc(h.id).set(encodeHolding(h)));
  @override
  Future<void> deleteHolding(String id) => _send(_holdings.doc(id).delete());

  @override
  Future<void> deleteGoal(String id) =>
      _deleteWithEntries(_goals.doc(id), 'goalId');
  @override
  Future<void> deleteGamiya(String id) =>
      _deleteWithEntries(_gamiyat.doc(id), 'gamiyaId');

  Future<void> _deleteWithEntries(
    DocumentReference<Json> parent,
    String field,
  ) async {
    final linked = await _entries.where(field, isEqualTo: parent.id).get();
    await _send(
      commitInChunks(_db, [
        for (final d in linked.docs) (b) => b.delete(d.reference),
        (b) => b.delete(parent),
      ]),
    );
  }

  @override
  Future<void> purify(List<Entry> doubtful, Entry donation) {
    final batch = _db.batch();
    for (final e in doubtful) {
      batch.update(_entries.doc(e.id), {'purity': Purity.purified.name});
    }
    batch.set(_entries.doc(donation.id), encodeEntry(donation));
    return _send(batch.commit());
  }

  /// Unlike the other writes, waits for the server: callers delete their own
  /// copy afterwards.
  @override
  Future<void> putAll(StoreData data) => commitInChunks(_db, [
    for (final e in data.entries)
      (b) => b.set(_entries.doc(e.id), encodeEntry(e)),
    for (final x in data.budgets)
      (b) => b.set(_budgets.doc(x.category.name), {'limit': x.limit.milli}),
    for (final g in data.goals) (b) => b.set(_goals.doc(g.id), encodeGoal(g)),
    for (final g in data.gamiyat)
      (b) => b.set(_gamiyat.doc(g.id), encodeGamiya(g)),
    for (final h in data.holdings)
      (b) => b.set(_holdings.doc(h.id), encodeHolding(h)),
  ]);

  /// Deletes every record and the profile, waiting for the server.
  @override
  Future<void> wipe() async {
    for (final c in [_entries, _budgets, _goals, _gamiyat, _holdings]) {
      final docs = (await c.get()).docs;
      await commitInChunks(_db, [
        for (final d in docs) (b) => b.delete(d.reference),
      ]);
    }
    await profile.delete();
  }
}

/// Firestore accepts at most 500 writes in a batch.
Future<void> commitInChunks(
  FirebaseFirestore db,
  List<void Function(WriteBatch)> writes, {
  int size = 400,
}) async {
  for (var i = 0; i < writes.length; i += size) {
    final batch = db.batch();
    for (final write in writes.skip(i).take(size)) {
      write(batch);
    }
    await batch.commit();
  }
}
