import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../auth_failure.dart';

export '../auth_failure.dart';

/// Базовая сущность пользователя для приложения
class AppUser {
  final String id;
  final String? email;
  final String? displayName;

  AppUser({required this.id, this.email, this.displayName});
}

/// Интерфейс репозитория авторизации
abstract interface class IAuthRepository {
  /// Текущий стрим состояния юзера (null = не авторизован / демо-режим)
  Stream<AppUser?> get authStateChanges;

  /// Текущий пользователь синхронно
  AppUser? get currentUser;

  /// Войти через Google
  Future<Either<Failure, AppUser>> signInWithGoogle();

  /// Войти по почте и паролю. Ошибки, понятные пользователю, — [AuthFailure].
  Future<Either<Failure, AppUser>> signInWithEmail({required String email, required String password});

  /// Создать аккаунт с почтой и паролем и сразу войти в него.
  Future<Either<Failure, AppUser>> signUpWithEmail({required String email, required String password});

  /// Отправить письмо со ссылкой для сброса пароля.
  Future<Either<Failure, Unit>> sendPasswordReset(String email);

  /// Войти анонимно (демо-режим / гость в облаке, если нужно)
  /// Но мы будем использовать SharedPreferences для демо,
  /// так что здесь просто для полноты картины.
  Future<Either<Failure, AppUser>> signInAnonymously();

  /// Выйти из аккаунта
  Future<Either<Failure, Unit>> signOut();
}
