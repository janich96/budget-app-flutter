/// Валюта бюджета. [prefix] — символ ставится перед суммой ($10), иначе после (10 ₽).
/// Положение символа зависит от валюты, а не от языка интерфейса.
enum AppCurrency {
  // Самые популярные — в начале списка.
  usd('USD', r'$', 'Доллар США', 'US dollar', prefix: true),
  rub('RUB', '₽', 'Российский рубль', 'Russian ruble'),
  eur('EUR', '€', 'Евро', 'Euro'),
  gbp('GBP', '£', 'Фунт стерлингов', 'British pound', prefix: true),
  cny('CNY', '¥', 'Китайский юань', 'Chinese yuan', prefix: true),
  // СНГ и соседи.
  kzt('KZT', '₸', 'Казахстанский тенге', 'Kazakhstani tenge'),
  uah('UAH', '₴', 'Украинская гривна', 'Ukrainian hryvnia'),
  byn('BYN', 'Br', 'Белорусский рубль', 'Belarusian ruble'),
  amd('AMD', '֏', 'Армянский драм', 'Armenian dram'),
  gel('GEL', '₾', 'Грузинский лари', 'Georgian lari'),
  azn('AZN', '₼', 'Азербайджанский манат', 'Azerbaijani manat'),
  uzs('UZS', 'сўм', 'Узбекский сум', 'Uzbek som'),
  kgs('KGS', 'сом', 'Киргизский сом', 'Kyrgyz som'),
  tjs('TJS', 'смн', 'Таджикский сомони', 'Tajik somoni'),
  mdl('MDL', 'L', 'Молдавский лей', 'Moldovan leu'),
  tmt('TMT', 'm', 'Туркменский манат', 'Turkmen manat'),
  try_('TRY', '₺', 'Турецкая лира', 'Turkish lira', prefix: true),
  // Европа.
  chf('CHF', 'CHF', 'Швейцарский франк', 'Swiss franc'),
  pln('PLN', 'zł', 'Польский злотый', 'Polish zloty'),
  czk('CZK', 'Kč', 'Чешская крона', 'Czech koruna'),
  huf('HUF', 'Ft', 'Венгерский форинт', 'Hungarian forint'),
  ron('RON', 'lei', 'Румынский лей', 'Romanian leu'),
  bgn('BGN', 'лв', 'Болгарский лев', 'Bulgarian lev'),
  rsd('RSD', 'дин', 'Сербский динар', 'Serbian dinar'),
  sek('SEK', 'kr', 'Шведская крона', 'Swedish krona'),
  nok('NOK', 'kr', 'Норвежская крона', 'Norwegian krone'),
  dkk('DKK', 'kr', 'Датская крона', 'Danish krone'),
  isk('ISK', 'kr', 'Исландская крона', 'Icelandic króna'),
  // Ближний Восток и Африка.
  ils('ILS', '₪', 'Израильский шекель', 'Israeli shekel', prefix: true),
  aed('AED', 'AED', 'Дирхам ОАЭ', 'UAE dirham'),
  sar('SAR', 'SAR', 'Саудовский риял', 'Saudi riyal'),
  egp('EGP', 'E£', 'Египетский фунт', 'Egyptian pound', prefix: true),
  zar('ZAR', 'R', 'Южноафриканский рэнд', 'South African rand', prefix: true),
  ngn('NGN', '₦', 'Нигерийская найра', 'Nigerian naira', prefix: true),
  // Азия и Океания.
  jpy('JPY', '¥', 'Японская иена', 'Japanese yen', prefix: true),
  krw('KRW', '₩', 'Южнокорейская вона', 'South Korean won', prefix: true),
  inr('INR', '₹', 'Индийская рупия', 'Indian rupee', prefix: true),
  thb('THB', '฿', 'Тайский бат', 'Thai baht', prefix: true),
  vnd('VND', '₫', 'Вьетнамский донг', 'Vietnamese dong'),
  idr('IDR', 'Rp', 'Индонезийская рупия', 'Indonesian rupiah', prefix: true),
  myr('MYR', 'RM', 'Малайзийский ринггит', 'Malaysian ringgit', prefix: true),
  php('PHP', '₱', 'Филиппинское песо', 'Philippine peso', prefix: true),
  sgd('SGD', r'S$', 'Сингапурский доллар', 'Singapore dollar', prefix: true),
  hkd('HKD', r'HK$', 'Гонконгский доллар', 'Hong Kong dollar', prefix: true),
  twd('TWD', r'NT$', 'Новый тайваньский доллар', 'New Taiwan dollar', prefix: true),
  aud('AUD', r'A$', 'Австралийский доллар', 'Australian dollar', prefix: true),
  nzd('NZD', r'NZ$', 'Новозеландский доллар', 'New Zealand dollar', prefix: true),
  // Америка.
  cad('CAD', r'C$', 'Канадский доллар', 'Canadian dollar', prefix: true),
  mxn('MXN', r'MX$', 'Мексиканское песо', 'Mexican peso', prefix: true),
  brl('BRL', r'R$', 'Бразильский реал', 'Brazilian real', prefix: true),
  ars('ARS', r'AR$', 'Аргентинское песо', 'Argentine peso', prefix: true);

  final String code;
  final String symbol;
  final String nameRu;
  final String nameEn;
  final bool prefix;

  const AppCurrency(this.code, this.symbol, this.nameRu, this.nameEn, {this.prefix = false});

  /// Валюта, пока пользователь не выбрал свою.
  static const defaultCurrency = AppCurrency.usd;

  static AppCurrency fromCode(String? code) {
    return AppCurrency.values.firstWhere(
      (c) => c.code == code,
      orElse: () => defaultCurrency,
    );
  }
}
