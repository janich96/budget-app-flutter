import 'package:budget_app/core/currency/currency_cubit.dart';
import 'package:budget_app/core/di/injection.dart';
import 'package:budget_app/core/l10n/app_localizations.dart';
import 'package:budget_app/core/l10n/locale_cubit.dart';
import 'package:budget_app/core/router/app_router.dart';
import 'package:budget_app/core/theme/theme_cubit.dart';
import 'package:budget_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/services/balance_calculator.dart';
import 'package:budget_app/features/finance_tracker/presentation/cubit/finance_cubit.dart';
import 'package:budget_app/features/onboarding/example_data.dart';
import 'package:budget_app/main.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_finance_repository.dart';
import '../widget_test.dart' show FakeAuthRepository;

Future<FakeFinanceRepository> _setUp([FinanceSnapshot snapshot = FinanceSnapshot.empty]) async {
  await getIt.reset();
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = FakeFinanceRepository(snapshot);
  getIt.registerLazySingleton<SharedPreferences>(() => prefs);
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(prefs));
  getIt.registerFactory<LocaleCubit>(() => LocaleCubit(prefs));
  getIt.registerFactory<CurrencyCubit>(() => CurrencyCubit(prefs));
  getIt.registerLazySingleton<IAuthRepository>(() => FakeAuthRepository());
  getIt.registerLazySingleton<IFinanceRepository>(() => repo);
  appRouter.go('/login');
  return repo;
}

Future<void> _enterDemo(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Попробовать демо-режим'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first demo launch shows the tour, example fills the budget, tour is not shown again', (tester) async {
    final repo = await _setUp();
    await _enterDemo(tester);

    expect(find.text('Добро пожаловать!'), findsOneWidget);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    expect(find.text('Вы в демо-режиме'), findsOneWidget);

    await tester.tap(find.text('Заполнить примером'));
    await tester.pumpAndSettle();

    expect(find.text('Добро пожаловать!'), findsNothing);
    expect(repo.snapshot.accumulationCategories, hasLength(2));
    expect(repo.snapshot.expenseCategories, hasLength(5));
    expect(repo.snapshot.weekEntries, hasLength(2));
    expect(repo.snapshot.budgetSettings.periodType, BudgetPeriodType.month);

    // Повторный вход в демо-режим — тур уже пройден.
    appRouter.go('/login');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Попробовать демо-режим'));
    await tester.pumpAndSettle();
    expect(find.text('Добро пожаловать!'), findsNothing);
  });

  testWidgets('starting from scratch shows the getting started checklist', (tester) async {
    await _setUp();
    await _enterDemo(tester);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать с нуля'));
    await tester.pumpAndSettle();

    expect(find.text('Первые шаги'), findsOneWidget);
    expect(find.text('Выполнено 0 из 5'), findsOneWidget);

    await tester.tap(find.text('Оставить так'));
    await tester.pumpAndSettle();
    expect(find.text('Выполнено 1 из 5'), findsOneWidget);
  });

  testWidgets('no tour when the budget already has data', (tester) async {
    await _setUp(const FinanceSnapshot(
      expenseCategories: [],
      accumulationCategories: [AccumulationCategory(id: 'a', name: 'Отпуск')],
      weekEntries: [],
    ));
    await _enterDemo(tester);

    expect(find.text('Добро пожаловать!'), findsNothing);
    expect(find.text('Первые шаги'), findsNothing);
  });

  test('example budget is consistent: total = earned − spent − leftovers of unlinked categories', () async {
    final repo = FakeFinanceRepository();
    final cubit = FinanceCubit(repo);
    await pumpEventQueue();

    await fillExampleBudget(cubit, AppLanguage.en, withHistory: true, now: DateTime(2026, 12, 15));

    final s = repo.snapshot;
    expect(s.weekEntries.map((e) => e.startDate), containsAll([DateTime(2026, 12, 1), DateTime(2026, 11, 1)]));
    var expected = 0.0;
    expected += s.accumulationCategories.fold(0.0, (sum, a) => sum + a.currentBalance);
    for (final e in s.weekEntries) {
      expected += e.incomeSnapshot - BalanceCalculator.totalSpent(e);
      // Остаток категории без копилки никуда не уходит (см. справку).
      for (final id in e.limitsSnapshot.keys.where((id) => !e.linksSnapshot.containsKey(id))) {
        final leftover = e.limitsSnapshot[id]! - (e.expenses[id] ?? 0);
        if (leftover > 0) expected -= leftover;
      }
    }
    expect(
      BalanceCalculator.totalBalance(s.accumulationCategories, s.weekEntries, s.accumulationOperations),
      closeTo(expected, 0.001),
    );
    await cubit.close();
  });
}
