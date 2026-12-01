import '../../../../core/utils/money.dart';
import '../entities/budget_settings.dart';
import '../entities/expense_category.dart';
import '../entities/expense_record.dart';
import '../entities/week_entry.dart';
import 'week_entry_builder.dart';

/// Период закрыт, когда наступил следующий день после его окончания.
/// Только тогда остаток лимитов и нераспределённый доход зачисляются в копилки.
bool isPeriodClosed(WeekEntry entry, DateTime now) => dateOnly(entry.endDate).isBefore(dateOnly(now));

/// Запись, которая точно покрывает этот период (сравниваются даты без времени).
WeekEntry? entryForPeriod(Iterable<WeekEntry> entries, PeriodRange range) {
  for (final entry in entries) {
    if (dateOnly(entry.startDate) == range.start && dateOnly(entry.endDate) == range.end) return entry;
  }
  return null;
}

/// Добавляет трату в запись её периода. Если записи за период ещё нет —
/// создаёт её со снимками текущих лимитов и дохода.
///
/// [entries] — все записи; [newEntryId] — ID для новой записи.
WeekEntry addExpenseRecordTo({
  required ExpenseRecord record,
  required List<WeekEntry> entries,
  required List<ExpenseCategory> categories,
  required BudgetSettings budget,
  required DateTime now,
  required String newEntryId,
}) {
  final range = budget.periodContaining(record.date);
  final existing = entryForPeriod(entries, range);
  final spent = {...?existing?.expenses};
  spent[record.categoryId] = fromCents(toCents(spent[record.categoryId] ?? 0) + toCents(record.amount));

  final entry = buildWeekEntry(
    id: existing?.id ?? newEntryId,
    startDate: existing?.startDate ?? range.start,
    endDate: existing?.endDate ?? range.end,
    categories: categories,
    spent: spent,
    budget: budget,
    original: existing,
    refreshSnapshots: existing == null || !isPeriodClosed(existing, now),
  );
  final records = [...entry.records.where((r) => r.id != record.id), record]..sort((a, b) => a.date.compareTo(b.date));
  return entry.copyWith(records: records);
}

/// Удаляет трату из записи и вычитает её сумму из итога категории
/// (итог не опускается ниже нуля, если его потом правили вручную).
WeekEntry removeExpenseRecord(WeekEntry entry, String recordId) {
  final record = entry.records.where((r) => r.id == recordId).firstOrNull;
  if (record == null) return entry;
  final left = toCents(entry.expenses[record.categoryId] ?? 0) - toCents(record.amount);
  return entry.copyWith(
    expenses: {...entry.expenses, record.categoryId: fromCents(left < 0 ? 0 : left)},
    records: entry.records.where((r) => r.id != recordId).toList(),
  );
}

/// Сумма отдельных трат категории в записи.
double recordsTotal(WeekEntry entry, String categoryId) =>
    fromCents(entry.records.where((r) => r.categoryId == categoryId).fold<int>(0, (sum, r) => sum + toCents(r.amount)));
