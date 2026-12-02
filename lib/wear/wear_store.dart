import 'dart:math';

import 'package:flutter/foundation.dart';

import '../features/watch/watch_snapshot.dart';
import 'wear_bridge.dart';

/// Состояние приложения на часах: последний снимок от телефона и траты,
/// которые телефон ещё не подтвердил (они уже учтены в показанных суммах).
class WearStore extends ChangeNotifier {
  final WearBridge _bridge;
  final _random = Random();

  WatchSnapshot? _snapshot;
  List<WatchExpense> _pending = const [];
  bool _loaded = false;
  int? _connectedPhones;

  WearStore(this._bridge) {
    _bridge
      ..onSnapshot = _setSnapshot
      ..onExpenseAcked = (id) {
        _pending = _pending.where((e) => e.id != id).toList();
        notifyListeners();
      };
  }

  bool get loaded => _loaded;

  /// Снимок с учётом неподтверждённых трат; null — данных с телефона нет.
  WatchSnapshot? get snapshot => _snapshot?.withPending(_pending);

  List<WatchExpense> get pending => _pending;

  /// null — неизвестно (сервисы Google недоступны).
  int? get connectedPhones => _connectedPhones;

  Future<void> refresh() async {
    final results = await Future.wait([
      _bridge.snapshot(),
      _bridge.pendingExpenses(),
      _bridge.connectedPhones(),
    ]);
    _pending = results[1] as List<WatchExpense>;
    _connectedPhones = results[2] as int?;
    _loaded = true;
    _setSnapshot(results[0] as WatchSnapshot?);
  }

  void _setSnapshot(WatchSnapshot? snapshot) {
    _snapshot = snapshot;
    if (snapshot != null) {
      // Траты, которые телефон уже записал, больше не ждут подтверждения.
      _pending = _pending.where((e) => !snapshot.recordIds.contains(e.id)).toList();
    }
    notifyListeners();
  }

  Future<bool> addExpense({required String categoryId, required double amount}) async {
    final now = DateTime.now();
    final expense = WatchExpense(
      id: '${WatchProtocol.expenseIdPrefix}${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 30).toRadixString(36)}',
      categoryId: categoryId,
      amount: amount,
      date: now,
    );
    final sent = await _bridge.sendExpense(expense);
    if (sent) {
      _pending = [..._pending, expense];
      notifyListeners();
    }
    return sent;
  }
}
