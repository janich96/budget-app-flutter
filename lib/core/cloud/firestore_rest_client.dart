import 'dart:convert';

import 'package:http/http.dart' as http;

/// Выдаёт действующий ID-токен Firebase; [forceRefresh] — обновить его, даже если срок не истёк.
typedef IdTokenProvider = Future<String> Function({bool forceRefresh});

/// Ответ Firestore с ошибкой.
class FirestoreRestException implements Exception {
  final int statusCode;
  final String body;

  const FirestoreRestException(this.statusCode, this.body);

  @override
  String toString() => 'Firestore REST error $statusCode: $body';
}

/// Документ Firestore: путь относительно корня базы и данные в виде обычного JSON.
class FirestoreDocument {
  final String path;
  final Map<String, dynamic> data;

  const FirestoreDocument(this.path, this.data);
}

/// Минимальный клиент Firestore REST API (v1) — для Linux, где нет FlutterFire.
///
/// Работает от имени пользователя: запросы подписаны его ID-токеном, поэтому
/// действуют те же правила безопасности (`firestore.rules`), что и в других версиях.
/// Данные хранятся в том же формате, что пишет cloud_firestore, — версии
/// на разных платформах видят одни и те же документы.
class FirestoreRestClient {
  final String projectId;
  final IdTokenProvider _idToken;
  final http.Client _http;

  FirestoreRestClient({required this.projectId, required IdTokenProvider idToken, http.Client? client})
      : _idToken = idToken,
        _http = client ?? http.Client();

  String get _databasePath => 'projects/$projectId/databases/(default)/documents';

  Uri _uri(String path, [Map<String, dynamic>? query]) =>
      Uri.https('firestore.googleapis.com', '/v1/$_databasePath${path.isEmpty ? '' : '/$path'}', query);

  /// Документ по пути `collection/doc/...` или null, если его нет.
  Future<Map<String, dynamic>?> get(String path) async {
    final response = await _send('GET', _uri(path), allowNotFound: true);
    if (response == null) return null;
    return FirestoreValueCodec.decodeFields(response['fields']);
  }

  /// Все документы коллекции (с постраничной загрузкой).
  Future<List<FirestoreDocument>> list(String collectionPath) async {
    final documents = <FirestoreDocument>[];
    String? pageToken;
    do {
      final response = await _send(
        'GET',
        _uri(collectionPath, {'pageSize': '300', if (pageToken != null) 'pageToken': pageToken}),
        allowNotFound: true,
      );
      if (response == null) break;
      for (final raw in (response['documents'] as List?) ?? const []) {
        final doc = raw as Map<String, dynamic>;
        documents.add(FirestoreDocument(_relativePath(doc['name'] as String), FirestoreValueCodec.decodeFields(doc['fields'])));
      }
      pageToken = response['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);
    return documents;
  }

  /// Записывает документ целиком (как `set` без merge); создаёт, если его нет.
  Future<void> set(String path, Map<String, dynamic> data) async {
    await _send('PATCH', _uri(path), body: {'fields': FirestoreValueCodec.encodeFields(data)});
  }

  /// Обновляет только перечисленные поля верхнего уровня (как `set` с merge: true).
  Future<void> merge(String path, Map<String, dynamic> data) async {
    final uri = Uri.parse('${_uri(path)}?${data.keys.map((k) => 'updateMask.fieldPaths=${Uri.encodeQueryComponent(_fieldPath(k))}').join('&')}');
    await _send('PATCH', uri, body: {'fields': FirestoreValueCodec.encodeFields(data)});
  }

  Future<void> delete(String path) async {
    await _send('DELETE', _uri(path), allowNotFound: true);
  }

  /// Удаляет несколько документов одной транзакцией.
  Future<void> deleteAll(List<String> paths) async {
    if (paths.isEmpty) return;
    await _send(
      'POST',
      Uri.https('firestore.googleapis.com', '/v1/$_databasePath:commit'),
      body: {
        'writes': [
          for (final path in paths) {'delete': '$_databasePath/$path'},
        ],
      },
    );
  }

  String _relativePath(String name) {
    final prefix = '$_databasePath/';
    return name.startsWith(prefix) ? name.substring(prefix.length) : name;
  }

  /// Имена полей с символами кроме букв, цифр и `_` берутся в обратные кавычки.
  static String _fieldPath(String field) =>
      RegExp(r'^[A-Za-z_][A-Za-z_0-9]*$').hasMatch(field) ? field : '`${field.replaceAll('`', r'\`')}`';

  Future<Map<String, dynamic>?> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    bool allowNotFound = false,
  }) async {
    Future<http.Response> attempt(bool forceRefresh) async {
      final token = await _idToken(forceRefresh: forceRefresh);
      final request = http.Request(method, uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Content-Type'] = 'application/json';
      if (body != null) request.body = jsonEncode(body);
      return http.Response.fromStream(await _http.send(request));
    }

    var response = await attempt(false);
    // Токен мог истечь раньше, чем мы ожидали (например, после сна компьютера).
    if (response.statusCode == 401) response = await attempt(true);

    if (response.statusCode == 404 && allowNotFound) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FirestoreRestException(response.statusCode, response.body);
    }
    if (response.body.isEmpty) return const {};
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}

/// Перевод между обычным JSON и типизированными значениями Firestore REST API.
abstract final class FirestoreValueCodec {
  static Map<String, dynamic> encodeFields(Map<String, dynamic> data) =>
      {for (final e in data.entries) e.key: encode(e.value)};

  static Map<String, dynamic> encode(Object? value) => switch (value) {
        null => {'nullValue': null},
        bool b => {'booleanValue': b},
        // На вебе целые и дробные неразличимы; на Linux int и double — разные типы.
        int i => {'integerValue': '$i'},
        double d => {'doubleValue': d.isFinite ? d : 0},
        String s => {'stringValue': s},
        DateTime t => {'timestampValue': t.toUtc().toIso8601String()},
        List l => {
            'arrayValue': {'values': l.map(encode).toList()},
          },
        Map m => {
            'mapValue': {
              'fields': {for (final e in m.entries) '${e.key}': encode(e.value)},
            },
          },
        _ => throw ArgumentError('Unsupported Firestore value: ${value.runtimeType}'),
      };

  static Map<String, dynamic> decodeFields(Object? fields) {
    if (fields is! Map) return {};
    return {for (final e in fields.entries) '${e.key}': decode(e.value)};
  }

  static Object? decode(Object? value) {
    if (value is! Map) return null;
    if (value.containsKey('stringValue')) return value['stringValue'] as String;
    if (value.containsKey('integerValue')) return int.parse('${value['integerValue']}');
    if (value.containsKey('doubleValue')) return (value['doubleValue'] as num).toDouble();
    if (value.containsKey('booleanValue')) return value['booleanValue'] as bool;
    if (value.containsKey('timestampValue')) return DateTime.parse(value['timestampValue'] as String);
    if (value.containsKey('mapValue')) return decodeFields((value['mapValue'] as Map?)?['fields']);
    if (value.containsKey('arrayValue')) {
      final values = (value['arrayValue'] as Map?)?['values'] as List? ?? const [];
      return values.map(decode).toList();
    }
    if (value.containsKey('referenceValue')) return value['referenceValue'] as String;
    // nullValue, geoPointValue, bytesValue — в данных приложения не встречаются.
    return null;
  }
}
