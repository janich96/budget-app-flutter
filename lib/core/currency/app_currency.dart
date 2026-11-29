enum AppCurrency {
  rub('RUB', '₽'),
  usd('USD', r'$'),
  eur('EUR', '€'),
  gbp('GBP', '£'),
  cny('CNY', '¥'),
  kzt('KZT', '₸'),
  uah('UAH', '₴'),
  byn('BYN', 'Br'),
  amd('AMD', '֏'),
  gel('GEL', '₾'),
  try_('TRY', '₺');

  final String code;
  final String symbol;

  const AppCurrency(this.code, this.symbol);

  static AppCurrency fromCode(String? code) {
    return AppCurrency.values.firstWhere(
      (c) => c.code == code,
      orElse: () => AppCurrency.rub,
    );
  }
}
