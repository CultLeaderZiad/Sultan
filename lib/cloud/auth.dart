import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../features/zakat/zakat.dart';
import 'env.dart';
import 'session.dart';

enum AuthProblem { wrong, inUse, weak, offline, tooMany, cancelled, other }

AuthProblem authProblem(Object error) {
  if (error is! FirebaseException) return AuthProblem.other;
  return switch (error.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-email' ||
    'user-disabled' => AuthProblem.wrong,
    'email-already-in-use' => AuthProblem.inUse,
    'weak-password' ||
    'password-does-not-meet-requirements' => AuthProblem.weak,
    'network-request-failed' || 'unavailable' => AuthProblem.offline,
    'too-many-requests' => AuthProblem.tooMany,
    'popup-closed-by-user' ||
    'cancelled-popup-request' ||
    'web-context-canceled' ||
    'canceled' => AuthProblem.cancelled,
    _ => AuthProblem.other,
  };
}

final authProvider = Provider(AuthService.new);

class AuthService {
  AuthService(this._ref);

  final Ref _ref;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// On iOS, offering Google would oblige the app to offer Sign in with Apple
  /// as well (App Review 4.8), so iPhones use email.
  bool get offersGoogle =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signUp(
    String email,
    String password, {
    required bool arabic,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await sendVerification(arabic: arabic).catchError((_) {});
  }

  Future<void> signInWithGoogle() => kIsWeb
      ? _auth.signInWithPopup(GoogleAuthProvider())
      : _auth.signInWithProvider(GoogleAuthProvider());

  /// Succeeds for unknown addresses too, so it can't reveal who has an account.
  Future<void> sendReset(String email, {required bool arabic}) async {
    await _auth.setLanguageCode(arabic ? 'ar' : 'en');
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  }

  Future<void> sendVerification({required bool arabic}) async {
    await _auth.setLanguageCode(arabic ? 'ar' : 'en');
    await _auth.currentUser?.sendEmailVerification();
  }

  /// Returns whether the address is confirmed. Fetches a new token as well,
  /// because the security rules read the old one until it expires.
  Future<bool> refreshVerification() async {
    await _auth.currentUser?.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    if (verified) await _auth.currentUser?.getIdToken(true);
    return verified;
  }

  /// Returns false, still signed in, if changes haven't reached the server and
  /// [force] is not set.
  Future<bool> signOut({bool force = false}) async {
    if (!force) {
      try {
        await _ref
            .read(firestoreProvider)
            .waitForPendingWrites()
            .timeout(const Duration(seconds: 4));
      } on Object {
        return false;
      }
    }
    await _auth.signOut();
    await _forgetUser();
    return true;
  }

  /// Deletes everything the user stored, then the account itself. Asks for the
  /// credentials first: Firebase refuses to delete an account after an old
  /// sign-in, and by then the data would already be gone.
  Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser!;
    if (password != null) {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
    } else if (kIsWeb) {
      await user.reauthenticateWithPopup(GoogleAuthProvider());
    } else {
      await user.reauthenticateWithProvider(GoogleAuthProvider());
    }
    await _ref.read(communityProvider)!.deleteMine();
    await _ref.read(cloudStoreProvider)!.wipe();
    await user.delete();
    await _forgetUser();
  }

  /// Leaves nothing of this person on a shared device.
  Future<void> _forgetUser() async {
    _ref.read(zakatAssetsProvider.notifier).change(const ZakatAssets());
    final settings = _ref.read(settingsProvider);
    _ref.read(settingsProvider.notifier).change(settings.copyWith(name: ''));
    // On the web the cache is only in memory, and the plugin keeps handing out
    // the closed instance: the next sign-in would find nothing.
    if (kIsWeb) return;
    try {
      final db = _ref.read(firestoreProvider);
      await db.terminate();
      await db.clearPersistence();
      if (Env.emulatorHost.isNotEmpty) {
        FirebaseFirestore.instance.useFirestoreEmulator(Env.emulatorHost, 8080);
      }
    } on Object catch (e) {
      debugPrint('Could not clear the Firestore cache: $e');
    }
    _ref.invalidate(firestoreProvider);
  }
}
