import 'package:budget_app/core/currency/app_currency.dart';
import 'package:budget_app/core/currency/money_format.dart';
import 'package:budget_app/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Пробелы-разделители у разных локалей разные (обычный, неразрывный, узкий) — сравниваем без них.
String norm(String s) => s.replaceAll(RegExp(r'[\s  ]'), ' ');

void main() {
  setUpAll(() => initializeDateFormatting());

  test('symbol position depends on the currency, not on the UI language', () {
    expect(norm(formatMoney(1500, AppCurrency.rub, 'ru')), '1 500 ₽');
    expect(norm(formatMoney(1500, AppCurrency.rub, 'en')), '1,500 ₽');
    expect(norm(formatMoney(1500, AppCurrency.usd, 'en')), r'$1,500');
    expect(norm(formatMoney(1500, AppCurrency.usd, 'ru')), r'$1 500');
    expect(norm(formatMoney(1500, AppCurrency.idr, 'en')), 'Rp 1,500');
  });

  test('zero is never shown with a minus', () {
    expect(norm(formatMoney(-0.0, AppCurrency.rub, 'ru')), '0 ₽');
    expect(norm(formatMoney(-0.0, AppCurrency.usd, 'en')), r'$0');
    expect(norm(formatMoney(-0.2, AppCurrency.rub, 'ru')), '0 ₽');
    expect(fromCents(-0).isNegative, isFalse);
  });

  test('negative amounts use a minus sign before the symbol', () {
    expect(norm(formatMoney(-300, AppCurrency.eur, 'ru')), '−300 €');
    expect(norm(formatMoney(-300, AppCurrency.usd, 'en')), r'−$300');
    expect(norm(formatMoney(-12.5, AppCurrency.rub, 'ru', decimals: 2)), '−12,50 ₽');
  });

  test('currency codes are unique', () {
    final codes = AppCurrency.values.map((c) => c.code).toList();
    expect(codes.toSet(), hasLength(codes.length));
    expect(AppCurrency.fromCode('GEL'), AppCurrency.gel);
    expect(AppCurrency.fromCode('???'), AppCurrency.rub);
  });
}
