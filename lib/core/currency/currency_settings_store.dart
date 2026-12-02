import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../cloud/firestore_rest_client.dart';

/// Удалённое хранилище выбранной валюты для текущего пользователя.
abstract interface class CurrencySettingsStore {
  /// Код валюты из аккаунта или null, если пользователь её ещё не выбирал.
  Future<String?> load();

  Future<void> save(String code);
}

/// Хранит валюту в документе пользователя `users/{uid}`, рядом с его данными.
class FirestoreCurrencySettingsStore implements CurrencySettingsStore {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreCurrencySettingsStore(this._firestore, this._auth);

  static const _field = 'currency';

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _auth.currentUser?.uid;
    return uid == null ? null : _firestore.collection('users').doc(uid);
  }

  @override
  Future<String?> load() async {
    final doc = _userDoc;
    if (doc == null) return null;
    final snapshot = await doc.get();
    final value = snapshot.data()?[_field];
    return value is String ? value : null;
  }

  @override
  Future<void> save(String code) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.set({_field: code}, SetOptions(merge: true));
  }
}

/// То же поле `currency` документа `users/{uid}`, но через Firestore REST API (Linux).
class RestCurrencySettingsStore implements CurrencySettingsStore {
  final FirestoreRestClient _client;
  final String? Function() _uid;

  RestCurrencySettingsStore(this._client, {required String? Function() uid}) : _uid = uid;

  static const _field = 'currency';

  @override
  Future<String?> load() async {
    final uid = _uid();
    if (uid == null) return null;
    final value = (await _client.get('users/$uid'))?[_field];
    return value is String ? value : null;
  }

  @override
  Future<void> save(String code) async {
    final uid = _uid();
    if (uid == null) return;
    await _client.merge('users/$uid', {_field: code});
  }
}
