import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/money.dart';
import '../data/providers.dart';
import '../features/zakat/zakat.dart';
import 'cloud_store.dart';
import 'community.dart';

/// Whether this build has a working Firebase project. Overridden in `main`.
final firebaseAvailableProvider = Provider<bool>((_) => false);

final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

@immutable
class Account {
  const Account({
    required this.uid,
    required this.email,
    required this.verified,
    required this.hasPassword,
  });

  final String uid;
  final String email;
  final bool verified;

  /// False for people who signed in with Google.
  final bool hasPassword;

  @override
  bool operator ==(Object other) =>
      other is Account &&
      other.uid == uid &&
      other.email == email &&
      other.verified == verified &&
      other.hasPassword == hasPassword;

  @override
  int get hashCode => Object.hash(uid, email, verified, hasPassword);
}

/// The signed-in account, or null.
final accountProvider = StreamProvider<Account?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) return Stream.value(null);
  return FirebaseAuth.instance.userChanges().map(
    (user) => user == null
        ? null
        : Account(
            uid: user.uid,
            email: user.email ?? '',
            verified: user.emailVerified,
            hasPassword: user.providerData.any(
              (p) => p.providerId == EmailAuthProvider.PROVIDER_ID,
            ),
          ),
  );
});

final _uidProvider = Provider<String?>(
  (ref) => ref.watch(accountProvider).value?.uid,
);

/// Null when signed out.
final cloudStoreProvider = Provider<CloudStore?>((ref) {
  final uid = ref.watch(_uidProvider);
  if (uid == null) return null;
  final store = CloudStore(ref.watch(firestoreProvider), uid);
  ref.onDispose(store.dispose);
  return store;
});

final communityProvider = Provider<Community?>((ref) {
  final uid = ref.watch(_uidProvider);
  return uid == null ? null : Community(ref.watch(firestoreProvider), uid);
});

final syncErrorsProvider = StreamProvider<Object>(
  (ref) => ref.watch(cloudStoreProvider)?.errors ?? const Stream.empty(),
);

/// After sign-in, moves what was recorded on the device into the account, then
/// keeps the profile (name, currency, zakat details) in step.
///
/// If it is interrupted the device copy is still there, and the next launch
/// repeats the upload. Record ids don't change, so nothing is duplicated.
final profileSyncProvider = Provider<void>((ref) {
  final store = ref.watch(cloudStoreProvider);
  if (store == null) return;
  Future.microtask(() async {
    try {
      await _adoptDeviceRecords(ref, store);
      await _pullProfile(ref, store);
    } on Object catch (e) {
      debugPrint('Profile sync will retry on next launch: $e');
      return;
    }
    if (!ref.mounted) return;
    void push() => _pushProfile(ref, store);
    ref
      ..listen(
        settingsProvider.select((s) => (s.name, s.currency)),
        (_, _) => push(),
      )
      ..listen(zakatAssetsProvider, (_, _) => push());
  });
});

Future<void> _adoptDeviceRecords(Ref ref, CloudStore store) async {
  final device = ref.read(databaseProvider);
  final settings = ref.read(settingsProvider);
  if (settings.demo) {
    ref.read(zakatAssetsProvider.notifier).change(const ZakatAssets());
    ref.read(settingsProvider.notifier).change(settings.copyWith(demo: false));
  } else {
    final data = await device.readAll();
    if (data.isEmpty) return;
    await store.putAll(data);
  }
  await device.wipe();
}

Future<void> _pullProfile(Ref ref, CloudStore store) async {
  final profile = (await store.profile.get()).data();
  if (!ref.mounted) return;
  if (profile == null) {
    _pushProfile(ref, store);
    return;
  }
  final settings = ref.read(settingsProvider);
  ref
      .read(settingsProvider.notifier)
      .change(
        settings.copyWith(
          name: profile['name'] as String?,
          currency: Currency.values.asNameMap()[profile['currency']],
        ),
      );
  final zakat = profile['zakat'];
  if (zakat is Map) {
    ref
        .read(zakatAssetsProvider.notifier)
        .change(ZakatAssets.fromJson(Map<String, dynamic>.from(zakat)));
  }
}

void _pushProfile(Ref ref, CloudStore store) {
  final settings = ref.read(settingsProvider);
  store.profile
      .set({
        'name': settings.name,
        'currency': settings.currency.name,
        'zakat': ref.read(zakatAssetsProvider).toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      })
      .catchError((Object e) => debugPrint('Profile not saved: $e'));
}
