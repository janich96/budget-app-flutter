import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../features/watch/watch_snapshot.dart';

/// Виджет «Осталось» на главном экране Android (android/app/src/phone/.../BudgetWidget.kt).
///
/// Показывает тот же снимок бюджета, что получают часы: остаток периода, сколько
/// потрачено и кнопку записи траты. Приложение присылает снимок при каждом
/// изменении бюджета, валюты или языка (PhoneWatchSync).
abstract final class HomeScreenWidget {
  static const _channel = MethodChannel('budget/home_widget');

  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// null — вход не выполнен: виджет попросит открыть приложение.
  static Future<void> update(WatchSnapshot? snapshot) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('update', {
        'json': snapshot == null ? null : jsonEncode(snapshot.toJson()),
      });
    } on MissingPluginException {
      // Сборка для часов: виджета там нет.
    } on PlatformException catch (e) {
      debugPrint('Home screen widget: ${e.message}');
    }
  }
}
