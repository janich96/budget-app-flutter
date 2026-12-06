import 'package:budget_app/core/currency/currency_cubit.dart';
import 'package:budget_app/core/di/injection.dart';
import 'package:budget_app/core/errors/failures.dart';
import 'package:budget_app/core/l10n/locale_cubit.dart';
import 'package:budget_app/core/router/app_router.dart';
import 'package:budget_app/core/theme/theme_cubit.dart';
import 'package:budget_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:budget_app/features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'package:budget_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart' show TextField;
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

}
