import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../desktop_oauth/desktop_google_oauth.dart';
import '../../domain/repositories/i_auth_repository.dart';

class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthRepository(this._firebaseAuth);

  AppUser? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  @override
  Stream<AppUser?> get authStateChanges => _firebaseAuth.authStateChanges().map(_mapFirebaseUser);

  @override
  AppUser? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    try {
      final UserCredential userCredential;
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        provider.addScope('email');
        provider.addScope('profile');
        userCredential = await _firebaseAuth.signInWithPopup(provider);
      } else if (usesDesktopGoogleOAuth) {
        final tokens = await signInWithGoogleInBrowser();
        final credential = GoogleAuthProvider.credential(
          idToken: tokens.idToken,
          accessToken: tokens.accessToken,
        );
        userCredential = await _firebaseAuth.signInWithCredential(credential);
      } else {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        userCredential = await _firebaseAuth.signInWithCredential(credential);
      }

      final user = userCredential.user;

      if (user != null) {
        return right(_mapFirebaseUser(user)!);
      }
      return left(const ServerFailure('Failed to sign in with Google.'));
    } catch (e) {
      return left(ServerFailure('Google Sign In Error: $e'));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signInWithEmail({required String email, required String password}) =>
      _emailAuth(() => _firebaseAuth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail({required String email, required String password}) =>
      _emailAuth(() => _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password));

  Future<Either<Failure, AppUser>> _emailAuth(Future<UserCredential> Function() action) async {
    try {
      final user = (await action()).user;
      if (user != null) return right(_mapFirebaseUser(user)!);
      return left(const ServerFailure('Failed to sign in.'));
    } catch (e) {
      return left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return right(unit);
    } catch (e) {
      return left(_failure(e));
    }
  }

  static Failure _failure(Object e) {
    if (e is FirebaseAuthException) {
      final code = authErrorFromFirebaseCode(e.code);
      if (code != null) return AuthFailure(code, e.message ?? e.code);
      return ServerFailure(e.message ?? e.code);
    }
    return ServerFailure('$e');
  }

  @override
  Future<Either<Failure, AppUser>> signInAnonymously() async {
    try {
      final cred = await _firebaseAuth.signInAnonymously();
      final user = cred.user;
      if (user != null) {
        return right(_mapFirebaseUser(user)!);
      }
      return left(const ServerFailure('Anonymous login failed.'));
    } catch (e) {
      return left(ServerFailure('An error occurred during anonymous auth: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      final viaGoogle =
          _firebaseAuth.currentUser?.providerData.any((p) => p.providerId == GoogleAuthProvider.PROVIDER_ID) ?? false;
      if (viaGoogle && !kIsWeb && !usesDesktopGoogleOAuth) {
        // Сбой выхода из Google не должен мешать выйти из аккаунта приложения.
        try {
          await GoogleSignIn.instance.signOut();
        } catch (_) {}
      }
      await _firebaseAuth.signOut();
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to sign out: $e'));
    }
  }
}
