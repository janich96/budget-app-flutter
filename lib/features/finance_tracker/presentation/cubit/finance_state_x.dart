import '../../domain/entities/finance_snapshot.dart';
import 'finance_state.dart';

extension FinanceStateData on FinanceState {
  /// Загруженные данные или null, если они ещё не загружены (или ошибка).
  FinanceSnapshot? get data => maybeMap(
        loaded: (s) => FinanceSnapshot(
          expenseCategories: s.expenseCategories,
          accumulationCategories: s.accumulationCategories,
          weekEntries: s.weekEntries,
          accumulationOperations: s.accumulationOperations,
          budgetSettings: s.budgetSettings,
        ),
        orElse: () => null,
      );
}
