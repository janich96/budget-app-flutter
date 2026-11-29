import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_currency.dart';
import 'currency_settings_store.dart';

/// Выбранная валюта. Локально кэшируется в SharedPreferences (этого достаточно
/// для демо-режима), а у авторизованного пользователя синхронизируется с аккаунтом,
/// чтобы на всех устройствах была одна и та же валюта.
class CurrencyCubit extends Cubit<AppCurrency> {
  static const _prefKey = 'app_currency';
  final SharedPreferences _prefs;
  final CurrencySettingsStore? _remote;
  StreamSubscription<String?>? _sessionSubscription;
  String? _userId;

  /// [sessionChanges] — поток ID текущего пользователя (null — не авторизован).
  CurrencyCubit(
    this._prefs, {
    CurrencySettingsStore? remote,
    Stream<String?>? sessionChanges,
  })  : _remote = remote,
        super(AppCurrency.fromCode(_prefs.getString(_prefKey))) {
    _sessionSubscription = sessionChanges?.distinct().listen(_onSessionChanged);
  }

  Future<void> setCurrency(AppCurrency currency) async {
    await _applyLocally(currency);
    if (_userId != null) await _saveRemote(currency);
  }

  Future<void> _onSessionChanged(String? userId) async {
    _userId = userId;
    final remote = _remote;
    if (userId == null || remote == null) return;

    try {
      final code = await remote.load();
      if (isClosed || _userId != userId) return;
      if (code == null) {
        // В аккаунте валюта ещё не выбрана — сохраняем текущую локальную.
        await _saveRemote(state);
      } else {
        await _applyLocally(AppCurrency.fromCode(code));
      }
    } catch (e) {
      // Нет сети или доступа — остаёмся на локальной валюте.
      debugPrint('Failed to load currency from account: $e');
    }
  }

  Future<void> _applyLocally(AppCurrency currency) async {
    await _prefs.setString(_prefKey, currency.code);
    if (!isClosed) emit(currency);
  }

  Future<void> _saveRemote(AppCurrency currency) async {
    try {
      await _remote?.save(currency.code);
    } catch (e) {
      debugPrint('Failed to save currency to account: $e');
    }
  }

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    return super.close();
  }
}
