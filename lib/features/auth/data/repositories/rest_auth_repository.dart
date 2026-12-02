import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../desktop_oauth/desktop_google_oauth.dart';
import '../rest/firebase_rest_auth.dart';

/// Авторизация на Linux: Google в системном браузере, затем Firebase через REST API.
class RestAuthRepository implements IAuthRepository {
  final FirebaseRestAuth _auth;

  RestAuthRepository(this._auth);

  static AppUser? _map(RestAuthUser? user) =>
      user == null ? null : AppUser(id: user.uid, email: user.email, displayName: user.displayName);

  @override
  Stream<AppUser?> get authStateChanges => _auth.userChanges.map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    try {
      final tokens = await signInWithGoogleInBrowser();
      final user = await _auth.signInWithGoogle(idToken: tokens.idToken, accessToken: tokens.accessToken);
      return right(_map(user)!);
    } catch (e) {
      return left(ServerFailure('Google Sign In Error: $e'));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signInAnonymously() async {
    try {
      return right(_map(await _auth.signInAnonymously())!);
    } catch (e) {
      return left(ServerFailure('An error occurred during anonymous auth: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _auth.signOut();
      return right(unit);
    } catch (e) {
      return left(ServerFailure('Failed to sign out: $e'));
    }
  }
}
