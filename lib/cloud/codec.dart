import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/money.dart';
import '../data/database.dart';

/// Conversions between records and Firestore documents. The field names and
/// types here are the ones `firestore.rules` checks.
///
/// Decoders return null for documents they cannot read, rather than failing the
/// whole list.

typedef Json = Map<String, dynamic>;

T? _guard<T>(T Function() decode) {
  try {
    return decode();
  } on Object {
    return null;
  }
}

DateTime _date(Object? value) => (value! as Timestamp).toDate();

Json encodeEntry(Entry e) => {
  'kind': e.kind.name,
  'amount': e.amount.milli,
  'category': e.category.name,
  'note': e.note,
  'date': Timestamp.fromDate(e.date),
  'purity': e.purity.name,
  'goalId': e.goalId,
  'gamiyaId': e.gamiyaId,
};

Entry? decodeEntry(String id, Json d) => _guard(
  () => Entry(
    id: id,
    kind: EntryKind.values.byName(d['kind'] as String),
    amount: Money(d['amount'] as int),
    category: Category.values.byName(d['category'] as String),
    note: d['note'] as String,
    date: _date(d['date']),
    purity: Purity.values.byName(d['purity'] as String),
    goalId: d['goalId'] as String?,
    gamiyaId: d['gamiyaId'] as String?,
  ),
);

Budget? decodeBudget(String id, Json d) => _guard(
  () => Budget(
    category: Category.values.byName(id),
    limit: Money(d['limit'] as int),
  ),
);

Json encodeGoal(Goal g) => {
  'name': g.name,
  'target': g.target.milli,
  'deadline': g.deadline == null ? null : Timestamp.fromDate(g.deadline!),
};

Goal? decodeGoal(String id, Json d) => _guard(
  () => Goal(
    id: id,
    name: d['name'] as String,
    target: Money(d['target'] as int),
    deadline: d['deadline'] == null ? null : _date(d['deadline']),
  ),
);

Json encodeGamiya(Gamiya g) => {
  'name': g.name,
  'share': g.share.milli,
  'members': g.members,
  'myTurn': g.myTurn,
  'startDate': Timestamp.fromDate(g.startDate),
};

Gamiya? decodeGamiya(String id, Json d) => _guard(
  () => Gamiya(
    id: id,
    name: d['name'] as String,
    share: Money(d['share'] as int),
    members: d['members'] as int,
    myTurn: d['myTurn'] as int,
    startDate: _date(d['startDate']),
  ),
);

Json encodeHolding(Holding h) => {
  'kind': h.kind.name,
  'name': h.name,
  'grams': h.grams,
  'karat': h.karat,
  'cost': h.cost.milli,
  'worth': h.worth.milli,
};

Holding? decodeHolding(String id, Json d) => _guard(
  () => Holding(
    id: id,
    kind: HoldingKind.values.byName(d['kind'] as String),
    name: d['name'] as String,
    grams: (d['grams'] as num?)?.toDouble(),
    karat: d['karat'] as int?,
    cost: Money(d['cost'] as int),
    worth: Money(d['worth'] as int),
  ),
);
