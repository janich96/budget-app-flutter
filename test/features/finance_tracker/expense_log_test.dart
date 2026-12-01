import 'package:budget_app/features/finance_tracker/data/models/week_entry_model.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_record.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/services/balance_calculator.dart';
import 'package:budget_app/features/finance_tracker/domain/services/expense_log.dart';
import 'package:budget_app/features/finance_tracker/domain/services/week_entry_builder.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_cubit.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_state_x.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_finance_repository.dart';

const food = ExpenseCategory(id: 'food', name: 'Продукты', limit: 5000, linkedAccumulationId: 'vacation');
const fun = ExpenseCategory(id: 'fun', name: 'Развлечения', limit: 2000);
const vacation = AccumulationCategory(id: 'vacation', name: 'Отпуск');

/// Недели с понедельника; 30 ноября 2026 — понедельник.
const budget = BudgetSettings();

ExpenseRecord record(String id, String categoryId, double amount, DateTime date) =>
    ExpenseRecord(id: id, categoryId: categoryId, amount: amount, date: date);

WeekEntry add(List<WeekEntry> entries, ExpenseRecord r, {List<ExpenseCategory> categories = const [food, fun]}) =>
    addExpenseRecordTo(
      record: r,
      entries: entries,
      categories: categories,
      budget: budget,
      now: DateTime(2026, 12, 2, 18),
      newEntryId: 'new',
    );

void main() {
  group('recording expenses', () {
    test('the first expense creates the period entry with current limits', () {
      final entry = add(const [], record('r1', 'food', 450, DateTime(2026, 12, 2, 9)));

      expect(entry.id, 'new');
      expect(entry.startDate, DateTime(2026, 11, 30));
      expect(entry.endDate, DateTime(2026, 12, 6));
      expect(entry.expenses, {'food': 450.0, 'fun': 0.0});
      expect(entry.limitsSnapshot, {'food': 5000.0, 'fun': 2000.0});
      expect(entry.linksSnapshot, {'food': 'vacation'});
      expect(entry.records.map((r) => r.id), ['r1']);
    });

    test('later expenses of the same period add up in one entry', () {
      final first = add(const [], record('r1', 'food', 450.10, DateTime(2026, 12, 2, 9)));
      final second = add([first], record('r2', 'food', 99.90, DateTime(2026, 12, 1, 20)));
      final third = add([second], record('r3', 'fun', 700, DateTime(2026, 12, 6, 23)));

      expect(third.id, 'new');
      expect(third.expenses, {'food': 550.0, 'fun': 700.0});
      // Траты отсортированы по дате.
      expect(third.records.map((r) => r.id), ['r2', 'r1', 'r3']);
    });

    test('an expense dated in another period goes to that period', () {
      final entry = add(const [], record('r1', 'food', 100, DateTime(2026, 11, 29, 12)));
      expect(entry.startDate, DateTime(2026, 11, 23));
      expect(entry.endDate, DateTime(2026, 11, 29));
    });

    test('deleting an expense subtracts it from the category total', () {
      final entry = add(
        [add(const [], record('r1', 'food', 450, DateTime(2026, 12, 2)))],
        record('r2', 'food', 50, DateTime(2026, 12, 2)),
      );
      final updated = removeExpenseRecord(entry, 'r1');
      expect(updated.expenses['food'], 50);
      expect(updated.records.map((r) => r.id), ['r2']);
    });

    test('deleting never makes a manually lowered total negative', () {
      final entry = add(const [], record('r1', 'food', 450, DateTime(2026, 12, 2)));
      final lowered = entry.copyWith(expenses: {...entry.expenses, 'food': 100});
      expect(removeExpenseRecord(lowered, 'r1').expenses['food'], 0);
    });
  });

  group('settlement at the end of the period', () {
    final entry = add(const [], record('r1', 'food', 1500, DateTime(2026, 12, 2)));

    test('the leftover of an open period is pending, not in the savings yet', () {
      final midPeriod = DateTime(2026, 12, 6, 23, 59);
      expect(BalanceCalculator.accumulationBalance(vacation, [entry], const [], asOf: midPeriod), 0);
      expect(BalanceCalculator.pendingContribution(vacation, [entry], midPeriod), 3500);
    });

    test('the leftover goes to the savings the day after the period ends', () {
      final nextDay = DateTime(2026, 12, 7);
      expect(BalanceCalculator.accumulationBalance(vacation, [entry], const [], asOf: nextDay), 3500);
      expect(BalanceCalculator.pendingContribution(vacation, [entry], nextDay), 0);
    });

    test('overspending of an open period is not deducted until it ends', () {
      final over = add(const [], record('r1', 'fun', 2600, DateTime(2026, 12, 2)));
      expect(BalanceCalculator.unlinkedOverspend([vacation], [over], asOf: DateTime(2026, 12, 3)), 0);
      expect(BalanceCalculator.unlinkedOverspend([vacation], [over], asOf: DateTime(2026, 12, 7)), 600);
    });
  });

  group('open period follows the settings', () {
    final entry = add(const [], record('r1', 'food', 1500, DateTime(2026, 12, 2)));

    test('refreshing takes current limits, links and income', () {
      const raised = ExpenseCategory(id: 'food', name: 'Продукты', limit: 6000);
      final refreshed = buildWeekEntry(
        id: entry.id,
        startDate: entry.startDate,
        endDate: entry.endDate,
        categories: const [raised, fun],
        spent: entry.expenses,
        budget: const BudgetSettings(income: 9000, remainderAccumulationId: 'vacation'),
        original: entry,
        refreshSnapshots: true,
      );
      expect(refreshed.limitsSnapshot['food'], 6000);
      expect(refreshed.linksSnapshot, isEmpty);
      expect(refreshed.incomeSnapshot, 9000);
      expect(refreshed.remainderLinkSnapshot, 'vacation');
      expect(refreshed.records, entry.records);
    });

    test('a deleted category without spending disappears, one with spending stays', () {
      final refreshed = buildWeekEntry(
        id: entry.id,
        startDate: entry.startDate,
        endDate: entry.endDate,
        categories: const [],
        spent: entry.expenses,
        original: entry,
        refreshSnapshots: true,
      );
      expect(refreshed.expenses, {'food': 1500.0});
      expect(refreshed.limitsSnapshot, {'food': 5000.0});
    });

    test('cubit updates the open period after a limit change but keeps closed ones', () async {
      final closed = buildWeekEntry(
        id: 'old',
        startDate: DateTime(2026, 11, 23),
        endDate: DateTime(2026, 11, 29),
        categories: const [food, fun],
        spent: const {'food': 4000},
      );
      final repo = FakeFinanceRepository(FinanceSnapshot(
        expenseCategories: const [food, fun],
        accumulationCategories: const [vacation],
        weekEntries: [closed],
      ));
      final cubit = FinanceCubit(repo, clock: () => DateTime(2026, 12, 2, 18));
      await pumpEventQueue();

      final added = await cubit.addExpense(categoryId: 'food', amount: 300, comment: '  хлеб ');
      expect(added?.comment, 'хлеб');
      await cubit.saveExpenseCategory(food.copyWith(limit: 7000));

      final entries = cubit.state.data!.weekEntries;
      final open = entries.firstWhere((e) => e.id != 'old');
      expect(open.limitsSnapshot['food'], 7000);
      expect(open.expenses['food'], 300);
      expect(entries.firstWhere((e) => e.id == 'old').limitsSnapshot['food'], 5000);
      // Хранилище получило те же данные.
      expect(repo.snapshot.weekEntries.firstWhere((e) => e.id == open.id).limitsSnapshot['food'], 7000);

      await cubit.deleteExpenseRecord(added!.id);
      expect(cubit.state.data!.weekEntries.firstWhere((e) => e.id == open.id).expenses['food'], 0);

      await cubit.close();
    });
  });

  test('records survive the JSON round trip as nested maps', () {
    final entry = add(const [], record('r1', 'food', 450.5, DateTime(2026, 12, 2, 9, 30)))
        .copyWith(records: [ExpenseRecord(id: 'r1', categoryId: 'food', amount: 450.5, date: DateTime(2026, 12, 2, 9, 30), comment: 'Кофе')]);
    final json = WeekEntryModel.fromEntity(entry).toJson();

    final records = json['records'] as List;
    expect(records.single, isA<Map<String, dynamic>>());
    expect(WeekEntryModel.fromJson(json).toEntity(), entry);
    // Старые записи без поля records читаются как раньше.
    expect(WeekEntryModel.fromJson(json..remove('records')).toEntity().records, isEmpty);
  });
}
