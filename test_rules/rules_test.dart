/// Checks `firestore.rules` against the Firestore emulator:
///
///     firebase emulators:exec --only firestore --project demo-sultan \
///       "flutter test test_rules"
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

const _project = 'demo-sultan';
final _host =
    Platform.environment['FIRESTORE_EMULATOR_HOST'] ?? '127.0.0.1:8080';
final _root = 'projects/$_project/databases/(default)/documents';

/// The emulator accepts unsigned tokens, so tests can be anyone.
String _token(String uid, {bool verified = true, bool moderator = false}) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'none', 'typ': 'JWT'})}.${part({'iss': 'https://securetoken.google.com/$_project', 'aud': _project, 'sub': uid, 'user_id': uid, 'iat': now, 'exp': now + 3600, 'auth_time': now, 'email_verified': verified, if (moderator) 'moderator': true})}.';
}

Map<String, Object?> _value(Object? v) => switch (v) {
  null => {'nullValue': null},
  final bool b => {'booleanValue': b},
  final int i => {'integerValue': '$i'},
  final double d => {'doubleValue': d},
  final String s => {'stringValue': s},
  final DateTime d => {'timestampValue': d.toUtc().toIso8601String()},
  _ => throw ArgumentError(v),
};

Map<String, Object?> set(
  String path,
  Map<String, Object?> data, {
  bool stamped = false,
}) => {
  'update': {
    'name': '$_root/$path',
    'fields': {for (final e in data.entries) e.key: _value(e.value)},
  },
  if (stamped)
    'updateTransforms': [
      {'fieldPath': 'createdAt', 'setToServerValue': 'REQUEST_TIME'},
    ],
};

Map<String, Object?> remove(String path) => {'delete': '$_root/$path'};

Map<String, Object?> bump(String path, int by) => {
  'transform': {
    'document': '$_root/$path',
    'fieldTransforms': [
      {
        'fieldPath': 'likes',
        'increment': {'integerValue': '$by'},
      },
    ],
  },
};

/// Sends [writes] as one atomic commit. 'owner' bypasses the rules.
Future<bool> commit(String? token, List<Map<String, Object?>> writes) async {
  final r = await http.post(
    Uri.parse('http://$_host/v1/$_root:commit'),
    headers: {if (token != null) 'Authorization': 'Bearer $token'},
    body: jsonEncode({'writes': writes}),
  );
  if (r.statusCode == 200) return true;
  expect(r.statusCode, 403, reason: r.body);
  return false;
}

Future<bool> read(String? token, String path) async {
  final r = await http.get(
    Uri.parse('http://$_host/v1/$_root/$path'),
    headers: {if (token != null) 'Authorization': 'Bearer $token'},
  );
  return r.statusCode == 200;
}

final allowed = completion(isTrue);
final denied = completion(isFalse);

void main() {
  final me = _token('me');
  final other = _token('other');

  setUp(() => http.delete(Uri.parse('http://$_host/emulator/v1/$_root')));

  Map<String, Object?> entry([Map<String, Object?> changes = const {}]) => {
    'kind': 'expense',
    'amount': 5000,
    'category': 'food',
    'note': '',
    'date': DateTime(2026),
    'purity': 'clean',
    'goalId': null,
    'gamiyaId': null,
    ...changes,
  };
  Map<String, Object?> post([Map<String, Object?> changes = const {}]) => {
    'uid': 'me',
    'author': 'Me',
    'body': 'Hello',
    'topic': 'tip',
    'likes': 0,
    ...changes,
  };
  Future<void> publish() async => expect(
    await commit('owner', [set('posts/p', post(), stamped: true)]),
    isTrue,
  );

  group('private records', () {
    const path = 'users/me/entries/e';

    test('belong to their owner alone', () async {
      await expectLater(commit(me, [set(path, entry())]), allowed);
      await expectLater(read(me, path), allowed);
      for (final token in [null, other, _token('mod', moderator: true)]) {
        await expectLater(read(token, path), denied);
        await expectLater(commit(token, [set(path, entry())]), denied);
        await expectLater(commit(token, [remove(path)]), denied);
      }
    });

    test('must be well formed', () async {
      for (final bad in <Map<String, Object?>>[
        {'amount': 0},
        {'amount': -5},
        {'amount': 1.5},
        {'kind': 'gift'},
        {'note': 'x' * 81},
        {'date': 'today'},
        {'extra': true},
      ]) {
        await expectLater(
          commit(me, [set(path, entry(bad))]),
          denied,
          reason: '$bad',
        );
      }
    });

    test("a gam'iya turn stays within its members", () async {
      Map<String, Object?> gamiya(int turn) => {
        'name': 'g',
        'share': 1000,
        'members': 10,
        'myTurn': turn,
        'startDate': DateTime(2026),
      };
      await expectLater(
        commit(me, [set('users/me/gamiyat/g', gamiya(10))]),
        allowed,
      );
      await expectLater(
        commit(me, [set('users/me/gamiyat/g', gamiya(11))]),
        denied,
      );
    });

    test('goals, budgets, holdings and the profile save', () async {
      await expectLater(
        commit(me, [
          set('users/me', {'name': 'Z', 'currency': 'egp'}),
          set('users/me/goals/g', {'name': 'g', 'target': 1, 'deadline': null}),
          set('users/me/budgets/food', {'limit': 1000}),
          set('users/me/holdings/h', {
            'kind': 'gold',
            'name': 'bar',
            'grams': 2.5,
            'karat': 24,
            'cost': 0,
            'worth': 0,
          }),
        ]),
        allowed,
      );
    });
  });

  group('posts', () {
    test('need a confirmed email and an honest author', () async {
      Future<bool> publishAs(
        String token, [
        Map<String, Object?> changes = const {},
      ]) => commit(token, [set('posts/n', post(changes), stamped: true)]);

      await expectLater(publishAs(_token('me', verified: false)), denied);
      await expectLater(publishAs(other), denied);
      await expectLater(publishAs(me, {'likes': 99}), denied);
      await expectLater(publishAs(me, {'body': ''}), denied);
      await expectLater(publishAs(me, {'body': 'x' * 501}), denied);
      await expectLater(publishAs(me), allowed);
    });

    test(
      'cannot be backdated',
      () => expectLater(
        commit(me, [
          set('posts/n', post({'createdAt': DateTime(2020)})),
        ]),
        denied,
      ),
    );

    test('are deleted by the author or a moderator', () async {
      await publish();
      await expectLater(commit(other, [remove('posts/p')]), denied);
      await expectLater(
        commit(_token('mod', moderator: true), [remove('posts/p')]),
        allowed,
      );
    });

    test('cannot be edited', () async {
      await publish();
      await expectLater(
        commit(me, [
          set('posts/p', post({'body': 'Edited'}), stamped: true),
        ]),
        denied,
      );
    });
  });

  group('likes', () {
    final like = set('posts/p/likes/other', {'uid': 'other'});

    test('change the count by one, together with the like', () async {
      await publish();
      await expectLater(commit(other, [bump('posts/p', 1)]), denied);
      await expectLater(commit(other, [like]), denied);
      await expectLater(commit(other, [like, bump('posts/p', 5)]), denied);
      await expectLater(commit(other, [like, bump('posts/p', 1)]), allowed);
    });

    test('cannot be repeated, but can be taken back', () async {
      await publish();
      await commit(other, [like, bump('posts/p', 1)]);
      await expectLater(commit(other, [like, bump('posts/p', 1)]), denied);
      final unlike = remove('posts/p/likes/other');
      await expectLater(commit(other, [unlike]), denied);
      await expectLater(commit(other, [unlike, bump('posts/p', -1)]), allowed);
    });
  });

  test('comments can be removed by their writer or the post author', () async {
    await publish();
    Future<bool> comment() => commit(other, [
      set('posts/p/comments/c', {
        'uid': 'other',
        'author': 'O',
        'body': 'Hi',
      }, stamped: true),
    ]);
    const path = 'posts/p/comments/c';
    await expectLater(comment(), allowed);
    await expectLater(commit(_token('third'), [remove(path)]), denied);
    await expectLater(commit(other, [remove(path)]), allowed);
    await expectLater(comment(), allowed);
    await expectLater(commit(me, [remove(path)]), allowed);
  });

  test('reports are readable by moderators only', () async {
    await expectLater(
      commit(other, [
        set('reports/p_other', {'uid': 'other', 'postId': 'p'}, stamped: true),
      ]),
      allowed,
    );
    await expectLater(read(other, 'reports/p_other'), denied);
    await expectLater(
      read(_token('mod', moderator: true), 'reports/p_other'),
      allowed,
    );
  });
}
