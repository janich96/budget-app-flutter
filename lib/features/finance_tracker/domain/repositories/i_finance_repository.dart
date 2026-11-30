import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/accumulation_category.dart';
import '../entities/accumulation_operation.dart';
import '../entities/budget_settings.dart';
import '../entities/finance_snapshot.dart';
import '../entities/expense_category.dart';
import '../entities/week_entry.dart';

/// Интерфейс репозитория с динамическими категориями
abstract interface class IFinanceRepository {
  
  // -- Категории трат --
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories();
  Future<Either<Failure, Unit>> saveExpenseCategory(ExpenseCategory category);
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id);

  // -- Категории накоплений --
  Future<Either<Failure, List<AccumulationCategory>>> getAccumulationCategories();
  Future<Either<Failure, Unit>> saveAccumulationCategory(AccumulationCategory category);
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id);

  // -- Записи за неделю --
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries();
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry);
  Future<Either<Failure, Unit>> deleteWeekEntry(String id);

  // -- Ручные операции с копилками --
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations();
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation);
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id);

  // -- Настройки бюджета (период, доход) --
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings);

  Stream<FinanceSnapshot> watchFinanceSnapshot();
}
