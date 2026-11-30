import 'dart:async';

import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_cubit.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_finance_repository.dart';

const vacation = AccumulationCategory(id: 'vacation', name: 'Отпуск');

FinanceSnapshot snapshotOf(FinanceState state) => state.maybeWhen(
      loaded: (expenses, accumulations, entries, operations, budget) => FinanceSnapshot(
        expenseCategories: expenses,
        accumulationCategories: accumulations,
        weekEntries: entries,
        accumulationOperations: operations,
        budgetSettings: budget,
      ),
      orElse: () => throw StateError('Expected loaded state, got $state'),
    );

void main() {
  test('re-subscribes to data on every session change', () async {
    final repo = FakeFinanceRepository();
    final session = StreamController<String?>();
    final cubit = FinanceCubit(repo, sessionChanges: session.stream);

    session.add(null);
    await pumpEventQueue();
    expect(repo.watchCalls, 1);

    // Вход в аккаунт — данные должны прийти из нового хранилища
    repo.snapshot = const FinanceSnapshot(
      expenseCategories: [],
      accumulationCategories: [vacation],
      weekEntries: [],
    );
    session.add('user-1');
    await pumpEventQueue();
    expect(repo.watchCalls, 2);
    expect(snapshotOf(cubit.state).accumulationCategories, [vacation]);

    // Повтор того же пользователя не вызывает лишней переподписки
    session.add('user-1');
    await pumpEventQueue();
    expect(repo.watchCalls, 2);

    await cubit.close();
    await session.close();
  });

  test('write failure keeps loaded data and reports the error separately', () async {
    final repo = FakeFinanceRepository(const FinanceSnapshot(
      expenseCategories: [],
      accumulationCategories: [vacation],
      weekEntries: [],
    ));
    final cubit = FinanceCubit(repo);
    await pumpEventQueue();

    final errors = <String>[];
    final sub = cubit.errors.listen(errors.add);

    repo.failWrites = true;
    await cubit.saveExpenseCategory(const ExpenseCategory(id: 'food', name: 'Еда'));
    await pumpEventQueue();

    expect(errors, ['write failed']);
    expect(snapshotOf(cubit.state).accumulationCategories, [vacation]);
    expect(snapshotOf(cubit.state).expenseCategories, isEmpty);

    await sub.cancel();
    await cubit.close();
  });

  test('manual operations are stored as separate records and can be undone', () async {
    final repo = FakeFinanceRepository(const FinanceSnapshot(
      expenseCategories: [],
      accumulationCategories: [vacation],
      weekEntries: [],
    ));
    var now = DateTime(2026, 3, 1, 12);
    final cubit = FinanceCubit(repo, clock: () => now);
    await pumpEventQueue();

    await cubit.addAccumulationOperation(vacation, 1500, comment: '  премия  ');
    now = now.add(const Duration(seconds: 1));
    await cubit.addAccumulationOperation(vacation, -400, comment: '');

    final operations = snapshotOf(cubit.state).accumulationOperations;
    expect(operations.map((o) => o.amount), [1500, -400]);
    expect(operations.first.comment, 'премия');
    expect(operations.last.comment, isNull);
    expect(repo.snapshot.accumulationOperations, hasLength(2));
    // Базовый баланс копилки не меняется
    expect(snapshotOf(cubit.state).accumulationCategories.single.currentBalance, 0);

    await cubit.deleteAccumulationOperation(operations.first.id);
    expect(snapshotOf(cubit.state).accumulationOperations.map((o) => o.amount), [-400]);

    await cubit.close();
  });
}
