import 'package:budget_app/core/currency/currency_cubit.dart';
import 'package:budget_app/core/di/injection.dart';
import 'package:budget_app/core/errors/failures.dart';
import 'package:budget_app/core/l10n/locale_cubit.dart';
import 'package:budget_app/core/router/app_router.dart';
import 'package:budget_app/core/theme/theme_cubit.dart';
import 'package:budget_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/expense_category.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/finance_snapshot.dart';
import 'package:budget_app/features/finance_tracker/domain/entities/week_entry.dart';
import 'package:budget_app/features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'package:budget_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/services.dart' show JSONMethodCodec, MethodCall, MethodChannel;
import 'package:material_ui/material_ui.dart' show MenuAnchor, MenuItemButton, TextField;
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_finance_repository.dart';

// Фейковый репозиторий авторизации
class FakeAuthRepository extends Fake implements IAuthRepository {
  @override
  Stream<AppUser?> get authStateChanges => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    return right(AppUser(id: 'test_user', displayName: 'Test User'));
  }

  @override
  Future<Either<Failure, AppUser>> signInWithEmail({required String email, required String password}) async {
    if (password != 'secret1') {
      return left(const AuthFailure(AuthErrorCode.invalidCredentials, 'INVALID_LOGIN_CREDENTIALS'));
    }
    return right(AppUser(id: 'email_user', email: email));
  }

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail({required String email, required String password}) async {
    signUps.add(email);
    return right(AppUser(id: 'new_user', email: email));
  }

  final signUps = <String>[];

  @override
  Future<Either<Failure, Unit>> signOut() async {
    return right(unit);
  }
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _fillEmailForm(WidgetTester tester, {required String email, required String password}) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
}

/// Ссылку от виджета или ярлыка Flutter получает так же, как от системы: целиком, со схемой.
Future<void> _openLink(WidgetTester tester, String link) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(MethodCall('pushRouteInformation', {'location': link, 'state': null})),
    (_) {},
  );
  await tester.pumpAndSettle();
}

String _location() => appRouter.routerDelegate.currentConfiguration.uri.path;

void main() {
  // Очищаем GetIt перед каждым тестом, чтобы избежать ошибок "Already registered"
  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Регистрируем фейковые версии вместо реальных Firebase-зависимостей
    getIt.registerLazySingleton<SharedPreferences>(() => prefs);
    getIt.registerFactory<ThemeCubit>(() => ThemeCubit(prefs));
    getIt.registerFactory<LocaleCubit>(() => LocaleCubit(prefs));
    getIt.registerFactory<CurrencyCubit>(() => CurrencyCubit(prefs));
    getIt.registerLazySingleton<IAuthRepository>(() => FakeAuthRepository());
    getIt.registerLazySingleton<IFinanceRepository>(() => FakeFinanceRepository());

    // Сбрасываем роутер на начальную позицию (поскольку appRouter глобальный)
    appRouter.go('/login');
  });

  testWidgets('App starts and shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Budget Tracker'), findsOneWidget);
    expect(find.text('Войти через Google'), findsOneWidget);
    expect(find.text('Попробовать демо-режим'), findsOneWidget);
  });

  testWidgets('Clicking Demo Mode navigates to Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _tapText(tester, 'Попробовать демо-режим');

    // "Сводка" есть и в заголовке, и в меню, поэтому проверяем наличие хотя бы одного
    expect(find.text('Сводка'), findsAtLeastNWidgets(1));
  });

  testWidgets('Clicking Google Sign In navigates to Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();

    expect(find.text('Сводка'), findsAtLeastNWidgets(1));
  });

  testWidgets('Email sign-in navigates to Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _fillEmailForm(tester, email: 'me@example.com', password: 'secret1');
    await _tapText(tester, 'Войти');

    expect(find.text('Сводка'), findsAtLeastNWidgets(1));
  });

  testWidgets('Wrong password shows a readable error and stays on login', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _fillEmailForm(tester, email: 'me@example.com', password: 'wrong');
    await _tapText(tester, 'Войти');

    expect(find.text('Неверная почта или пароль'), findsOneWidget);
    expect(find.text('Войти через Google'), findsOneWidget);
  });

  testWidgets('Email form is validated before calling Firebase', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final auth = getIt<IAuthRepository>() as FakeAuthRepository;

    await _tapText(tester, 'Нет аккаунта? Создать');
    await _fillEmailForm(tester, email: 'not-an-email', password: '123');
    await _tapText(tester, 'Создать аккаунт');

    expect(find.text('Введите адрес почты'), findsOneWidget);
    expect(find.text('Пароль должен быть не короче 6 символов'), findsOneWidget);
    expect(auth.signUps, isEmpty);

    await _fillEmailForm(tester, email: 'new@example.com', password: '123456');
    await _tapText(tester, 'Создать аккаунт');

    expect(auth.signUps, ['new@example.com']);
    expect(find.text('Сводка'), findsAtLeastNWidgets(1));
  });

  testWidgets('Android back from a tab returns to the dashboard before leaving the app', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await _tapText(tester, 'Попробовать демо-режим');

    appRouter.go('/history');
    await tester.pumpAndSettle();
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/history');

    // В пустом демо-бюджете открыт вводный тур — «назад» сначала закрывает его.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/history');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/dashboard');
  });

  testWidgets('Right-click on a history entry opens its context menu', (tester) async {
    await getIt.unregister<IFinanceRepository>();
    getIt.registerLazySingleton<IFinanceRepository>(() => FakeFinanceRepository(FinanceSnapshot(
          expenseCategories: const [ExpenseCategory(id: 'food', name: 'Еда', limit: 5000)],
          accumulationCategories: const [],
          weekEntries: [
            WeekEntry(
              id: 'w1',
              startDate: DateTime(2026, 11, 23),
              endDate: DateTime(2026, 11, 29),
              expenses: const {'food': 1200},
              limitsSnapshot: const {'food': 5000},
            ),
          ],
        )));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();

    appRouter.go('/history');
    await tester.pumpAndSettle();
    expect(find.byType(MenuItemButton), findsNothing);

    await tester.tap(find.byType(MenuAnchor).first, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'Редактировать'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, 'Удалить'), findsOneWidget);
  });

  testWidgets('The widget button opens its screen right after sign-in', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _openLink(tester, 'budgettracker://app/add_entry');
    expect(_location(), '/login');

    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();
    expect(_location(), '/add_entry');
  });

  testWidgets('When signed in, a link opens its screen at once', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();
    expect(_location(), '/dashboard');

    await _openLink(tester, 'budgettracker://app/history');
    expect(_location(), '/history');
  });

  testWidgets('Quick actions on the app icon: localized, and the one used to launch opens after sign-in',
      (tester) async {
    const channel = MethodChannel('plugins.flutter.io/quick_actions');
    List<Object?>? items;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'setShortcutItems') items = call.arguments as List<Object?>;
      // Приложение запущено долгим нажатием на значок → «История».
      return call.method == 'getLaunchAction' ? 'history' : null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect([for (final item in items!) (item! as Map)['localizedTitle']], ['Новая трата', 'История']);
    expect(_location(), '/login');

    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();
    expect(_location(), '/history');
  });

  testWidgets('The home screen widget gets the budget after sign-in', (tester) async {
    const channel = MethodChannel('budget/home_widget');
    final sent = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'update') sent.add((call.arguments as Map)['json']);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    // Вход не выполнен — виджет просит открыть приложение.
    await tester.pump(const Duration(milliseconds: 500));
    expect(sent, [null]);

    await tester.tap(find.text('Войти через Google'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    expect(sent.last, isA<String>().having((json) => json, 'snapshot', contains('"periodEnd"')));
  });
}
