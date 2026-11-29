import '../entities/expense_category.dart';
import '../entities/week_entry.dart';

/// Собирает недельную запись из введённых трат.
///
/// Для новой записи лимиты и привязки берутся из текущих настроек категорий.
/// При редактировании существующей записи сохраняются её исходные снимки:
/// изменение лимита или привязки категории после факта не должно
/// задним числом менять старые недели (и балансы копилок).
/// Траты по категориям, которые с тех пор удалили, тоже сохраняются.
WeekEntry buildWeekEntry({
  required String id,
  required DateTime startDate,
  required DateTime endDate,
  required List<ExpenseCategory> categories,
  required Map<String, double> spent,
  WeekEntry? original,
}) {
  final expenses = <String, double>{};
  final limits = <String, double>{};
  final links = <String, String>{};

  for (final category in categories) {
    expenses[category.id] = spent[category.id] ?? 0.0;

    final hadSnapshot = original != null && original.limitsSnapshot.containsKey(category.id);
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
    final removedIds = {...original.expenses.keys, ...original.limitsSnapshot.keys}
        .where((id) => !currentIds.contains(id));
    for (final removedId in removedIds) {
      if (original.expenses.containsKey(removedId)) expenses[removedId] = original.expenses[removedId]!;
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
  );
}
