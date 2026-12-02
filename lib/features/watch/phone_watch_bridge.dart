import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'watch_snapshot.dart';

/// Трата с часов, ожидающая записи на телефоне. [key] — её адрес в канале связи
/// (DataItem на Android, ID в очереди на iOS); по нему телефон подтверждает запись.
class IncomingWatchExpense {
  final String key;
  final WatchExpense expense;

  const IncomingWatchExpense(this.key, this.expense);
}

/// Связь телефона с часами через нативный код: Wearable Data Layer на Android
/// (android/app/src/phone) и WatchConnectivity на iOS (ios/Runner/WatchBridge.swift).
class PhoneWatchBridge {
  static const _channel = MethodChannel('budget/watch');

  /// Часы есть только у телефонов: Wear OS — у Android, Apple Watch — у iPhone.
  static bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  final _incoming = StreamController<IncomingWatchExpense>.broadcast();

  PhoneWatchBridge() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onExpense') {
        final parsed = _parse(call.arguments);
        if (parsed != null) _incoming.add(parsed);
      }
    });
  }

  /// Траты, пришедшие с часов, пока приложение открыто.
  Stream<IncomingWatchExpense> get incoming => _incoming.stream;

  Future<void> publishSnapshot(WatchSnapshot snapshot) =>
      _invoke('publishSnapshot', {'json': jsonEncode(snapshot.toJson())});

  /// Часы покажут «Откройте приложение на телефоне» — например, после выхода из аккаунта.
  Future<void> clearSnapshot() => _invoke('clearSnapshot');

  /// Траты, накопившиеся, пока приложение было закрыто.
  Future<List<IncomingWatchExpense>> pendingExpenses() async {
    final result = await _invoke<List<Object?>>('pendingExpenses');
    return (result ?? const []).map(_parse).whereType<IncomingWatchExpense>().toList();
  }

  Future<void> ackExpense(String key) => _invoke('ackExpense', {'key': key});

  void dispose() {
    _channel.setMethodCallHandler(null);
    _incoming.close();
  }

  static IncomingWatchExpense? _parse(Object? raw) {
    if (raw is! Map) return null;
    final key = raw['key'];
    final json = raw['json'];
    if (key is! String || json is! String) return null;
    try {
      return IncomingWatchExpense(key, WatchExpense.fromJson(jsonDecode(json) as Map<String, dynamic>));
    } catch (e) {
      debugPrint('Malformed expense from watch: $e');
      return null;
    }
  }

  /// Нет часов, нет сервисов Google Play или приложение собрано без моста —
  /// всё это не ошибка для телефона: просто работаем без часов.
  static Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('Watch bridge: $method failed: ${e.message}');
      return null;
    }
  }
}
