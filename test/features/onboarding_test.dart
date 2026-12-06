import 'package:budget_app/core/currency/currency_cubit.dart';
import 'package:budget_app/core/di/injection.dart';
import 'package:budget_app/core/l10n/locale_cubit.dart';
import 'package:budget_app/core/router/app_router.dart';
import 'package:budget_app/core/theme/theme_cubit.dart';
import 'package:budget_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/accumulation_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/budget_settings.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'package:budget_app/features/onboarding/tutorial/tutorial_controller.dart';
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
  await tester.ensureVisible(find.text('Попробовать демо-режим'));
  await tester.tap(find.text('Попробовать демо-режим'));
  await tester.pumpAndSettle();
}

/// Пока идёт обучение, подсветка анимируется каждый кадр, поэтому pumpAndSettle не подходит.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Finder _target(String id) => find.byWidgetPredicate((w) => w is TutorialTarget && w.id == id && w.child is! TutorialTarget);

void main() {
  tearDown(tutorialController.stop);

  testWidgets('tour leads into the interactive tutorial that walks through the real UI', (tester) async {
    await _setUp();
    await _enterDemo(tester);

    expect(find.text('Добро пожаловать!'), findsOneWidget);
    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    expect(find.text('Пройти обучение'), findsOneWidget);
    await tester.tap(find.text('Пройти обучение'));
    await _frames(tester);

    // Сводка открыта, а шаг про валюту — в настройках: подсказка ведёт туда.
    expect(tutorialController.active, isTrue);
    expect(find.text('Шаг 1 из 9'), findsOneWidget);
    expect(find.text('Откройте раздел «Настройки» — нажмите на подсвеченную кнопку.'), findsOneWidget);

    // Нажатие на подсвеченную кнопку проходит сквозь затемнение.
    await tester.tap(_target(TutorialController.navTargetId('/settings')).hitTestable());
    await _frames(tester);
    expect(find.textContaining('Все суммы в приложении показываются в этой валюте'), findsOneWidget);

    await tester.tap(_target(TutorialTargets.settingsCurrency).hitTestable());
    await _frames(tester);
    // Пока открыт диалог, подсказка скрыта.
    expect(find.text('Шаг 1 из 9'), findsNothing);
    await tester.tap(find.text('Доллар США'));
    await _frames(tester);

    expect(find.text('Шаг 2 из 9'), findsOneWidget);
    expect(find.text('Выберите период бюджета'), findsOneWidget);

    await tester.tap(find.text('Завершить обучение'));
    await tester.pumpAndSettle();
    expect(tutorialController.active, isFalse);
    expect(find.text('Шаг 2 из 9'), findsNothing);
  });

  testWidgets('skipping the tutorial leaves the app without hints', (tester) async {
    await _setUp();
    await _enterDemo(tester);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пропустить обучение'));
    await tester.pumpAndSettle();

    expect(tutorialController.active, isFalse);
    expect(find.text('Добро пожаловать!'), findsNothing);
  });

  testWidgets('no tour when the budget already has data', (tester) async {
    await _setUp(const FinanceSnapshot(
      expenseCategories: [],
      accumulationCategories: [AccumulationCategory(id: 'a', name: 'Отпуск')],
      weekEntries: [],
    ));
    await _enterDemo(tester);

    expect(find.text('Добро пожаловать!'), findsNothing);
  });

  group('tutorial steps', () {
    test('only the expected action completes a step', () {
      final c = tutorialController..start();
      expect(c.step.id, 'currency');
      c.emit(TutorialEvent.savingsSaved);
      expect(c.step.id, 'currency');
      c.emit(TutorialEvent.currencyChosen);
      expect(c.step.id, 'period');
      c.stop();
    });

    test('the unallocated-income step is skipped when income is not set', () {
      FinanceSnapshot data = FinanceSnapshot.empty;
      final c = tutorialController
        ..dataProvider = (() => data)
        ..start();
      c
        ..emit(TutorialEvent.currencyChosen)
        ..emit(TutorialEvent.periodChosen)
        ..next() // пропуск дохода
        ..emit(TutorialEvent.savingsSaved);
      expect(c.step.id, 'category');

      data = const FinanceSnapshot(
        expenseCategories: [],
        accumulationCategories: [],
        weekEntries: [],
        budgetSettings: BudgetSettings(income: 50000),
      );
      c
        ..start()
        ..emit(TutorialEvent.currencyChosen)
        ..emit(TutorialEvent.periodChosen)
        ..emit(TutorialEvent.incomeSet)
        ..emit(TutorialEvent.savingsSaved);
      expect(c.step.id, 'remainder');
      c.stop();
    });
  });
}
