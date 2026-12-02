import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../features/watch/watch_snapshot.dart';

/// Связь часов Wear OS с телефоном (android/app/src/wear/.../WearPhoneBridge.kt).
class WearBridge {
  static const _channel = MethodChannel('budget/watch');

  /// Новый снимок от телефона; null — телефон просит открыть приложение (не выполнен вход).
  ValueChanged<WatchSnapshot?>? onSnapshot;

  /// Телефон записал трату с этим ID.
  ValueChanged<String>? onExpenseAcked;

  WearBridge() {
    _channel.setMethodCallHandler((call) async {
      final args = call.arguments;
      switch (call.method) {
        case 'onSnapshot':
          onSnapshot?.call(_parseSnapshot(args is Map ? args['json'] : null));
        case 'onExpenseAcked':
          final id = args is Map ? args['id'] : null;
          if (id is String) onExpenseAcked?.call(id);
      }
    });
  }

  Future<WatchSnapshot?> snapshot() async => _parseSnapshot(await _invoke<String>('getSnapshot'));

  Future<List<WatchExpense>> pendingExpenses() async {
    final list = await _invoke<List<Object?>>('pendingExpenses') ?? const [];
    return [
      for (final json in list.whereType<String>())
        if (_tryParse(json) case final Map<String, dynamic> map) WatchExpense.fromJson(map),
    ];
  }

  /// true — трата сохранена в Data Layer и уйдёт телефону, как только он будет рядом.
  Future<bool> sendExpense(WatchExpense expense) async {
    try {
      await _channel.invokeMethod<void>('sendExpense', {'id': expense.id, 'json': jsonEncode(expense.toJson())});
      return true;
    } on PlatformException catch (e) {
      debugPrint('sendExpense failed: ${e.message}');
      return false;
    }
  }

  Future<int?> connectedPhones() => _invoke<int>('connectedNodes');

  Future<bool> isRound() async => await _invoke<bool>('isRound') ?? true;

  static WatchSnapshot? _parseSnapshot(Object? json) {
    if (json is! String || json.isEmpty) return null;
    final map = _tryParse(json);
    if (map == null) return null;
    try {
      return WatchSnapshot.fromJson(map);
    } catch (e) {
      debugPrint('Malformed snapshot: $e');
      return null;
    }
  }

  static Map<String, dynamic>? _tryParse(String json) {
    try {
      final value = jsonDecode(json);
      return value is Map<String, dynamic> ? value : null;
    } catch (_) {
      return null;
    }
  }

  static Future<T?> _invoke<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('Wear bridge: $method failed: ${e.message}');
      return null;
    }
  }
}
