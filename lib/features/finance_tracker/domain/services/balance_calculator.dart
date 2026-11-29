import '../../../../core/utils/money.dart';
import '../entities/accumulation_category.dart';
import '../entities/accumulation_operation.dart';
import '../entities/week_entry.dart';

/// Расчёт балансов копилок. Чистые функции без состояния — легко тестировать.
///
/// Баланс копилки = базовый баланс
///                + ручные операции (пополнения/списания)
///                + Σ (лимит − потрачено) по неделям для расходов, привязанных к копилке.
/// Перерасход привязанного расхода уменьшает копилку, баланс может быть отрицательным.
///
/// Общий баланс = Σ балансов копилок − перерасход расходов без копилки.
class BalanceCalculator {
  const BalanceCalculator._();

  static double accumulationBalance(
    AccumulationCategory acc,
    List<WeekEntry> entries,
    List<AccumulationOperation> operations,
  ) {
    var cents = toCents(acc.currentBalance);

    for (final op in operations) {
      if (op.accumulationId == acc.id) cents += toCents(op.amount);
    }

    for (final entry in entries) {
      for (final link in entry.linksSnapshot.entries) {
        if (link.value != acc.id) continue;
        final limit = entry.limitsSnapshot[link.key] ?? 0.0;
        final spent = entry.expenses[link.key] ?? 0.0;
        cents += toCents(limit) - toCents(spent);
      }
    }

    return fromCents(cents);
  }

  /// Перерасход (положительное число) по расходам, которые на момент записи
  /// не были привязаны к существующей копилке. Расходы, привязанные к удалённой
  /// копилке, тоже попадают сюда, чтобы перерасход не терялся.
  static double unlinkedOverspend(
    List<AccumulationCategory> accumulations,
    List<WeekEntry> entries,
  ) {
    final accIds = accumulations.map((a) => a.id).toSet();
    var cents = 0;

    for (final entry in entries) {
      for (final expense in entry.expenses.entries) {
        final linkedAccId = entry.linksSnapshot[expense.key];
        if (linkedAccId != null && accIds.contains(linkedAccId)) continue;

        final remainder = toCents(entry.limitsSnapshot[expense.key] ?? 0.0) - toCents(expense.value);
        if (remainder < 0) cents -= remainder;
      }
    }

    return fromCents(cents);
  }

  static double totalBalance(
    List<AccumulationCategory> accumulations,
    List<WeekEntry> entries,
    List<AccumulationOperation> operations,
  ) {
    var cents = -toCents(unlinkedOverspend(accumulations, entries));
    for (final acc in accumulations) {
      cents += toCents(accumulationBalance(acc, entries, operations));
    }
    return fromCents(cents);
  }
}
