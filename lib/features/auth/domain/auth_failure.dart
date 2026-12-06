import '../../../core/errors/failures.dart';

/// Причина неудачного входа, которую стоит объяснить пользователю его языком.
enum AuthErrorCode {
  invalidEmail,

  /// Неверная почта или пароль. Firebase с защитой от перебора адресов не говорит,
  /// что именно не так, поэтому «нет такого аккаунта» и «неверный пароль» — одна ошибка.
  invalidCredentials,
  emailInUse,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,

  /// Вход по почте не включён в Firebase Console (Authentication → Sign-in method).
  emailSignInDisabled,
}

class AuthFailure extends Failure {
  final AuthErrorCode code;

  const AuthFailure(this.code, String message) : super(message);
}

/// Коды ошибок FlutterFire (`FirebaseAuthException.code`).
AuthErrorCode? authErrorFromFirebaseCode(String code) => switch (code) {
      'invalid-email' || 'missing-email' => AuthErrorCode.invalidEmail,
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'invalid-login-credentials' ||
      'missing-password' =>
        AuthErrorCode.invalidCredentials,
      'email-already-in-use' => AuthErrorCode.emailInUse,
      'weak-password' => AuthErrorCode.weakPassword,
      'user-disabled' => AuthErrorCode.userDisabled,
      'too-many-requests' => AuthErrorCode.tooManyRequests,
      'network-request-failed' => AuthErrorCode.network,
      'operation-not-allowed' => AuthErrorCode.emailSignInDisabled,
      _ => null,
    };

/// Коды ошибок REST API Identity Toolkit (`error.message`, например `WEAK_PASSWORD : ...`).
AuthErrorCode? authErrorFromRestCode(String code) => switch (code) {
      'INVALID_EMAIL' || 'MISSING_EMAIL' => AuthErrorCode.invalidEmail,
      'EMAIL_NOT_FOUND' ||
      'INVALID_PASSWORD' ||
      'INVALID_LOGIN_CREDENTIALS' ||
      'MISSING_PASSWORD' =>
        AuthErrorCode.invalidCredentials,
      'EMAIL_EXISTS' => AuthErrorCode.emailInUse,
      'WEAK_PASSWORD' => AuthErrorCode.weakPassword,
      'USER_DISABLED' => AuthErrorCode.userDisabled,
      'TOO_MANY_ATTEMPTS_TRY_LATER' => AuthErrorCode.tooManyRequests,
      'OPERATION_NOT_ALLOWED' || 'PASSWORD_LOGIN_DISABLED' => AuthErrorCode.emailSignInDisabled,
      _ => null,
    };
