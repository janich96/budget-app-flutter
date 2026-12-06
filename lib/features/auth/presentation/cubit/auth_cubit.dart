import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/i_auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IAuthRepository _authRepository;
  StreamSubscription? _authSubscription;

  AuthCubit(this._authRepository) : super(const AuthState.initial()) {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    // Подписываемся на изменения в Firebase Auth (вход, авто-логин и выход)
    _authSubscription?.cancel();
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        emit(AuthState.authenticated(user));
      } else {
        // При запуске приложения, если юзер не входил, мы попадаем сюда
        // Изначально показываем login-экран (initial/unauthenticated).
        // Если юзер выбрал "Демо", то стейт изменится на demoMode.
        // Чтобы не сбить demoMode при обновлениях, проверяем текущий стейт
        final isDemo = state.maybeMap(
          demoMode: (_) => true,
          orElse: () => false,
        );
        if (!isDemo) {
          emit(const AuthState.initial());
        }
      }
    });
  }

  Future<void> signInWithGoogle() => _signIn(_authRepository.signInWithGoogle);

  Future<void> signInWithEmail(String email, String password) =>
      _signIn(() => _authRepository.signInWithEmail(email: email.trim(), password: password));

  Future<void> signUpWithEmail(String email, String password) =>
      _signIn(() => _authRepository.signUpWithEmail(email: email.trim(), password: password));

  Future<void> _signIn(Future<Either<Failure, AppUser>> Function() action) async {
    emit(const AuthState.loading());
    final result = await action();
    result.fold(
      (failure) => emit(_error(failure)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  /// Отправляет письмо для сброса пароля. true — письмо ушло.
  Future<bool> sendPasswordReset(String email) async {
    emit(const AuthState.loading());
    final result = await _authRepository.sendPasswordReset(email.trim());
    return result.fold(
      (failure) {
        emit(_error(failure));
        return false;
      },
      (_) {
        emit(const AuthState.initial());
        return true;
      },
    );
  }

  static AuthState _error(Failure failure) =>
      AuthState.error(failure.message, code: failure is AuthFailure ? failure.code : null);

  Future<void> enterDemoMode() async {
    // Демо-режим, когда данные пишутся только в LocalFinanceRepository
    emit(const AuthState.demoMode());
  }

  Future<void> signOut() async {
    emit(const AuthState.loading());
    // Если мы были в демо, firebase_auth.signOut() ничего не сломает
    final result = await _authRepository.signOut();
    result.fold(
      (failure) => emit(AuthState.error(failure.message)),
      (_) => emit(const AuthState.initial()),
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
