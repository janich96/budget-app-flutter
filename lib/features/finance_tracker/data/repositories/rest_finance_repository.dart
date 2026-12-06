import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/cloud/firestore_rest_client.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/accumulation_operation.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/repositories/i_finance_repository.dart';
import '../models/accumulation_category_model.dart';
import '../models/accumulation_operation_model.dart';
import '../models/expense_category_model.dart';
import '../models/week_entry_model.dart';

/// Данные пользователя в Firestore через REST API — для Linux, где нет FlutterFire.
///
/// Структура та же, что у [FirebaseFinanceRepository]: `users/{uid}` и его подколлекции,
/// поэтому данные общие со всеми остальными версиями приложения.
/// REST API не умеет присылать изменения, поэтому [watchFinanceSnapshot] опрашивает
/// базу раз в [pollInterval], пока окно в фокусе, сразу после каждой записи и сразу
/// при возвращении в окно. Пока окно свёрнуто или без фокуса, база не опрашивается.
///
/// Каждый опрос читает все документы пользователя, а на бесплатном тарифе Firebase
/// (Spark) — 50 000 чтений в сутки на весь проект.
class RestFinanceRepository implements IFinanceRepository {
  final FirestoreRestClient _client;
  final String? Function() _uid;
  final Duration pollInterval;

  /// Активно ли окно сейчас и когда это меняется (см. AppActivity).
  final bool Function() _isActive;
  final Stream<bool> _activityChanges;

  /// Сигнал «данные изменились» — после записи перечитываем базу, не дожидаясь опроса.
  final _changes = StreamController<void>.broadcast();

  RestFinanceRepository(
    this._client, {
    required String? Function() uid,
    this.pollInterval = const Duration(minutes: 1),
    bool Function()? isActive,
    Stream<bool>? activityChanges,
  })  : _uid = uid,
        _isActive = isActive ?? (() => true),
        _activityChanges = activityChanges ?? const Stream.empty();

  static const _expenses = 'expense_categories';
  static const _accumulations = 'accumulation_categories';
  static const _entries = 'week_entries';
  static const _operations = 'accumulation_operations';
  static const _budgetField = 'budget';

  String? get _userPath {
    final uid = _uid();
    return uid == null ? null : 'users/$uid';
  }

  /// Выполняет действие с путём документа пользователя и переводит ошибки в [Failure].
  Future<Either<Failure, T>> _run<T>(String what, Future<T> Function(String userPath) action,
      {bool changes = false}) async {
    final userPath = _userPath;
    if (userPath == null) return left(const ServerFailure('User not authenticated'));
    try {
      final result = await action(userPath);
      if (changes) _changes.add(null);
      return right(result);
    } catch (e) {
      return left(ServerFailure('Failed to $what: $e'));
    }
  }

  Future<List<T>> _list<T>(String userPath, String collection, T Function(Map<String, dynamic>) parse) async =>
      (await _client.list('$userPath/$collection')).map((d) => parse(d.data)).toList();

  // ================= EXPENSES =================

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() => _run(
      'load expense categories', (u) => _list(u, _expenses, (json) => ExpenseCategoryModel.fromJson(json).toEntity()));

  @override
  Future<Either<Failure, Unit>> saveExpenseCategory(ExpenseCategory category) =>
      _run('save expense category', (u) async {
        final model = ExpenseCategoryModel.fromEntity(category);
        await _client.set('$u/$_expenses/${model.id}', model.toJson());
        return unit;
      }, changes: true);

  @override
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id) => _run('delete expense category', (u) async {
        await _client.delete('$u/$_expenses/$id');
        return unit;
      }, changes: true);

  // ================= ACCUMULATIONS =================

  @override
  Future<Either<Failure, List<AccumulationCategory>>> getAccumulationCategories() => _run(
      'load accumulation categories',
      (u) => _list(u, _accumulations, (json) => AccumulationCategoryModel.fromJson(json).toEntity()));

  @override
  Future<Either<Failure, Unit>> saveAccumulationCategory(AccumulationCategory category) =>
      _run('save accumulation category', (u) async {
        final model = AccumulationCategoryModel.fromEntity(category);
        await _client.set('$u/$_accumulations/${model.id}', model.toJson());
        return unit;
      }, changes: true);

  @override
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id) =>
      _run('delete accumulation category', (u) async {
        // Вместе с копилкой удаляем её ручные операции — как и FirebaseFinanceRepository.
        final operations = await _client.list('$u/$_operations');
        await _client.deleteAll([
          '$u/$_accumulations/$id',
          for (final op in operations)
            if (op.data['accumulationId'] == id) op.path,
        ]);
        return unit;
      }, changes: true);

  // ================= WEEK ENTRIES =================

  @override
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries() =>
      _run('load week entries', (u) => _list(u, _entries, (json) => WeekEntryModel.fromJson(json).toEntity()));

  @override
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry) => _run('save week entry', (u) async {
        final model = WeekEntryModel.fromEntity(entry);
        await _client.set('$u/$_entries/${model.id}', model.toJson());
        return unit;
      }, changes: true);

  @override
  Future<Either<Failure, Unit>> deleteWeekEntry(String id) => _run('delete week entry', (u) async {
        await _client.delete('$u/$_entries/$id');
        return unit;
      }, changes: true);

  // ================= ACCUMULATION OPERATIONS =================

  @override
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations() => _run('load savings operations',
      (u) => _list(u, _operations, (json) => AccumulationOperationModel.fromJson(json).toEntity()));

  @override
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation) =>
      _run('save savings operation', (u) async {
        final model = AccumulationOperationModel.fromEntity(operation);
        await _client.set('$u/$_operations/${model.id}', model.toJson());
        return unit;
      }, changes: true);

  @override
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id) => _run('delete savings operation', (u) async {
        await _client.delete('$u/$_operations/$id');
        return unit;
      }, changes: true);

  // ================= BUDGET SETTINGS =================

  @override
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings) => _run('save budget settings', (u) async {
        await _client.merge(u, {_budgetField: settings.toJson()});
        return unit;
      }, changes: true);

  // ================= SNAPSHOT =================

  @override
  Stream<FinanceSnapshot> watchFinanceSnapshot() {
    final userPath = _userPath;
    if (userPath == null) return Stream.value(FinanceSnapshot.empty);

    late final StreamController<FinanceSnapshot> controller;
    Timer? timer;
    StreamSubscription<void>? changes;
    StreamSubscription<bool>? activity;
    String? lastFingerprint;
    var loading = false;
    var reloadRequested = false;
    var failing = false;

    Future<void> load() async {
      if (loading) {
        reloadRequested = true;
        return;
      }
      loading = true;
      try {
        do {
          reloadRequested = false;
          final results = await Future.wait([
            _client.list('$userPath/$_expenses'),
            _client.list('$userPath/$_accumulations'),
            _client.list('$userPath/$_entries'),
            _client.list('$userPath/$_operations'),
          ]);
          final userDoc = await _client.get(userPath);
          if (controller.isClosed) return;
          failing = false;

          // Без изменений не перестраиваем экраны при каждом опросе.
          final fingerprint = jsonEncode([
            for (final docs in results) [for (final d in docs) d.data],
            userDoc?[_budgetField],
          ]);
          if (fingerprint == lastFingerprint) continue;
          lastFingerprint = fingerprint;

          final budget = userDoc?[_budgetField];
          controller.add(FinanceSnapshot(
            expenseCategories: results[0].map((d) => ExpenseCategoryModel.fromJson(d.data).toEntity()).toList(),
            accumulationCategories:
                results[1].map((d) => AccumulationCategoryModel.fromJson(d.data).toEntity()).toList(),
            weekEntries: results[2].map((d) => WeekEntryModel.fromJson(d.data).toEntity()).toList(),
            accumulationOperations:
                results[3].map((d) => AccumulationOperationModel.fromJson(d.data).toEntity()).toList(),
            budgetSettings:
                budget is Map ? BudgetSettings.fromJson(Map<String, dynamic>.from(budget)) : BudgetSettings.defaults,
          ));
        } while (reloadRequested && !controller.isClosed);
      } catch (e, st) {
        // Без сети падает каждый опрос — сообщаем один раз, пока связь не вернётся.
        if (!failing && !controller.isClosed) controller.addError(e, st);
        failing = true;
        debugPrint('Firestore REST poll failed: $e');
      } finally {
        loading = false;
      }
    }

    controller = StreamController<FinanceSnapshot>(
      onListen: () {
        // Опрос идёт, только пока окно в фокусе.
        void schedule() {
          timer?.cancel();
          timer = _isActive() ? Timer.periodic(pollInterval, (_) => load()) : null;
        }

        load();
        schedule();
        changes = _changes.stream.listen((_) => load());
        activity = _activityChanges.listen((active) {
          // Вернулись в окно — сразу показываем свежие данные (их могли поменять на телефоне).
          if (active) load();
          schedule();
        });
      },
      onCancel: () async {
        timer?.cancel();
        await changes?.cancel();
        await activity?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }
}
