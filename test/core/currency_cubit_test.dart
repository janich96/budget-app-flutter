import 'dart:async';

import 'package:budget_app/core/currency/app_currency.dart';
import 'package:budget_app/core/currency/currency_cubit.dart';
import 'package:budget_app/core/currency/currency_settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCurrencyStore implements CurrencySettingsStore {
  String? code;
  final saved = <String>[];
  FakeCurrencyStore([this.code]);

  @override
  Future<String?> load() async => code;

  @override
  Future<void> save(String code) async {
    this.code = code;
    saved.add(code);
  }
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('defaults to US dollar and persists the choice locally', () async {
    final cubit = CurrencyCubit(prefs);
    expect(cubit.state, AppCurrency.usd);

    await cubit.setCurrency(AppCurrency.eur);
    expect(CurrencyCubit(prefs).state, AppCurrency.eur);
  });

  test('applies the currency saved in the account on sign-in', () async {
    final store = FakeCurrencyStore('USD');
    final session = StreamController<String?>();
    final cubit = CurrencyCubit(prefs, remote: store, sessionChanges: session.stream);

    session.add('user-1');
    await pumpEventQueue();

    expect(cubit.state, AppCurrency.usd);
    expect(prefs.getString('app_currency'), 'USD');
    await cubit.close();
    await session.close();
  });

  test('uploads the local currency if the account has none', () async {
    await prefs.setString('app_currency', 'KZT');
    final store = FakeCurrencyStore();
    final session = StreamController<String?>();
    final cubit = CurrencyCubit(prefs, remote: store, sessionChanges: session.stream);

    session.add('user-1');
    await pumpEventQueue();

    expect(store.saved, ['KZT']);
    expect(cubit.state, AppCurrency.kzt);
    await cubit.close();
    await session.close();
  });

  test('saves to the account only while signed in', () async {
    final store = FakeCurrencyStore('RUB');
    final session = StreamController<String?>();
    final cubit = CurrencyCubit(prefs, remote: store, sessionChanges: session.stream);

    session.add(null);
    await pumpEventQueue();
    await cubit.setCurrency(AppCurrency.gel);
    expect(store.saved, isEmpty);

    session.add('user-1');
    await pumpEventQueue();
    await cubit.setCurrency(AppCurrency.amd);
    expect(store.saved, ['AMD']);

    await cubit.close();
    await session.close();
  });
}
