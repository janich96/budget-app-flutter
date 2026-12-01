import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/accumulation_category.dart';
import '../../domain/entities/accumulation_operation.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_record.dart';
import '../../domain/entities/finance_snapshot.dart';
import '../../domain/entities/week_entry.dart';
import '../../domain/repositories/i_finance_repository.dart';
import '../../domain/services/expense_log.dart';
import '../../domain/services/week_entry_builder.dart';
import 'finance_state.dart';

class FinanceCubit extends Cubit<FinanceState> {
  final IFinanceRepository _repository;
  final DateTime Function() _clock;
  StreamSubscription<FinanceSnapshot>? _subscription;
  StreamSubscription<String?>? _sessionSubscription;
  final _errors = StreamController<String>.broadcast();

  /// [sessionChanges] — поток ID текущего пользователя (null — не авторизован).
  /// При каждой смене пользователя cubit заново подписывается на данные, потому что
  /// репозиторий выбирает хранилище (локальное или Firebase) в момент подписки.
  FinanceCubit(
    this._repository, {
    Stream<String?>? sessionChanges,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const FinanceState.initial()) {
    if (sessionChanges == null) {
      _watchFinanceSnapshot();
    } else {
      _sessionSubscription = sessionChanges.distinct().listen((_) => _watchFinanceSnapshot());
    }
  }

  /// Ошибки операций, которые не должны стирать уже загруженные данные с экрана.
  Stream<String> get errors => _errors.stream;

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    await _subscription?.cancel();
    await _errors.close();
    return super.close();
  }

  void _watchFinanceSnapshot() {
    _subscription?.cancel();
    // Сбрасываем данные предыдущего пользователя, пока грузятся новые.
    emit(const FinanceState.loading());
    _subscription = _repository.watchFinanceSnapshot().listen(
          _emitSnapshot,
          onError: (Object error) => _reportError(error.toString()),
        );
  }

  FinanceSnapshot? get _snapshot => state.maybeMap(
        loaded: (loaded) => FinanceSnapshot(
          expenseCategories: List.of(loaded.expenseCategories),
          accumulationCategories: List.of(loaded.accumulationCategories),
          weekEntries: List.of(loaded.weekEntries),
          accumulationOperations: List.of(loaded.accumulationOperations),
          budgetSettings: loaded.budgetSettings,
        ),
        orElse: () => null,
      );

  void _emitSnapshot(FinanceSnapshot snapshot) {
    if (isClosed) return;
    emit(FinanceState.loaded(
      expenseCategories: snapshot.expenseCategories,
      accumulationCategories: snapshot.accumulationCategories,
      weekEntries: snapshot.weekEntries,
      accumulationOperations: snapshot.accumulationOperations,
      budgetSettings: snapshot.budgetSettings,
    ));
  }

  /// Если данные уже на экране — сообщаем об ошибке, не стирая их.
  /// Если показывать нечего — переходим в состояние ошибки.
  void _reportError(String message) {
    if (isClosed) return;
    if (_snapshot != null) {
      _errors.add(message);
    } else {
      emit(FinanceState.error(message));
    }
  }

  /// Выполняет запись в репозиторий и при успехе сразу обновляет состояние,
  /// не дожидаясь события из потока.
  Future<void> _write(
    Future<Either<Failure, Unit>> Function() action,
    FinanceSnapshot Function(FinanceSnapshot snapshot) update,
  ) async {
    final result = await action();
    result.fold(
      (failure) => _reportError(failure.message),
      (_) {
        final snapshot = _snapshot;
        if (snapshot == null) {
          _watchFinanceSnapshot();
        } else {
          _emitSnapshot(update(snapshot));
        }
      },
    );
  }

  static List<T> _upsert<T>(List<T> items, T item, String Function(T) idOf) {
    final next = [...items];
    final index = next.indexWhere((e) => idOf(e) == idOf(item));
    if (index == -1) {
      next.add(item);
    } else {
      next[index] = item;
    }
    return next;
  }

  // -- Недельные записи --

  Future<void> addWeekEntry(WeekEntry entry) => _write(
        () => _repository.addWeekEntry(entry),
        (s) => s.copyWith(
          weekEntries: _upsert(s.weekEntries, entry, (e) => e.id)..sort((a, b) => b.startDate.compareTo(a.startDate)),
        ),
      );

  Future<void> deleteWeekEntry(String id) => _write(
        () => _repository.deleteWeekEntry(id),
        (s) => s.copyWith(weekEntries: s.weekEntries.where((e) => e.id != id).toList()),
      );

  // -- Отдельные траты --

  /// Записывает трату в период, к которому относится её дата.
  /// Возвращает созданную трату (например, чтобы отменить её), или null, если данных нет.
  Future<ExpenseRecord?> addExpense({
    required String categoryId,
    required double amount,
    DateTime? date,
    String? comment,
  }) async {
    final now = _clock();
    final trimmed = comment?.trim();
    final record = ExpenseRecord(
      id: now.microsecondsSinceEpoch.toString(),
      categoryId: categoryId,
      amount: amount,
      date: date ?? now,
      comment: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
    return await addExpenseRecord(record) ? record : null;
  }

  /// Добавляет готовую трату — в том числе возвращает удалённую при отмене.
  Future<bool> addExpenseRecord(ExpenseRecord record) async {
    final snapshot = _snapshot;
    if (snapshot == null) return false;
    final now = _clock();
    final entry = addExpenseRecordTo(
      record: record,
      entries: snapshot.weekEntries,
      categories: snapshot.expenseCategories,
      budget: snapshot.budgetSettings,
      now: now,
      newEntryId: now.millisecondsSinceEpoch.toString(),
    );
    await addWeekEntry(entry);
    return true;
  }

  Future<void> deleteExpenseRecord(String recordId) async {
    final entry = _snapshot?.weekEntries.where((e) => e.records.any((r) => r.id == recordId)).firstOrNull;
    if (entry == null) return;
    await addWeekEntry(removeExpenseRecord(entry, recordId));
  }

  /// Идущие периоды следуют за настройками: после изменения лимитов, привязок
  /// или дохода обновляем их снимки. Закрытые периоды не трогаем.
  Future<void> _refreshOpenEntries() async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final now = _clock();
    for (final entry in snapshot.weekEntries) {
      if (isPeriodClosed(entry, now)) continue;
      final refreshed = buildWeekEntry(
        id: entry.id,
        startDate: entry.startDate,
        endDate: entry.endDate,
        categories: snapshot.expenseCategories,
        spent: entry.expenses,
        budget: snapshot.budgetSettings,
        original: entry,
        refreshSnapshots: true,
      );
      if (refreshed != entry) await addWeekEntry(refreshed);
    }
  }

  // -- Категории трат --

  Future<void> saveExpenseCategory(ExpenseCategory category) async {
    await _write(
      () => _repository.saveExpenseCategory(category),
      (s) => s.copyWith(
        expenseCategories: _upsert(s.expenseCategories, category, (e) => e.id)
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      ),
    );
    await _refreshOpenEntries();
  }

  Future<void> deleteExpenseCategory(String id) async {
    await _write(
      () => _repository.deleteExpenseCategory(id),
      (s) => s.copyWith(expenseCategories: s.expenseCategories.where((c) => c.id != id).toList()),
    );
    await _refreshOpenEntries();
  }

  // -- Копилки --

  Future<void> saveAccumulationCategory(AccumulationCategory category) => _write(
        () => _repository.saveAccumulationCategory(category),
        (s) => s.copyWith(
          accumulationCategories: _upsert(s.accumulationCategories, category, (e) => e.id)
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        ),
      );

  Future<void> deleteAccumulationCategory(String id) async {
    await _write(
      () => _repository.deleteAccumulationCategory(id),
      (s) => s.copyWith(
        accumulationCategories: s.accumulationCategories.where((c) => c.id != id).toList(),
        accumulationOperations: s.accumulationOperations.where((o) => o.accumulationId != id).toList(),
      ),
    );
    // Удалённая копилка больше не может принимать остаток дохода.
    final settings = _snapshot?.budgetSettings;
    if (settings != null && settings.remainderAccumulationId == id) {
      await saveBudgetSettings(settings.copyWith(clearRemainderAccumulation: true));
    }
  }

  // -- Ручные операции с копилками --

  /// [amount] > 0 — пополнение, [amount] < 0 — списание.
  Future<void> addAccumulationOperation(
    AccumulationCategory acc,
    double amount, {
    String? comment,
  }) {
    final now = _clock();
    final trimmed = comment?.trim();
    final operation = AccumulationOperation(
      id: now.microsecondsSinceEpoch.toString(),
      accumulationId: acc.id,
      amount: amount,
      date: now,
      comment: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
    return _write(
      () => _repository.addAccumulationOperation(operation),
      (s) => s.copyWith(accumulationOperations: [...s.accumulationOperations, operation]),
    );
  }

  Future<void> deleteAccumulationOperation(String id) => _write(
        () => _repository.deleteAccumulationOperation(id),
        (s) => s.copyWith(
          accumulationOperations: s.accumulationOperations.where((o) => o.id != id).toList(),
        ),
      );

  // -- Настройки бюджета --

  Future<void> saveBudgetSettings(BudgetSettings settings) async {
    await _write(
      () => _repository.saveBudgetSettings(settings),
      (s) => s.copyWith(budgetSettings: settings),
    );
    await _refreshOpenEntries();
  }

  /// Меняет длину бюджетного периода. Если [rescale] — пересчитывает лимиты
  /// категорий и доход пропорционально средней длине нового периода
  /// (например, недельный лимит 1 000 → месячный ≈ 4 348) с округлением до целых.
  Future<void> changeBudgetPeriod(BudgetSettings settings, {required bool rescale}) async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final factor = settings.averageLengthDays / snapshot.budgetSettings.averageLengthDays;

    if (!rescale || factor == 1) {
      await saveBudgetSettings(settings);
      return;
    }

    double scale(double value) => (value * factor).roundToDouble();
    await saveBudgetSettings(settings.copyWith(income: scale(settings.income)));
    for (final category in snapshot.expenseCategories) {
      if (category.limit == 0) continue;
      await saveExpenseCategory(category.copyWith(limit: scale(category.limit)));
    }
  }
}
