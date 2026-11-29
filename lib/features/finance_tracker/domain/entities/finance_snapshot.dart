import 'accumulation_category.dart';
import 'accumulation_operation.dart';
import 'expense_category.dart';
import 'week_entry.dart';

class FinanceSnapshot {
  final List<ExpenseCategory> expenseCategories;
  final List<AccumulationCategory> accumulationCategories;
  final List<WeekEntry> weekEntries;
  final List<AccumulationOperation> accumulationOperations;

  const FinanceSnapshot({
    required this.expenseCategories,
    required this.accumulationCategories,
    required this.weekEntries,
    this.accumulationOperations = const [],
  });

  FinanceSnapshot copyWith({
    List<ExpenseCategory>? expenseCategories,
    List<AccumulationCategory>? accumulationCategories,
    List<WeekEntry>? weekEntries,
    List<AccumulationOperation>? accumulationOperations,
  }) {
    return FinanceSnapshot(
      expenseCategories: expenseCategories ?? this.expenseCategories,
      accumulationCategories: accumulationCategories ?? this.accumulationCategories,
      weekEntries: weekEntries ?? this.weekEntries,
      accumulationOperations: accumulationOperations ?? this.accumulationOperations,
    );
  }

  static const empty = FinanceSnapshot(
    expenseCategories: [],
    accumulationCategories: [],
    weekEntries: [],
  );
}
