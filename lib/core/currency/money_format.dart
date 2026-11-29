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

  String money(double value, {int decimals = 0}) {
    return NumberFormat.currency(
      locale: Localizations.localeOf(this).languageCode,
      symbol: currencySymbol,
      decimalDigits: decimals,
    ).format(value);
  }
}
