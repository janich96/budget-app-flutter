import 'package:go_router/go_router.dart';
import '../../features/finance_tracker/domain/entities/week_entry.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/finance_tracker/presentation/screens/add_entry_screen.dart';
import '../../features/finance_tracker/presentation/screens/categories_screen.dart';
import '../../features/finance_tracker/presentation/screens/dashboard_screen.dart';
import '../../features/finance_tracker/presentation/screens/expense_screen.dart';
import '../../features/finance_tracker/presentation/screens/history_screen.dart';
import '../../features/finance_tracker/presentation/screens/settings_screen.dart';
import '../../features/onboarding/help_screen.dart';
import '../../features/onboarding/tutorial/tutorial_controller.dart';
import '../presentation/screens/main_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  // Обучение прячет подсказки, пока открыт диалог или меню.
  observers: [tutorialController.navigatorObserver],
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    // Справка открывается поверх любого экрана и возвращает туда же.
    GoRoute(
      path: '/help',
      builder: (context, state) => const HelpScreen(),
    ),
    // Итоги за период целиком (или правка записи из истории) — тоже поверх вкладок.
    GoRoute(
      path: '/period',
      builder: (context, state) => AddEntryScreen(initialEntry: state.extra as WeekEntry?),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/add_entry', builder: (_, __) => const ExpenseScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/categories',
            builder: (_, __) => const CategoriesScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        ]),
      ],
    ),
  ],
);
