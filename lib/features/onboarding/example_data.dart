import '../../core/l10n/app_localizations.dart';
import '../finance_tracker/domain/entities/accumulation_category.dart';
import '../finance_tracker/domain/entities/budget_settings.dart';
import '../finance_tracker/domain/entities/expense_category.dart';
import '../finance_tracker/domain/services/week_entry_builder.dart';
import '../finance_tracker/presentation/cubit/finance_cubit.dart';

/// Заполняет бюджет готовыми категориями и копилками.
/// [withHistory] — для демо-режима: ещё доход, месячный период и траты
/// за два прошедших месяца, чтобы сразу было видно, как всё работает.
Future<void> fillExampleBudget(
  FinanceCubit cubit,
  AppLanguage language, {
  required bool withHistory,
  DateTime? now,
}) async {
  final ru = language == AppLanguage.ru;
  final stamp = DateTime.now().microsecondsSinceEpoch;
  String id(String name) => 'ex_${name}_$stamp';

  final safety = AccumulationCategory(
    id: id('safety'),
    name: ru ? 'Подушка безопасности' : 'Emergency fund',
    currentBalance: 60000,
    targetAmount: 300000,
    colorValue: 0xFF19D3A2,
  );
  final vacation = AccumulationCategory(
    id: id('vacation'),
    name: ru ? 'Отпуск' : 'Vacation',
    currentBalance: 25000,
    targetAmount: 120000,
    colorValue: 0xFFFF9F43,
  );

  final categories = [
    ExpenseCategory(id: id('home'), name: ru ? 'Жильё и счета' : 'Home & bills', limit: 35000, colorValue: 0xFF7B61FF),
    ExpenseCategory(
      id: id('food'),
      name: ru ? 'Продукты' : 'Groceries',
      limit: 25000,
      linkedAccumulationId: safety.id,
      colorValue: 0xFF19D3A2,
    ),
    ExpenseCategory(
      id: id('transport'),
      name: ru ? 'Транспорт' : 'Transport',
      limit: 6000,
      linkedAccumulationId: safety.id,
      colorValue: 0xFF3D8BFF,
    ),
    ExpenseCategory(
      id: id('fun'),
      name: ru ? 'Кафе и развлечения' : 'Eating out & fun',
      limit: 10000,
      linkedAccumulationId: vacation.id,
      colorValue: 0xFFFF6B6B,
    ),
    ExpenseCategory(id: id('subs'), name: ru ? 'Подписки' : 'Subscriptions', limit: 2000, colorValue: 0xFFC86BFA),
  ];

  await cubit.saveAccumulationCategory(safety);
  await cubit.saveAccumulationCategory(vacation);
  for (final c in categories) {
    await cubit.saveExpenseCategory(c);
  }

  if (!withHistory) return;

  final settings = BudgetSettings(
    periodType: BudgetPeriodType.month,
    anchor: DateTime(2024, 1, 1),
    income: 90000,
    remainderAccumulationId: safety.id,
  );
  await cubit.saveBudgetSettings(settings);

  // Текущий месяц (траты по ходу) и прошлый: где-то уложились в лимит, где-то нет.
  final current = settings.currentPeriod(now ?? DateTime.now());
  final spentByPeriod = [
    (current, [35000.0, 14300.0, 3100.0, 6400.0, 1990.0]),
    (settings.previousPeriod(current), [35000.0, 21400.0, 5200.0, 12300.0, 1990.0]),
  ];
  for (final (index, (period, spent)) in spentByPeriod.indexed) {
    await cubit.addWeekEntry(buildWeekEntry(
      id: id('entry$index'),
      startDate: period.start,
      endDate: period.end,
      categories: categories,
      spent: {for (final (i, c) in categories.indexed) c.id: spent[i]},
      budget: settings,
    ));
  }
}
