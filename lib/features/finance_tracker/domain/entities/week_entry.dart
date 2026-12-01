import 'package:freezed_annotation/freezed_annotation.dart';

import 'expense_record.dart';

part 'week_entry.freezed.dart';
part 'week_entry.g.dart';

/// Фактические траты за бюджетный период (исторически — за неделю)
@freezed
abstract class WeekEntry with _$WeekEntry {
  const factory WeekEntry({
    required String id,
    required DateTime startDate,
    required DateTime endDate,

    /// Мапа: (ID ExpenseCategory) -> Сумма фактических трат
    @Default({}) Map<String, double> expenses,

    /// Снимок лимитов на эту неделю: (ID ExpenseCategory) -> Сумма лимита,
    /// чтобы логика не ломалась при изменении лимитов в будущем
    @Default({}) Map<String, double> limitsSnapshot,

    /// Снимок привязок к накоплениям: (ID ExpenseCategory) -> ID AccumulationCategory
    @Default({}) Map<String, String> linksSnapshot,

    /// Снимок дохода за период; 0 — доход не был указан.
    @Default(0.0) double incomeSnapshot,

    /// Снимок копилки, куда уходит доход, не распределённый по лимитам.
    String? remainderLinkSnapshot,

    /// Отдельные траты периода в порядке добавления. Суммы по категориям
    /// в [expenses] их уже включают; итоги, введённые вручную, — без детализации.
    @Default([]) List<ExpenseRecord> records,
  }) = _WeekEntry;

  factory WeekEntry.fromJson(Map<String, dynamic> json) => _$WeekEntryFromJson(json);
}
