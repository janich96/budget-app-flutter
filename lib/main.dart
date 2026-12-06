import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/injection.dart';
import 'core/platform/firebase_support.dart';
import 'core/platform/window_effects.dart';
import 'core/presentation/widgets/app_notice.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/currency/currency_cubit.dart';
import 'core/router/app_router.dart';
import 'core/platform/app_shortcuts.dart';
import 'core/platform/keyboard_dismiss.dart';
import 'features/auth/data/desktop_oauth/desktop_google_oauth.dart';
import 'features/auth/domain/repositories/i_auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/finance_tracker/domain/repositories/i_finance_repository.dart';
import 'features/finance_tracker/presentation/cubit/finance_cubit.dart';
import 'features/finance_tracker/presentation/widgets/finance_error_listener.dart';
import 'features/onboarding/tutorial/tutorial_overlay.dart';
import 'features/update/presentation/update_cubit.dart';
import 'features/update/presentation/update_widgets.dart';
import 'features/watch/phone_watch_sync.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

const _webClientId = '1022510105024-rt9sogsrgso2ribikdglfavtas0oglcf.apps.googleusercontent.com';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase. На Linux плагинов FlutterFire нет — там Firebase REST API.
  if (!usesFirebaseRest) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // Initialize Google Sign-In.
  // Web uses clientId, Android requires serverClientId.
  // Desktop platforms sign in through the browser instead (google_sign_in
  // has no Windows implementation and would throw here).
  if (!usesDesktopGoogleOAuth) {
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? _webClientId : null,
      serverClientId: kIsWeb ? null : _webClientId,
    );
  }

  // Setup Dependency Injection
  await configureDependencies();

  // Материал окна: Mica на Windows 11, полупрозрачная боковая панель на macOS.
  await WindowEffects.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<ThemeCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<LocaleCubit>(),
        ),
        BlocProvider(
          create: (_) => getIt<CurrencyCubit>(),
        ),
        BlocProvider(
          create: (_) => AuthCubit(getIt<IAuthRepository>()),
        ),
        // Обновление сборок, скачанных с GitHub (не из магазина).
        BlocProvider(
          create: (_) => UpdateCubit(getIt<SharedPreferences>()),
        ),
        BlocProvider(
          create: (_) => FinanceCubit(
            getIt<IFinanceRepository>(),
            // Переподписываемся на данные при входе/выходе из аккаунта.
            sessionChanges: getIt<IAuthRepository>().authStateChanges.map((user) => user?.id),
          ),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                title: 'Budget Tracker',
                themeMode: themeMode,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                routerConfig: appRouter,
                builder: (context, child) => WindowEffectsSync(
                  // Сообщения у Apple и в Windows — баннер сверху, над всеми экранами.
                  child: AppNoticeHost(
                    // Часы (Wear OS, Apple Watch) и виджет на главном экране получают данные
                    // с телефона; часы шлют ему траты.
                    child: PhoneWatchSync(
                      // Быстрые действия на значке приложения: новая трата и история.
                      child: AppShortcuts(
                        child: UpdatePrompt(
                          child: FinanceErrorListener(
                            child: TutorialHost(child: DismissKeyboardOnTapOutside(child: child!)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Material, Cupertino и базовые строки виджетов из material_ui.
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                supportedLocales: const [
                  Locale('ru'),
                  Locale('en'),
                ],
                locale: locale,
              );
            },
          );
        },
      ),
    );
  }
}
