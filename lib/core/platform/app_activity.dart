import 'dart:async';

import 'package:flutter/widgets.dart';

/// Активно ли окно приложения — в фокусе и на экране.
///
/// На Linux Flutter сообщает `resumed`, когда окно в фокусе, `inactive` — когда
/// пользователь переключился в другое окно, и `hidden` — когда окно свёрнуто.
/// Активным считаем только `resumed`; до первого кадра состояние неизвестно —
/// считаем окно активным, чтобы данные загрузились сразу.
class AppActivity with WidgetsBindingObserver {
  final _changes = StreamController<bool>.broadcast();
  late bool _active = _isActive(WidgetsBinding.instance.lifecycleState);

  AppActivity() {
    WidgetsBinding.instance.addObserver(this);
  }

  bool get isActive => _active;

  /// Каждое изменение: true — окно стало активным, false — ушло в фон.
  Stream<bool> get changes => _changes.stream;

  static bool _isActive(AppLifecycleState? state) => state == null || state == AppLifecycleState.resumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = _isActive(state);
    if (active == _active) return;
    _active = active;
    _changes.add(active);
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changes.close();
  }
}
