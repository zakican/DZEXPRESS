import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/models/user_model.dart';

part 'auth_provider.g.dart';

// ── Firebase Auth stream ──────────────────────

@riverpod
Stream<User?> authState(Ref ref) => FirebaseAuth.instance.authStateChanges();

// ── Current Firebase user ─────────────────────

@riverpod
User? currentFirebaseUser(Ref ref) =>
    ref.watch(authStateProvider).valueOrNull;

// ── Auth actions ──────────────────────────────

@riverpod
class AuthActions extends _$AuthActions {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = const AsyncData(null);
      return cred;
    } on FirebaseAuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    state = const AsyncLoading();
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName('$firstName $lastName');
      state = const AsyncData(null);
      return cred;
    } on FirebaseAuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    state = const AsyncData(null);
  }

  Future<void> sendPasswordReset(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  String localizeFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'too-many-requests':
        return 'تم تجاوز عدد المحاولات. يرجى المحاولة لاحقاً';
      case 'network-request-failed':
        return 'خطأ في الشبكة. تحقق من اتصالك';
      default:
        return 'حدث خطأ. يرجى المحاولة مجدداً';
    }
  }
}

// ── App user profile ──────────────────────────

final appUserProvider = StateProvider<UserModel?>((ref) => null);
