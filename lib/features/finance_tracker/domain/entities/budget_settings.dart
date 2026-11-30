/// Тип бюджетного периода.
enum BudgetPeriodType { week, twoWeeks, month, days }

/// Диапазон дат периода; обе границы включительно, без времени.
class PeriodRange {
  final DateTime start;
  final DateTime end;

  const PeriodRange(this.start, this.end);

  int get lengthInDays => daysBetween(start, end) + 1;

  bool contains(DateTime date) {
    final d = dateOnly(date);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  @override
  bool operator ==(Object other) => other is PeriodRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PeriodRange($start – $end)';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Количество календарных дней между датами (без влияния перехода на летнее время).
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Настройки бюджета пользователя: период, доход за период и копилка,
/// куда уходит нераспределённая часть дохода.
class BudgetSettings {
  final BudgetPeriodType periodType;

  /// Опорная дата — начало одного из периодов.
  /// Неделя: задаёт день недели начала. 2 недели и N дней: от неё отсчитываются периоды.
  /// Месяц: её число (1–28) — день начала периода, например день зарплаты.
  final DateTime? _anchor;

  /// Длина периода для [BudgetPeriodType.days].
  final int customDays;

  /// Доход за один период; 0 — доход не указан.
  final double income;

  /// Копилка, куда уходит доход, не распределённый по лимитам категорий.
  final String? remainderAccumulationId;

  const BudgetSettings({
    this.periodType = BudgetPeriodType.week,
    DateTime? anchor,
    this.customDays = 10,
    this.income = 0,
    this.remainderAccumulationId,
  }) : _anchor = anchor;

  /// По умолчанию — недели с понедельника, как было до появления настроек.
  static const defaults = BudgetSettings();

  /// 1 января 2024 — понедельник.
  static final DateTime _defaultAnchor = DateTime(2024, 1, 1);

  DateTime get anchor => dateOnly(_anchor ?? _defaultAnchor);

  /// День месяца, с которого начинается месячный период.
  int get monthStartDay => anchor.day.clamp(1, 28);

  bool get hasIncome => income > 0;

  /// Средняя длина периода в днях — для пересчёта лимитов при смене периода.
  double get averageLengthDays => switch (periodType) {
        BudgetPeriodType.week => 7,
        BudgetPeriodType.twoWeeks => 14,
        BudgetPeriodType.month => 365.2425 / 12,
        BudgetPeriodType.days => customDays.toDouble(),
      };

  PeriodRange periodContaining(DateTime date) {
    final d = dateOnly(date);
    switch (periodType) {
      case BudgetPeriodType.week:
        final offset = (d.weekday - anchor.weekday) % 7;
        final start = DateTime(d.year, d.month, d.day - offset);
        return PeriodRange(start, DateTime(start.year, start.month, start.day + 6));
      case BudgetPeriodType.twoWeeks:
        return _fixedLength(d, 14);
      case BudgetPeriodType.days:
        return _fixedLength(d, customDays < 1 ? 1 : customDays);
      case BudgetPeriodType.month:
        final startDay = monthStartDay;
        final start = d.day >= startDay ? DateTime(d.year, d.month, startDay) : DateTime(d.year, d.month - 1, startDay);
        return PeriodRange(start, DateTime(start.year, start.month + 1, startDay - 1));
    }
  }

  PeriodRange _fixedLength(DateTime d, int length) {
    final index = (daysBetween(anchor, d) / length).floor();
    final start = DateTime(anchor.year, anchor.month, anchor.day + index * length);
    return PeriodRange(start, DateTime(start.year, start.month, start.day + length - 1));
  }

  PeriodRange currentPeriod(DateTime now) => periodContaining(now);

  PeriodRange nextPeriod(PeriodRange range) =>
      periodContaining(DateTime(range.end.year, range.end.month, range.end.day + 1));

  PeriodRange previousPeriod(PeriodRange range) =>
      periodContaining(DateTime(range.start.year, range.start.month, range.start.day - 1));

  BudgetSettings copyWith({
    BudgetPeriodType? periodType,
    DateTime? anchor,
    int? customDays,
    double? income,
    String? remainderAccumulationId,
    bool clearRemainderAccumulation = false,
  }) {
    return BudgetSettings(
      periodType: periodType ?? this.periodType,
      anchor: anchor ?? _anchor,
      customDays: customDays ?? this.customDays,
      income: income ?? this.income,
      remainderAccumulationId:
          clearRemainderAccumulation ? null : (remainderAccumulationId ?? this.remainderAccumulationId),
    );
  }

  Map<String, dynamic> toJson() => {
        'periodType': periodType.name,
        'anchor': _isoDate(anchor),
        'customDays': customDays,
        'income': income,
        'remainderAccumulationId': remainderAccumulationId,
      };

  factory BudgetSettings.fromJson(Map<String, dynamic> json) {
    final type = BudgetPeriodType.values.where((t) => t.name == json['periodType']).firstOrNull;
    final anchor = json['anchor'] is String ? DateTime.tryParse(json['anchor'] as String) : null;
    final days = json['customDays'];
    final income = json['income'];
    final remainder = json['remainderAccumulationId'];
    return BudgetSettings(
      periodType: type ?? BudgetPeriodType.week,
      anchor: anchor,
      customDays: days is num && days >= 1 ? days.toInt() : 10,
      income: income is num && income >= 0 ? income.toDouble() : 0,
      remainderAccumulationId: remainder is String ? remainder : null,
    );
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is BudgetSettings &&
      other.periodType == periodType &&
      other.anchor == anchor &&
      other.customDays == customDays &&
      other.income == income &&
      other.remainderAccumulationId == remainderAccumulationId;

  @override
  int get hashCode => Object.hash(periodType, anchor, customDays, income, remainderAccumulationId);
}
