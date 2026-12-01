import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'app_currency.dart';
import 'currency_cubit.dart';

/// Formats amounts in the currency selected in settings.
/// Must be called during build: it subscribes the widget to currency changes.
extension MoneyFormat on BuildContext {
  AppCurrency get currency => watch<CurrencyCubit>().state;

  String get currencySymbol => currency.symbol;

  String money(double value, {int decimals = 0}) =>
      formatMoney(value, currency, Localizations.localeOf(this).languageCode, decimals: decimals);
}

/// Сумма с символом валюты: «1 500 ₽», «$1,500», «−300 €».
/// Разделители разрядов — по языку интерфейса, положение символа — по валюте.
/// Ноль никогда не выводится как «−0».
String formatMoney(double value, AppCurrency currency, String locale, {int decimals = 0}) {
  final number = NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: decimals);
  final digits = number.format(value.abs());
  // После округления сумма может стать нулём (−0.004 → «0») — тогда без минуса.
  final isNegative = value < 0 && digits.replaceAll(RegExp(r'[^1-9]'), '').isNotEmpty;
  final sign = isNegative ? '−' : '';
  final symbol = currency.symbol;

  if (currency.prefix) {
    // Буквенные символы (CHF, Rp) отделяем пробелом, значки ($, ₹) — нет.
    final gap = RegExp(r'[A-Za-z]$').hasMatch(symbol) ? ' ' : '';
    return '$sign$symbol$gap$digits';
  }
  return '$sign$digits $symbol';
}
