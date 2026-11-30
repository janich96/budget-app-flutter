import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/accumulation_operation.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/repositories/i_finance_repository.dart';
import '../models/accumulation_category_model.dart';
import '../models/accumulation_operation_model.dart';
import '../models/expense_category_model.dart';
import '../models/week_entry_model.dart';

/// Локальная реализация репозитория (Демо-режим)
class LocalFinanceRepository implements IFinanceRepository {
  final SharedPreferences prefs;

  LocalFinanceRepository(this.prefs);

  static const _expensesKey = 'expense_categories_db';
  static const _accumulationsKey = 'accumulation_categories_db';
  static const _entriesKey = 'week_entries_db';
  static const _operationsKey = 'accumulation_operations_db';
  static const _budgetKey = 'budget_settings_db';

  // --- Helpers to read/write raw JSON from SharedPreferences ---
  List<Map<String, dynamic>> _readList(String key) {
    final strList = prefs.getStringList(key) ?? [];
    return strList
        .map((str) => jsonDecode(str) as Map<String, dynamic>)
        .toList();
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> items) async {
    final strList = items.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(key, strList);
  }

  // ================= EXPENSES =================

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() async {
    try {
      final jsonList = _readList(_expensesKey);
      final models =
          jsonList.map((json) => ExpenseCategoryModel.fromJson(json)).toList();
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(LocalStorageFailure('Failed to load expense categories: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveExpenseCategory(
      ExpenseCategory category) async {
    try {
      final jsonList = _readList(_expensesKey);
      final newModel = ExpenseCategoryModel.fromEntity(category);
      // Remove old if exists
      jsonList.removeWhere((json) => json['id'] == category.id);
      jsonList.add(newModel.toJson());
      await _writeList(_expensesKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to save expense category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id) async {
    try {
      final jsonList = _readList(_expensesKey);
      jsonList.removeWhere((json) => json['id'] == id);
      await _writeList(_expensesKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to delete expense category: $e'));
    }
  }

  // ================= ACCUMULATIONS =================

  @override
  Future<Either<Failure, List<AccumulationCategory>>>
      getAccumulationCategories() async {
    try {
      final jsonList = _readList(_accumulationsKey);
      final models = jsonList
          .map((json) => AccumulationCategoryModel.fromJson(json))
          .toList();
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(
          LocalStorageFailure('Failed to load accumulation categories: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveAccumulationCategory(
      AccumulationCategory category) async {
    try {
      final jsonList = _readList(_accumulationsKey);
      final newModel = AccumulationCategoryModel.fromEntity(category);
      jsonList.removeWhere((json) => json['id'] == category.id);
      jsonList.add(newModel.toJson());
      await _writeList(_accumulationsKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(
          LocalStorageFailure('Failed to save accumulation category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id) async {
    try {
      final jsonList = _readList(_accumulationsKey);
      jsonList.removeWhere((json) => json['id'] == id);
      await _writeList(_accumulationsKey, jsonList);

      final operations = _readList(_operationsKey);
      operations.removeWhere((json) => json['accumulationId'] == id);
      await _writeList(_operationsKey, operations);
      return right(unit);
    } catch (e) {
      return left(
          LocalStorageFailure('Failed to delete accumulation category: $e'));
    }
  }

  // ================= WEEK ENTRIES =================

  @override
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries() async {
    try {
      final jsonList = _readList(_entriesKey);
      final models =
          jsonList.map((json) => WeekEntryModel.fromJson(json)).toList();
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(LocalStorageFailure('Failed to load week entries: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry) async {
    try {
      final jsonList = _readList(_entriesKey);
      final newModel = WeekEntryModel.fromEntity(entry);
      // If we are updating an existing entry, remove it first
      jsonList.removeWhere((json) => json['id'] == entry.id);
      jsonList.add(newModel.toJson());
      await _writeList(_entriesKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to add week entry: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteWeekEntry(String id) async {
    try {
      final jsonList = _readList(_entriesKey);
      jsonList.removeWhere((json) => json['id'] == id);
      await _writeList(_entriesKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to delete week entry: $e'));
    }
  }

  // ================= ACCUMULATION OPERATIONS =================

  @override
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations() async {
    try {
      final jsonList = _readList(_operationsKey);
      return right(jsonList.map((json) => AccumulationOperationModel.fromJson(json).toEntity()).toList());
    } catch (e) {
      return left(LocalStorageFailure('Failed to load savings operations: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation) async {
    try {
      final jsonList = _readList(_operationsKey);
      jsonList.removeWhere((json) => json['id'] == operation.id);
      jsonList.add(AccumulationOperationModel.fromEntity(operation).toJson());
      await _writeList(_operationsKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to save savings operation: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id) async {
    try {
      final jsonList = _readList(_operationsKey);
      jsonList.removeWhere((json) => json['id'] == id);
      await _writeList(_operationsKey, jsonList);
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to delete savings operation: $e'));
    }
  }

  // ================= BUDGET SETTINGS =================

  BudgetSettings _readBudgetSettings() {
    final raw = prefs.getString(_budgetKey);
    if (raw == null) return BudgetSettings.defaults;
    try {
      return BudgetSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return BudgetSettings.defaults;
    }
  }

  @override
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings) async {
    try {
      await prefs.setString(_budgetKey, jsonEncode(settings.toJson()));
      return right(unit);
    } catch (e) {
      return left(LocalStorageFailure('Failed to save budget settings: $e'));
    }
  }

  @override
  Stream<FinanceSnapshot> watchFinanceSnapshot() async* {
    yield FinanceSnapshot(
      expenseCategories:
          (await getExpenseCategories()).getOrElse((_) => const []),
      accumulationCategories:
          (await getAccumulationCategories()).getOrElse((_) => const []),
      weekEntries: (await getAllWeekEntries()).getOrElse((_) => const []),
      accumulationOperations:
          (await getAccumulationOperations()).getOrElse((_) => const []),
      budgetSettings: _readBudgetSettings(),
    );
  }
}
