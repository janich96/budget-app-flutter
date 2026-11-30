import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/services/balance_calculator.dart';
import 'package:budget_app/features/finance_tracker/domain/services/week_entry_builder.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_finance_repository.dart';
import 'finance_cubit_test.dart' show snapshotOf;

WeekEntry period({
  required Map<String, double> spent,
  required Map<String, double> limits,
  Map<String, String> links = const {},
  double income = 0,
  String? remainderTo,
}) {
  return WeekEntry(
    id: 'p1',
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2026, 12, 31),
    expenses: spent,
    limitsSnapshot: limits,
    linksSnapshot: links,
    incomeSnapshot: income,
    remainderLinkSnapshot: remainderTo,
  );
}

void main() {
  const safety = AccumulationCategory(id: 'safety', name: 'Подушка');

  group('unallocated income', () {
    test('is zero when income is not set', () {
      expect(BalanceCalculator.unallocatedIncome(period(spent: {}, limits: {'food': 500})), 0);
    });

    test('free part of income goes to the chosen savings', () {
      final entry = period(spent: {'food': 30000}, limits: {'food': 30000, 'fun': 20000}, income: 100000, remainderTo: 'safety');
      expect(BalanceCalculator.unallocatedIncome(entry), 50000);
      expect(BalanceCalculator.accumulationBalance(safety, [entry], const []), 50000);
    });

    test('total matches "earned minus spent" when everything is linked', () {
      // Доход 100 000, лимиты 120 000 (больше дохода), потрачено 110 000 → реально сэкономили −10 000.
      final entry = period(
        spent: {'food': 110000},
        limits: {'food': 120000},
        links: {'food': 'safety'},
        income: 100000,
        remainderTo: 'safety',
      );
      expect(BalanceCalculator.accumulationBalance(safety, [entry], const []), -10000);
      expect(BalanceCalculator.totalBalance([safety], [entry], const []), -10000);
    });

    test('over-allocation without a savings target counts as unlinked overspend', () {
      final entry = period(spent: {'food': 0}, limits: {'food': 120000}, income: 100000);
      expect(BalanceCalculator.unlinkedOverspend([safety], [entry]), 20000);
    });

    test('over-allocation into a deleted savings counts as unlinked overspend', () {
      final entry = period(spent: {'food': 0}, limits: {'food': 120000}, income: 100000, remainderTo: 'gone');
      expect(BalanceCalculator.unlinkedOverspend([safety], [entry]), 20000);
    });
  });

  group('entry builder', () {
    const food = ExpenseCategory(id: 'food', name: 'Еда', limit: 30000);
    const budget = BudgetSettings(income: 90000, remainderAccumulationId: 'safety');

    test('new entry snapshots income and remainder savings', () {
      final entry = buildWeekEntry(
        id: 'e1',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
        categories: const [food],
        spent: const {'food': 1000},
        budget: budget,
      );
      expect(entry.incomeSnapshot, 90000);
      expect(entry.remainderLinkSnapshot, 'safety');
    });

    test('editing keeps the original income even if settings changed', () {
      final original = period(spent: {'food': 1000}, limits: {'food': 30000});
      final edited = buildWeekEntry(
        id: original.id,
        startDate: original.startDate,
        endDate: original.endDate,
        categories: const [food],
        spent: const {'food': 2000},
        budget: budget,
        original: original,
      );
      expect(edited.incomeSnapshot, 0);
      expect(edited.remainderLinkSnapshot, isNull);
      expect(edited.expenses['food'], 2000);
    });
  });

  group('cubit', () {
    test('changing the period rescales limits and income to the new length', () async {
      final repo = FakeFinanceRepository(const FinanceSnapshot(
        expenseCategories: [
          ExpenseCategory(id: 'food', name: 'Еда', limit: 1000),
          ExpenseCategory(id: 'none', name: 'Без лимита'),
        ],
        accumulationCategories: [],
        weekEntries: [],
        budgetSettings: BudgetSettings(income: 7000),
      ));
      final cubit = FinanceCubit(repo);
      await pumpEventQueue();

      await cubit.changeBudgetPeriod(
        const BudgetSettings(periodType: BudgetPeriodType.twoWeeks, income: 7000),
        rescale: true,
      );

      final state = snapshotOf(cubit.state);
      expect(state.budgetSettings.periodType, BudgetPeriodType.twoWeeks);
      expect(state.budgetSettings.income, 14000);
      expect(state.expenseCategories.firstWhere((c) => c.id == 'food').limit, 2000);
      expect(state.expenseCategories.firstWhere((c) => c.id == 'none').limit, 0);
      expect(repo.snapshot.budgetSettings.income, 14000);
      await cubit.close();
    });

    test('changing the period without rescaling keeps amounts', () async {
      final repo = FakeFinanceRepository(const FinanceSnapshot(
        expenseCategories: [ExpenseCategory(id: 'food', name: 'Еда', limit: 1000)],
        accumulationCategories: [],
        weekEntries: [],
      ));
      final cubit = FinanceCubit(repo);
      await pumpEventQueue();

      await cubit.changeBudgetPeriod(const BudgetSettings(periodType: BudgetPeriodType.month), rescale: false);

      final state = snapshotOf(cubit.state);
      expect(state.budgetSettings.periodType, BudgetPeriodType.month);
      expect(state.expenseCategories.single.limit, 1000);
      await cubit.close();
    });

    test('deleting the remainder savings clears it from the settings', () async {
      final repo = FakeFinanceRepository(const FinanceSnapshot(
        expenseCategories: [],
        accumulationCategories: [safety],
        weekEntries: [],
        budgetSettings: BudgetSettings(income: 50000, remainderAccumulationId: 'safety'),
      ));
      final cubit = FinanceCubit(repo);
      await pumpEventQueue();

      await cubit.deleteAccumulationCategory('safety');

      final state = snapshotOf(cubit.state);
      expect(state.budgetSettings.remainderAccumulationId, isNull);
      expect(state.budgetSettings.income, 50000);
      await cubit.close();
    });
  });
}
