import 'accumulation_category.dart';
import 'accumulation_operation.dart';
import 'budget_settings.dart';
import 'expense_category.dart';
import 'week_entry.dart';

class FinanceSnapshot {
  final List<ExpenseCategory> expenseCategories;
  final List<AccumulationCategory> accumulationCategories;
  final List<WeekEntry> weekEntries;
  final List<AccumulationOperation> accumulationOperations;
  final BudgetSettings budgetSettings;

  const FinanceSnapshot({
    required this.expenseCategories,
    required this.accumulationCategories,
    required this.weekEntries,
    this.accumulationOperations = const [],
    this.budgetSettings = BudgetSettings.defaults,
  });

  FinanceSnapshot copyWith({
    List<ExpenseCategory>? expenseCategories,
    List<AccumulationCategory>? accumulationCategories,
    List<WeekEntry>? weekEntries,
    List<AccumulationOperation>? accumulationOperations,
    BudgetSettings? budgetSettings,
  }) {
    return FinanceSnapshot(
      expenseCategories: expenseCategories ?? this.expenseCategories,
      accumulationCategories: accumulationCategories ?? this.accumulationCategories,
      weekEntries: weekEntries ?? this.weekEntries,
      accumulationOperations: accumulationOperations ?? this.accumulationOperations,
      budgetSettings: budgetSettings ?? this.budgetSettings,
    );
  }

  static const empty = FinanceSnapshot(
    expenseCategories: [],
    accumulationCategories: [],
    weekEntries: [],
  );
}
