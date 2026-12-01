import '../entities/budget_settings.dart';
import '../entities/expense_category.dart';
import '../entities/week_entry.dart';

/// Собирает запись за период из сумм трат по категориям.
///
/// Для новой записи лимиты, привязки, доход и копилка для остатка берутся
/// из текущих настроек.
///
/// Существующая запись ([original]) ведёт себя по-разному:
/// * закрытый период ([refreshSnapshots] = false) сохраняет исходные снимки:
///   изменение лимита, привязки или дохода после факта не должно задним числом
///   менять старые периоды (и балансы копилок);
/// * идущий период ([refreshSnapshots] = true) берёт актуальные лимиты, привязки
///   и доход — пока период не закончился, он следует за настройками.
///
/// Траты по категориям, которые с тех пор удалили, сохраняются. В идущем периоде
/// удалённая категория без трат убирается целиком, вместе с лимитом.
/// Отдельные траты ([WeekEntry.records]) переносятся из [original] без изменений.
WeekEntry buildWeekEntry({
  required String id,
  required DateTime startDate,
  required DateTime endDate,
  required List<ExpenseCategory> categories,
  required Map<String, double> spent,
  BudgetSettings budget = BudgetSettings.defaults,
  WeekEntry? original,
  bool refreshSnapshots = false,
}) {
  final expenses = <String, double>{};
  final limits = <String, double>{};
  final links = <String, String>{};
  final keepSnapshots = original != null && !refreshSnapshots;

  for (final category in categories) {
    expenses[category.id] = spent[category.id] ?? 0.0;

    final hadSnapshot = keepSnapshots && original.limitsSnapshot.containsKey(category.id);
    if (hadSnapshot) {
      limits[category.id] = original.limitsSnapshot[category.id]!;
      final link = original.linksSnapshot[category.id];
      if (link != null) links[category.id] = link;
    } else {
      limits[category.id] = category.limit;
      final link = category.linkedAccumulationId;
      if (link != null) links[category.id] = link;
    }
  }

  if (original != null) {
    final currentIds = categories.map((c) => c.id).toSet();
    final removedIds =
        {...original.expenses.keys, ...original.limitsSnapshot.keys}.where((id) => !currentIds.contains(id));
    for (final removedId in removedIds) {
      final removedSpent = spent[removedId] ?? original.expenses[removedId];
      final hasRecords = original.records.any((r) => r.categoryId == removedId);
      if (refreshSnapshots && (removedSpent ?? 0) == 0 && !hasRecords) continue;

      if (removedSpent != null) expenses[removedId] = removedSpent;
      if (original.limitsSnapshot.containsKey(removedId)) limits[removedId] = original.limitsSnapshot[removedId]!;
      final link = original.linksSnapshot[removedId];
      if (link != null) links[removedId] = link;
    }
  }

  return WeekEntry(
    id: id,
    startDate: startDate,
    endDate: endDate,
    expenses: expenses,
    limitsSnapshot: limits,
    linksSnapshot: links,
    incomeSnapshot: keepSnapshots ? original.incomeSnapshot : budget.income,
    remainderLinkSnapshot: keepSnapshots ? original.remainderLinkSnapshot : budget.remainderAccumulationId,
    records: original?.records ?? const [],
  );
}
