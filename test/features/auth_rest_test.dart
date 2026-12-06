import 'dart:convert';

import 'package:budget_app/features/auth/data/repositories/rest_auth_repository.dart';
import 'package:budget_app/features/auth/data/rest/firebase_rest_auth.dart';
import 'package:budget_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Identity Toolkit в памяти: ровно те методы, что нужны для входа по почте.
class FakeIdentityToolkit {
  final accounts = <String, String>{};
  final resets = <String>[];

  late final client = MockClient((request) async {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final email = body['email'] as String?;
    switch (request.url.path) {
      case '/v1/accounts:signUp':
        if (accounts.containsKey(email)) return _error('EMAIL_EXISTS');
        if ((body['password'] as String).length < 6) {
          return _error('WEAK_PASSWORD : Password should be at least 6 characters');
        }
        accounts[email!] = body['password'] as String;
        return _session(email);
      case '/v1/accounts:signInWithPassword':
        if (accounts[email] != body['password']) return _error('INVALID_LOGIN_CREDENTIALS');
        return _session(email!);
      case '/v1/accounts:sendOobCode':
        expect(body['requestType'], 'PASSWORD_RESET');
        resets.add(email!);
        return http.Response(jsonEncode({'email': email}), 200);
    }
    return http.Response('unsupported', 404);
  });

  static http.Response _session(String email) => http.Response(
      jsonEncode({
        'localId': 'uid-$email',
        'email': email,
        'idToken': 'id-token',
        'refreshToken': 'refresh-token',
        'expiresIn': '3600',
      }),
      200);

  static http.Response _error(String message) => http.Response(
      jsonEncode({
        'error': {'code': 400, 'message': message}
      }),
      400);
}

void main() {
  late FakeIdentityToolkit server;
  late FirebaseRestAuth auth;
  late RestAuthRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = FakeIdentityToolkit();
    auth = FirebaseRestAuth(await SharedPreferences.getInstance(), apiKey: 'key', client: server.client);
    repo = RestAuthRepository(auth);
  });

  test('sign up, sign out and sign in again with email and password', () async {
    final created = await repo.signUpWithEmail(email: 'me@example.com', password: 'secret1');
    expect(created.getRight().toNullable()?.email, 'me@example.com');
    expect(repo.currentUser?.id, 'uid-me@example.com');

    await repo.signOut();
    expect(repo.currentUser, isNull);

    final signedIn = await repo.signInWithEmail(email: 'me@example.com', password: 'secret1');
    expect(signedIn.isRight(), isTrue);
    expect(await auth.idToken(), 'id-token');

    // Сессия переживает перезапуск приложения.
    final restored = FirebaseRestAuth(await SharedPreferences.getInstance(), apiKey: 'key', client: server.client);
    expect(restored.currentUser?.email, 'me@example.com');
  });

  AuthErrorCode? codeOf(dynamic result) =>
      result.getLeft().toNullable() is AuthFailure ? (result.getLeft().toNullable() as AuthFailure).code : null;

  test('Identity Toolkit errors become readable auth errors', () async {
    server.accounts['taken@example.com'] = 'secret1';

    expect(
        codeOf(await repo.signUpWithEmail(email: 'taken@example.com', password: 'secret1')), AuthErrorCode.emailInUse);
    expect(codeOf(await repo.signUpWithEmail(email: 'new@example.com', password: '123')), AuthErrorCode.weakPassword);
    expect(codeOf(await repo.signInWithEmail(email: 'taken@example.com', password: 'nope')),
        AuthErrorCode.invalidCredentials);
    expect(repo.currentUser, isNull);
  });

  test('network failure is reported as such', () async {
    final offline = RestAuthRepository(FirebaseRestAuth(await SharedPreferences.getInstance(),
        apiKey: 'key', client: MockClient((_) => throw http.ClientException('Failed host lookup'))));
    expect(codeOf(await offline.signInWithEmail(email: 'me@example.com', password: 'secret1')), AuthErrorCode.network);
  });

  test('password reset email is requested', () async {
    final result = await repo.sendPasswordReset('me@example.com');
    expect(result.isRight(), isTrue);
    expect(server.resets, ['me@example.com']);
  });
}
