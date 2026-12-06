import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Пользователь Firebase, вошедший через REST API.
class RestAuthUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;

  const RestAuthUser({
    required this.uid,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
    this.email,
    this.displayName,
  });

  RestAuthUser withTokens({required String idToken, required String refreshToken, required DateTime expiresAt}) =>
      RestAuthUser(
        uid: uid,
        email: email,
        displayName: displayName,
        idToken: idToken,
        refreshToken: refreshToken,
        expiresAt: expiresAt,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'idToken': idToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
      };

  static RestAuthUser? fromJson(Object? json) {
    if (json is! Map) return null;
    final uid = json['uid'];
    final idToken = json['idToken'];
    final refreshToken = json['refreshToken'];
    final expiresAt = json['expiresAt'] is String ? DateTime.tryParse(json['expiresAt'] as String) : null;
    if (uid is! String || idToken is! String || refreshToken is! String || expiresAt == null) return null;
    return RestAuthUser(
      uid: uid,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      idToken: idToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }
}

class FirebaseRestAuthException implements Exception {
  final String message;

  /// Код ошибки Identity Toolkit, например `EMAIL_EXISTS` или `INVALID_LOGIN_CREDENTIALS`.
  final String? code;

  const FirebaseRestAuthException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Firebase Authentication через REST API (Identity Toolkit) — для Linux, где нет FlutterFire.
///
/// Сессия (ID-токен и токен обновления) хранится в SharedPreferences, поэтому
/// после перезапуска пользователь остаётся в аккаунте, как в других версиях.
class FirebaseRestAuth {
  static const _prefKey = 'firebase_rest_session';

  /// Токен обновляем заранее, чтобы он не истёк посреди запроса.
  static const _refreshMargin = Duration(minutes: 5);

  final SharedPreferences _prefs;
  final String _apiKey;
  final http.Client _http;
  final _changes = StreamController<RestAuthUser?>.broadcast();
  RestAuthUser? _user;
  Future<RestAuthUser>? _refreshing;

  FirebaseRestAuth(this._prefs, {required String apiKey, http.Client? client})
      : _apiKey = apiKey,
        _http = client ?? http.Client() {
    final saved = _prefs.getString(_prefKey);
    if (saved != null) {
      try {
        _user = RestAuthUser.fromJson(jsonDecode(saved));
      } catch (_) {
        _user = null;
      }
    }
  }

  RestAuthUser? get currentUser => _user;

  /// Как `FirebaseAuth.authStateChanges`: сразу текущий пользователь, затем каждый вход и выход.
  Stream<RestAuthUser?> get userChanges async* {
    yield _user;
    yield* _changes.stream;
  }

  /// Вход по ID-токену Google (полученному через браузер).
  Future<RestAuthUser> signInWithGoogle({required String idToken, String? accessToken}) async {
    final postBody = Uri(queryParameters: {
      'id_token': idToken,
      if (accessToken != null) 'access_token': accessToken,
      'providerId': 'google.com',
    }).query;
    final json = await _post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:signInWithIdp', {'key': _apiKey}),
      jsonBody: {
        'postBody': postBody,
        'requestUri': 'http://localhost',
        'returnIdpCredential': true,
        'returnSecureToken': true,
      },
    );
    return _setUser(RestAuthUser(
      uid: json['localId'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      idToken: json['idToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: _expiry(json['expiresIn']),
    ));
  }

  Future<RestAuthUser> signInWithPassword({required String email, required String password}) =>
      _emailAuth('/v1/accounts:signInWithPassword', email: email, password: password);

  /// Создаёт аккаунт с почтой и паролем и входит в него.
  Future<RestAuthUser> signUpWithPassword({required String email, required String password}) =>
      _emailAuth('/v1/accounts:signUp', email: email, password: password);

  Future<RestAuthUser> _emailAuth(String path, {required String email, required String password}) async {
    final json = await _post(
      Uri.https('identitytoolkit.googleapis.com', path, {'key': _apiKey}),
      jsonBody: {'email': email, 'password': password, 'returnSecureToken': true},
    );
    return _setUser(RestAuthUser(
      uid: json['localId'] as String,
      email: json['email'] as String? ?? email,
      displayName: json['displayName'] as String?,
      idToken: json['idToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: _expiry(json['expiresIn']),
    ));
  }

  Future<void> sendPasswordReset(String email) async {
    await _post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:sendOobCode', {'key': _apiKey}),
      jsonBody: {'requestType': 'PASSWORD_RESET', 'email': email},
    );
  }

  Future<RestAuthUser> signInAnonymously() async {
    final json = await _post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:signUp', {'key': _apiKey}),
      jsonBody: {'returnSecureToken': true},
    );
    return _setUser(RestAuthUser(
      uid: json['localId'] as String,
      idToken: json['idToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: _expiry(json['expiresIn']),
    ));
  }

  Future<void> signOut() async {
    await _prefs.remove(_prefKey);
    _user = null;
    _changes.add(null);
  }

  /// Действующий ID-токен для запросов к Firestore.
  Future<String> idToken({bool forceRefresh = false}) async {
    final user = _user;
    if (user == null) throw const FirebaseRestAuthException('User not authenticated');
    if (!forceRefresh && DateTime.now().add(_refreshMargin).isBefore(user.expiresAt)) return user.idToken;
    // Несколько одновременных запросов обновляют токен один раз.
    final refreshed = await (_refreshing ??= _refresh(user).whenComplete(() => _refreshing = null));
    return refreshed.idToken;
  }

  Future<RestAuthUser> _refresh(RestAuthUser user) async {
    final Map<String, dynamic> json;
    try {
      json = await _post(
        Uri.https('securetoken.googleapis.com', '/v1/token', {'key': _apiKey}),
        formBody: {'grant_type': 'refresh_token', 'refresh_token': user.refreshToken},
      );
    } on FirebaseRestAuthException catch (e) {
      // Токен отозван или аккаунт удалён — сессию не восстановить, выходим.
      if (e.message.contains('TOKEN_EXPIRED') ||
          e.message.contains('INVALID_REFRESH_TOKEN') ||
          e.message.contains('USER_DISABLED') ||
          e.message.contains('USER_NOT_FOUND')) {
        await signOut();
      }
      rethrow;
    }
    final updated = user.withTokens(
      idToken: json['id_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresAt: _expiry(json['expires_in']),
    );
    // Пользователь мог выйти, пока шёл запрос.
    if (_user?.uid != user.uid) throw const FirebaseRestAuthException('User signed out');
    _user = updated;
    await _prefs.setString(_prefKey, jsonEncode(updated.toJson()));
    return updated;
  }

  Future<RestAuthUser> _setUser(RestAuthUser user) async {
    _user = user;
    await _prefs.setString(_prefKey, jsonEncode(user.toJson()));
    _changes.add(user);
    return user;
  }

  static DateTime _expiry(Object? expiresIn) =>
      DateTime.now().add(Duration(seconds: int.tryParse('${expiresIn ?? ''}') ?? 3600));

  Future<Map<String, dynamic>> _post(Uri uri, {Map<String, dynamic>? jsonBody, Map<String, String>? formBody}) async {
    final response = jsonBody != null
        ? await _http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(jsonBody))
        : await _http.post(uri, body: formBody);
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw FirebaseRestAuthException('Firebase Auth error ${response.statusCode}');
    }
    if (response.statusCode != 200 || json is! Map<String, dynamic>) {
      final error = json is Map ? json['error'] : null;
      final message = error is Map ? error['message'] : null;
      // «WEAK_PASSWORD : Password should be at least 6 characters» → WEAK_PASSWORD.
      final code = message is String ? message.split(RegExp(r'[\s:]')).first : null;
      throw FirebaseRestAuthException(
        'Firebase Auth error ${response.statusCode}: ${message ?? response.body}',
        code: code,
      );
    }
    return json;
  }
}
