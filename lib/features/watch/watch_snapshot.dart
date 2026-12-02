import '../../core/currency/app_currency.dart';
import '../../core/utils/money.dart';
import '../finance_tracker/domain/entities/budget_settings.dart';
import '../finance_tracker/domain/entities/finance_snapshot.dart';
import '../finance_tracker/domain/services/balance_calculator.dart';
import '../finance_tracker/domain/services/expense_log.dart';

/// Обмен данными между телефоном и часами (Wear OS и Apple Watch).
///
/// Телефон отправляет часам [WatchSnapshot] — всё, что нужно показать на часах,
/// уже посчитанное. Часы отправляют телефону [WatchExpense] — новую трату;
/// телефон записывает её в бюджет и подтверждает. Оба сообщения — JSON-строки
/// одного формата для Wear OS (Flutter) и watchOS (Swift, ios/BudgetWatch).
abstract final class WatchProtocol {
  static const version = 1;

  /// Префикс ID трат, записанных на часах.
  static const expenseIdPrefix = 'watch-';
}

/// Валюта: код, символ и его положение — часы форматируют суммы так же, как телефон.
class WatchCurrency {
  final String code;
  final String symbol;
  final bool prefix;

  const WatchCurrency({required this.code, required this.symbol, required this.prefix});

  factory WatchCurrency.of(AppCurrency currency) =>
      WatchCurrency(code: currency.code, symbol: currency.symbol, prefix: currency.prefix);

  Map<String, dynamic> toJson() => {'code': code, 'symbol': symbol, 'prefix': prefix};

  factory WatchCurrency.fromJson(Map<String, dynamic> json) => WatchCurrency(
        code: json['code'] as String? ?? 'USD',
        symbol: json['symbol'] as String? ?? r'$',
        prefix: json['prefix'] as bool? ?? true,
      );
}

/// Категория трат в идущем периоде.
class WatchCategory {
  final String id;
  final String name;

  /// Цвет в виде RRGGBB.
  final String color;
  final double limit;
  final double spent;

  const WatchCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.limit,
    required this.spent,
  });

  double get left => roundMoney(limit - spent);

  WatchCategory withSpent(double spent) => WatchCategory(id: id, name: name, color: color, limit: limit, spent: spent);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'color': color, 'limit': limit, 'spent': spent};

  factory WatchCategory.fromJson(Map<String, dynamic> json) => WatchCategory(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        color: json['color'] as String? ?? '2196F3',
        limit: (json['limit'] as num?)?.toDouble() ?? 0,
        spent: (json['spent'] as num?)?.toDouble() ?? 0,
      );
}

/// Копилка: баланс по закрытым периодам и ожидаемое поступление в конце идущего.
class WatchSavings {
  final String id;
  final String name;
  final String color;
  final double balance;
  final double target;
  final double pending;

  const WatchSavings({
    required this.id,
    required this.name,
    required this.color,
    required this.balance,
    required this.target,
    required this.pending,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'color': color, 'balance': balance, 'target': target, 'pending': pending};

  factory WatchSavings.fromJson(Map<String, dynamic> json) => WatchSavings(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        color: json['color'] as String? ?? '4CAF50',
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
        target: (json['target'] as num?)?.toDouble() ?? 0,
        pending: (json['pending'] as num?)?.toDouble() ?? 0,
      );
}

/// Всё, что показывают часы: идущий период, остаток по категориям, копилки.
class WatchSnapshot {
  final DateTime updatedAt;

  /// Язык интерфейса телефона (ru / en) — часы говорят на том же.
  final String locale;
  final WatchCurrency currency;
  final DateTime periodStart;
  final DateTime periodEnd;

  /// Сумма лимитов и трат идущего периода.
  final double limit;
  final double spent;

  /// Общий баланс (как на карточке «Сводки»).
  final double balance;
  final List<WatchCategory> categories;
  final List<WatchSavings> savings;

  /// ID трат с часов, уже записанных в идущий период: часы перестают
  /// учитывать их как «ожидающие отправки», даже если подтверждение ещё в пути.
  final Set<String> recordIds;

  const WatchSnapshot({
    required this.updatedAt,
    required this.locale,
    required this.currency,
    required this.periodStart,
    required this.periodEnd,
    required this.limit,
    required this.spent,
    required this.balance,
    required this.categories,
    required this.savings,
    this.recordIds = const {},
  });

  double get left => roundMoney(limit - spent);

  /// Собирает снимок из данных бюджета — те же расчёты, что на экране «Сводка».
  factory WatchSnapshot.fromFinance(
    FinanceSnapshot data, {
    required AppCurrency currency,
    required String locale,
    required DateTime now,
  }) {
    final period = data.budgetSettings.currentPeriod(now);
    final entry = entryForPeriod(data.weekEntries, period);

    return WatchSnapshot(
      updatedAt: now,
      locale: locale,
      currency: WatchCurrency.of(currency),
      periodStart: period.start,
      periodEnd: period.end,
      limit: entry != null ? BalanceCalculator.totalLimit(entry) : BalanceCalculator.allocatedLimits(data.expenseCategories),
      spent: entry != null ? BalanceCalculator.totalSpent(entry) : 0,
      balance: BalanceCalculator.totalBalance(
        data.accumulationCategories,
        data.weekEntries,
        data.accumulationOperations,
        asOf: now,
      ),
      categories: [
        for (final c in data.expenseCategories)
          WatchCategory(
            id: c.id,
            name: c.name,
            color: _hex(c.colorValue),
            limit: entry?.limitsSnapshot[c.id] ?? c.limit,
            spent: entry?.expenses[c.id] ?? 0,
          ),
      ],
      savings: [
        for (final a in data.accumulationCategories)
          WatchSavings(
            id: a.id,
            name: a.name,
            color: _hex(a.colorValue),
            balance: BalanceCalculator.accumulationBalance(a, data.weekEntries, data.accumulationOperations, asOf: now),
            target: a.targetAmount,
            pending: BalanceCalculator.pendingContribution(a, data.weekEntries, now),
          ),
      ],
      recordIds: {
        for (final r in entry?.records ?? const [])
          if (r.id.startsWith(WatchProtocol.expenseIdPrefix)) r.id,
      },
    );
  }

  /// Снимок с учётом трат, которые часы уже записали, но телефон ещё не подтвердил.
  WatchSnapshot withPending(Iterable<WatchExpense> pending) {
    final range = PeriodRange(periodStart, periodEnd);
    final extra = <String, int>{};
    for (final e in pending) {
      if (recordIds.contains(e.id) || !range.contains(e.date)) continue;
      extra[e.categoryId] = (extra[e.categoryId] ?? 0) + toCents(e.amount);
    }
    if (extra.isEmpty) return this;
    final total = extra.values.fold<int>(0, (a, b) => a + b);
    return WatchSnapshot(
      updatedAt: updatedAt,
      locale: locale,
      currency: currency,
      periodStart: periodStart,
      periodEnd: periodEnd,
      limit: limit,
      spent: fromCents(toCents(spent) + total),
      balance: balance,
      categories: [
        for (final c in categories)
          extra.containsKey(c.id) ? c.withSpent(fromCents(toCents(c.spent) + extra[c.id]!)) : c,
      ],
      savings: savings,
      recordIds: recordIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'v': WatchProtocol.version,
        'updatedAt': updatedAt.toIso8601String(),
        'locale': locale,
        'currency': currency.toJson(),
        'periodStart': _date(periodStart),
        'periodEnd': _date(periodEnd),
        'limit': limit,
        'spent': spent,
        'balance': balance,
        'categories': categories.map((c) => c.toJson()).toList(),
        'savings': savings.map((s) => s.toJson()).toList(),
        'recordIds': recordIds.toList()..sort(),
      };

  factory WatchSnapshot.fromJson(Map<String, dynamic> json) => WatchSnapshot(
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        locale: json['locale'] as String? ?? 'en',
        currency: WatchCurrency.fromJson(Map<String, dynamic>.from(json['currency'] as Map? ?? const {})),
        periodStart: dateOnly(DateTime.parse(json['periodStart'] as String)),
        periodEnd: dateOnly(DateTime.parse(json['periodEnd'] as String)),
        limit: (json['limit'] as num?)?.toDouble() ?? 0,
        spent: (json['spent'] as num?)?.toDouble() ?? 0,
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
        categories: [
          for (final c in json['categories'] as List? ?? const []) WatchCategory.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
        savings: [
          for (final s in json['savings'] as List? ?? const []) WatchSavings.fromJson(Map<String, dynamic>.from(s as Map)),
        ],
        recordIds: {for (final id in json['recordIds'] as List? ?? const []) '$id'},
      );

  /// Сравнение без времени создания — чтобы не пересылать часам одно и то же.
  String get contentKey {
    final json = toJson()..remove('updatedAt');
    return json.toString();
  }

  static String _hex(int argb) => (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Трата, записанная на часах.
class WatchExpense {
  final String id;
  final String categoryId;
  final double amount;

  /// Время траты на часах (в часовом поясе устройства).
  final DateTime date;
  final String? comment;

  const WatchExpense({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.comment,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'amount': amount,
        'date': date.toUtc().toIso8601String(),
        'comment': comment,
      };

  factory WatchExpense.fromJson(Map<String, dynamic> json) => WatchExpense(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        amount: (json['amount'] as num).toDouble(),
        // Часы присылают время в UTC; период определяется по местной дате.
        date: DateTime.parse(json['date'] as String).toLocal(),
        comment: json['comment'] as String?,
      );
}
