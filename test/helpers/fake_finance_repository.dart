import 'dart:async';

import 'package:budget_app/core/errors/failures.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_operation.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Репозиторий в памяти для тестов.
/// [snapshot] отдаётся при подписке; [failWrites] заставляет все записи завершаться ошибкой.
class FakeFinanceRepository implements IFinanceRepository {
  FinanceSnapshot snapshot;
  bool failWrites = false;
  int watchCalls = 0;

  FakeFinanceRepository([this.snapshot = FinanceSnapshot.empty]);

  Future<Either<Failure, Unit>> _write(void Function() apply) async {
    if (failWrites) return left(const ServerFailure('write failed'));
    apply();
    return right(unit);
  }

  @override
  Stream<FinanceSnapshot> watchFinanceSnapshot() {
    watchCalls++;
    return Stream.value(snapshot);
  }

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() async => right(snapshot.expenseCategories);

  @override
  Future<Either<Failure, List<AccumulationCategory>>> getAccumulationCategories() async =>
      right(snapshot.accumulationCategories);

  @override
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries() async => right(snapshot.weekEntries);

  @override
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations() async =>
      right(snapshot.accumulationOperations);

  @override
  Future<Either<Failure, Unit>> saveExpenseCategory(ExpenseCategory category) => _write(() => snapshot =
      snapshot.copyWith(expenseCategories: [...snapshot.expenseCategories.where((c) => c.id != category.id), category]));

  @override
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id) => _write(() => snapshot =
      snapshot.copyWith(expenseCategories: snapshot.expenseCategories.where((c) => c.id != id).toList()));

  @override
  Future<Either<Failure, Unit>> saveAccumulationCategory(AccumulationCategory category) =>
      _write(() => snapshot = snapshot.copyWith(
          accumulationCategories: [...snapshot.accumulationCategories.where((c) => c.id != category.id), category]));

  @override
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id) => _write(() => snapshot =
      snapshot.copyWith(accumulationCategories: snapshot.accumulationCategories.where((c) => c.id != id).toList()));

  @override
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry) => _write(() => snapshot =
      snapshot.copyWith(weekEntries: [...snapshot.weekEntries.where((e) => e.id != entry.id), entry]));

  @override
  Future<Either<Failure, Unit>> deleteWeekEntry(String id) =>
      _write(() => snapshot = snapshot.copyWith(weekEntries: snapshot.weekEntries.where((e) => e.id != id).toList()));

  @override
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation) =>
      _write(() => snapshot = snapshot.copyWith(accumulationOperations: [...snapshot.accumulationOperations, operation]));

  @override
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings) =>
      _write(() => snapshot = snapshot.copyWith(budgetSettings: settings));

  @override
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id) => _write(() => snapshot = snapshot.copyWith(
      accumulationOperations: snapshot.accumulationOperations.where((o) => o.id != id).toList()));
}
