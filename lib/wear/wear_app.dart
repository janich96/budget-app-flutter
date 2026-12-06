import 'package:material_ui/material_ui.dart';

import '../core/currency/app_currency.dart';
import '../core/currency/money_format.dart';
import '../core/theme/app_theme.dart';
import '../features/watch/watch_snapshot.dart';
import 'screens/expense_screens.dart';
import 'screens/home_screen.dart';
import 'wear_store.dart';
import 'wear_strings.dart';
import 'widgets/wear_page.dart';

/// Приложение для часов Wear OS — компаньон телефона: остаток по категориям,
/// копилки и быстрая запись трат. Данные приходят с телефона (Wearable Data Layer).
class WearApp extends StatelessWidget {
  final WearStore store;
  final bool isRound;

  const WearApp({super.key, required this.store, required this.isRound});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.darkTheme;
    return WearScope(
      store: store,
      child: WearShape(
        isRound: isRound,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Budget',
            themeMode: ThemeMode.dark,
            darkTheme: theme.copyWith(scaffoldBackgroundColor: Colors.black),
            theme: theme,
            // Язык телефона; пока снимка нет — язык часов (русский или английский).
            locale: Locale(
              (store.snapshot?.locale ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode) == 'ru'
                  ? 'ru'
                  : 'en',
            ),
            supportedLocales: const [Locale('ru'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            // Главный экран — тоже WearRoute: смахивание с него закрывает приложение.
            // Плитка открывает сразу запись траты (/expense) поверх главного экрана —
            // смахивание назад ведёт на него (android/app/src/wear/.../BudgetTileService.kt).
            onGenerateRoute: (settings) => switch (settings.name) {
              expenseRoute => WearRoute((_) => const AmountScreen(), settings: settings),
              _ => WearRoute((_) => const HomeScreen(), settings: settings),
            },
          ),
        ),
      ),
    );
  }
}

/// Экран записи траты — его открывает плитка (WearBudget.EXPENSE_ROUTE в Kotlin).
const expenseRoute = '/expense';

/// Доступ к [WearStore] из экранов; перестраивает их при каждом изменении данных.
class WearScope extends InheritedNotifier<WearStore> {
  const WearScope({super.key, required WearStore store, required super.child}) : super(notifier: store);

  static WearStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WearScope>()!.notifier!;
}

extension WearContext on BuildContext {
  WearStore get store => WearScope.of(this);

  WearStrings get strings => WearStrings(Localizations.localeOf(this).languageCode);

  /// Сумма в валюте, выбранной на телефоне.
  String money(double value, {WatchCurrency? currency}) {
    final code = currency?.code ?? store.snapshot?.currency.code;
    return formatMoney(value, AppCurrency.fromCode(code), Localizations.localeOf(this).languageCode);
  }
}

/// Цвет категории из снимка (RRGGBB).
Color watchColor(String hex) => Color(0xFF000000 | (int.tryParse(hex, radix: 16) ?? 0x2196F3));
