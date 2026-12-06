import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';

import '../errors/failures.dart';

import '../../features/auth/domain/repositories/i_auth_repository.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';

import '../../features/finance_tracker/domain/entities/accumulation_category.dart';
import '../../features/finance_tracker/domain/entities/accumulation_operation.dart';
import '../../features/finance_tracker/domain/entities/budget_settings.dart';
import '../../features/finance_tracker/domain/entities/expense_category.dart';
import '../../features/finance_tracker/domain/entities/finance_snapshot.dart';
import '../../features/finance_tracker/domain/entities/week_entry.dart';
import '../../features/finance_tracker/domain/repositories/i_finance_repository.dart';
import '../../features/finance_tracker/data/repositories/firebase_finance_repository.dart';
import '../../features/finance_tracker/data/repositories/local_finance_repository.dart';
import '../../features/auth/data/repositories/rest_auth_repository.dart';
import '../../features/auth/data/rest/firebase_rest_auth.dart';
import '../../features/finance_tracker/data/repositories/rest_finance_repository.dart';
import '../../firebase_options.dart';
import '../cloud/firestore_rest_client.dart';
import '../platform/app_activity.dart';
import '../platform/firebase_support.dart';
import '../theme/theme_cubit.dart';
import '../l10n/locale_cubit.dart';
import '../currency/currency_cubit.dart';
import '../currency/currency_settings_store.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // 1. Core Services / Third Party
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPrefs);

  // 2. Theme Cubit
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(getIt<SharedPreferences>()));

  // 2b. Locale Cubit
  getIt.registerFactory<LocaleCubit>(() => LocaleCubit(getIt<SharedPreferences>()));

  // 3. Облако: плагины FlutterFire или, на Linux, Firebase REST API.
  final CurrencySettingsStore currencyStore;
  final IFinanceRepository cloudRepo;
  if (usesFirebaseRest) {
    final options = DefaultFirebaseOptions.currentPlatform;
    final auth = FirebaseRestAuth(sharedPrefs, apiKey: options.apiKey);
    final firestore = FirestoreRestClient(projectId: options.projectId, idToken: auth.idToken);
    String? uid() => auth.currentUser?.uid;

    getIt.registerLazySingleton<IAuthRepository>(() => RestAuthRepository(auth));
    currencyStore = RestCurrencySettingsStore(firestore, uid: uid);
    // Опрос базы раз в минуту, только пока окно в фокусе (экономия квоты чтений Firestore).
    final activity = AppActivity();
    cloudRepo = RestFinanceRepository(
      firestore,
      uid: uid,
      isActive: () => activity.isActive,
      activityChanges: activity.changes,
    );
  } else {
    getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
    getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

    getIt.registerLazySingleton<IAuthRepository>(() => FirebaseAuthRepository(getIt<FirebaseAuth>()));
    currencyStore = FirestoreCurrencySettingsStore(getIt<FirebaseFirestore>(), getIt<FirebaseAuth>());
    cloudRepo = FirebaseFinanceRepository(getIt<FirebaseFirestore>(), getIt<FirebaseAuth>());
  }

  // 2c. Currency Cubit (синхронизируется с аккаунтом при входе)
  getIt.registerFactory<CurrencyCubit>(() => CurrencyCubit(
        getIt<SharedPreferences>(),
        remote: currencyStore,
        sessionChanges: getIt<IAuthRepository>().authStateChanges.map((user) => user?.id),
      ));

  // 4. Finance Repository (Auth-Aware Proxy)
  getIt.registerLazySingleton<IFinanceRepository>(
    () => AuthAwareFinanceRepository(
      localRepo: LocalFinanceRepository(getIt<SharedPreferences>()),
      cloudRepo: cloudRepo,
      isSignedIn: () => getIt<IAuthRepository>().currentUser != null,
    ),
  );
}

/// Прокси-класс (паттерн Proxy), реализующий внедрение зависимостей на лету.
/// Он реализует IFinanceRepository и проксирует вызовы либо к LocalFinanceRepository,
/// либо к облачному репозиторию (Firebase) в зависимости от состояния авторизации.
/// Благодаря этому Cubit работает только с одним объектом IFinanceRepository
/// и не знает, что под капотом хранилище меняется на лету.
class AuthAwareFinanceRepository implements IFinanceRepository {
  final LocalFinanceRepository localRepo;
  final IFinanceRepository cloudRepo;
  final bool Function() isSignedIn;

  AuthAwareFinanceRepository({
    required this.localRepo,
    required this.cloudRepo,
    required this.isSignedIn,
  });

  /// Если пользователь авторизован, всё пишется в Firebase, иначе (демо-режим) — локально.
  IFinanceRepository get _activeRepo => isSignedIn() ? cloudRepo : localRepo;

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() => _activeRepo.getExpenseCategories();

  @override
  Future<Either<Failure, Unit>> saveExpenseCategory(ExpenseCategory category) =>
      _activeRepo.saveExpenseCategory(category);

  @override
  Future<Either<Failure, Unit>> deleteExpenseCategory(String id) => _activeRepo.deleteExpenseCategory(id);

  @override
  Future<Either<Failure, List<AccumulationCategory>>> getAccumulationCategories() =>
      _activeRepo.getAccumulationCategories();

  @override
  Future<Either<Failure, Unit>> saveAccumulationCategory(AccumulationCategory category) =>
      _activeRepo.saveAccumulationCategory(category);

  @override
  Future<Either<Failure, Unit>> deleteAccumulationCategory(String id) => _activeRepo.deleteAccumulationCategory(id);

  @override
  Future<Either<Failure, List<WeekEntry>>> getAllWeekEntries() => _activeRepo.getAllWeekEntries();

  @override
  Future<Either<Failure, Unit>> addWeekEntry(WeekEntry entry) => _activeRepo.addWeekEntry(entry);

  @override
  Future<Either<Failure, Unit>> deleteWeekEntry(String id) => _activeRepo.deleteWeekEntry(id);

  @override
  Future<Either<Failure, List<AccumulationOperation>>> getAccumulationOperations() =>
      _activeRepo.getAccumulationOperations();

  @override
  Future<Either<Failure, Unit>> addAccumulationOperation(AccumulationOperation operation) =>
      _activeRepo.addAccumulationOperation(operation);

  @override
  Future<Either<Failure, Unit>> deleteAccumulationOperation(String id) => _activeRepo.deleteAccumulationOperation(id);

  @override
  Future<Either<Failure, Unit>> saveBudgetSettings(BudgetSettings settings) => _activeRepo.saveBudgetSettings(settings);

  /// Хранилище выбирается в момент подписки, поэтому FinanceCubit
  /// переподписывается при каждом входе/выходе из аккаунта.
  @override
  Stream<FinanceSnapshot> watchFinanceSnapshot() => _activeRepo.watchFinanceSnapshot();
}
