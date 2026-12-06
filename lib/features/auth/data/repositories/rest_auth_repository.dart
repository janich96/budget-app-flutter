import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../desktop_oauth/desktop_google_oauth.dart';
import '../rest/firebase_rest_auth.dart';

/// Авторизация на Linux через Firebase REST API: Google (в системном браузере) или почта и пароль.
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
  Future<Either<Failure, AppUser>> signInWithEmail({required String email, required String password}) async {
    try {
      return right(_map(await _auth.signInWithPassword(email: email, password: password))!);
    } catch (e) {
      return left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail({required String email, required String password}) async {
    try {
      return right(_map(await _auth.signUpWithPassword(email: email, password: password))!);
    } catch (e) {
      return left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordReset(email);
      return right(unit);
    } catch (e) {
      return left(_failure(e));
    }
  }

  static Failure _failure(Object e) {
    if (e is FirebaseRestAuthException) {
      final code = e.code == null ? null : authErrorFromRestCode(e.code!);
      return code == null ? ServerFailure(e.message) : AuthFailure(code, e.message);
    }
    // Нет сети, DNS, обрыв соединения: http оборачивает их в ClientException.
    if (e is http.ClientException) {
      return AuthFailure(AuthErrorCode.network, '$e');
    }
    return ServerFailure('$e');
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
