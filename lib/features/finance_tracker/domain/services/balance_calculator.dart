import '../../../../core/utils/money.dart';
import '../entities/accumulation_category.dart';
import '../entities/accumulation_operation.dart';
import '../entities/expense_category.dart';
import '../entities/week_entry.dart';
import 'expense_log.dart';

/// Расчёт балансов копилок. Чистые функции без состояния — легко тестировать.
///
/// Баланс копилки = базовый баланс
///                + ручные операции (пополнения/списания)
///                + Σ (лимит − потрачено) по периодам для расходов, привязанных к копилке
///                + Σ (доход − Σ лимитов) по периодам, где копилка выбрана для остатка дохода.
/// Перерасход привязанного расхода уменьшает копилку, баланс может быть отрицательным.
/// Если лимиты больше дохода, разница тоже списывается с копилки для остатка:
/// так итог совпадает с реальностью «заработал − потратил».
///
/// Общий баланс = Σ балансов копилок − перерасход, которому некуда списаться.
///
/// Если передан [asOf], учитываются только закрытые периоды: остаток идущего
/// периода зачисляется в копилки, когда период закончится. Без [asOf] — все записи.
class BalanceCalculator {
  const BalanceCalculator._();

  static Iterable<WeekEntry> _settled(List<WeekEntry> entries, DateTime? asOf) =>
      asOf == null ? entries : entries.where((e) => isPeriodClosed(e, asOf));

  static double accumulationBalance(
    AccumulationCategory acc,
    List<WeekEntry> entries,
    List<AccumulationOperation> operations, {
    DateTime? asOf,
  }) {
    var cents = toCents(acc.currentBalance);

    for (final op in operations) {
      if (op.accumulationId == acc.id) cents += toCents(op.amount);
    }

    cents += toCents(_periodsContribution(acc, _settled(entries, asOf)));
    return fromCents(cents);
  }

  /// Сколько поступит в копилку (или спишется с неё), когда закончатся идущие периоды —
  /// если до конца периода больше ничего не потратить.
  static double pendingContribution(AccumulationCategory acc, List<WeekEntry> entries, DateTime asOf) =>
      _periodsContribution(acc, entries.where((e) => !isPeriodClosed(e, asOf)));

  static double _periodsContribution(AccumulationCategory acc, Iterable<WeekEntry> entries) {
    var cents = 0;
    for (final entry in entries) {
      for (final link in entry.linksSnapshot.entries) {
        if (link.value != acc.id) continue;
        final limit = entry.limitsSnapshot[link.key] ?? 0.0;
        final spent = entry.expenses[link.key] ?? 0.0;
        cents += toCents(limit) - toCents(spent);
      }
      if (entry.remainderLinkSnapshot == acc.id) {
        cents += toCents(unallocatedIncome(entry));
      }
    }

    return fromCents(cents);
  }

  /// Доход за период минус сумма лимитов. 0, если доход в записи не указан.
  /// Отрицательное значение — лимиты превышают доход.
  static double unallocatedIncome(WeekEntry entry) {
    if (entry.incomeSnapshot <= 0) return 0;
    final limits = entry.limitsSnapshot.values.fold<int>(0, (sum, v) => sum + toCents(v));
    return fromCents(toCents(entry.incomeSnapshot) - limits);
  }

  /// Перерасход (положительное число), которому некуда списаться:
  /// по расходам, не привязанным к существующей копилке, и превышение лимитов
  /// над доходом, если копилка для остатка не выбрана или удалена.
  static double unlinkedOverspend(
    List<AccumulationCategory> accumulations,
    List<WeekEntry> entries, {
    DateTime? asOf,
  }) {
    final accIds = accumulations.map((a) => a.id).toSet();
    var cents = 0;

    for (final entry in _settled(entries, asOf)) {
      for (final expense in entry.expenses.entries) {
        final linkedAccId = entry.linksSnapshot[expense.key];
        if (linkedAccId != null && accIds.contains(linkedAccId)) continue;

        final remainder = toCents(entry.limitsSnapshot[expense.key] ?? 0.0) - toCents(expense.value);
        if (remainder < 0) cents -= remainder;
      }

      final remainderAcc = entry.remainderLinkSnapshot;
      if (remainderAcc == null || !accIds.contains(remainderAcc)) {
        final unallocated = toCents(unallocatedIncome(entry));
        if (unallocated < 0) cents -= unallocated;
      }
    }

    return fromCents(cents);
  }

  static double totalBalance(
    List<AccumulationCategory> accumulations,
    List<WeekEntry> entries,
    List<AccumulationOperation> operations, {
    DateTime? asOf,
  }) {
    var cents = -toCents(unlinkedOverspend(accumulations, entries, asOf: asOf));
    for (final acc in accumulations) {
      cents += toCents(accumulationBalance(acc, entries, operations, asOf: asOf));
    }
    return fromCents(cents);
  }

  /// Сумма текущих лимитов категорий — сколько дохода уже распределено.
  static double allocatedLimits(List<ExpenseCategory> categories) =>
      fromCents(categories.fold<int>(0, (sum, c) => sum + toCents(c.limit)));

  static double totalSpent(WeekEntry entry) =>
      fromCents(entry.expenses.values.fold<int>(0, (sum, v) => sum + toCents(v)));

  static double totalLimit(WeekEntry entry) =>
      fromCents(entry.limitsSnapshot.values.fold<int>(0, (sum, v) => sum + toCents(v)));
}
