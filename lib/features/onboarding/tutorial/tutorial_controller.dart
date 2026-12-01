import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../finance_tracker/domain/entities/finance_snapshot.dart';

/// Действия пользователя, которые засчитывают шаг обучения.
enum TutorialEvent {
  currencyChosen,
  periodChosen,
  incomeSet,
  savingsSaved,
  remainderChosen,
  categorySaved,
  entrySaved,
}

/// Шаг обучения: где он происходит, что подсветить и чем он завершается.
class TutorialStep {
  final String id;

  /// Экран, на котором находится цель шага.
  final String route;

  /// Нужная вкладка экрана категорий (0 — траты, 1 — накопления).
  final int? categoriesTab;

  /// Подсвечиваемый элемент; null — подсказка по центру экрана без подсветки.
  final String? targetId;

  /// Событие, завершающее шаг; null — шаг-пояснение с кнопкой «Далее».
  final TutorialEvent? completeOn;

  /// Шаг можно пропустить кнопкой.
  final bool skippable;

  /// Шаг показывается, только если условие выполнено (проверяется при переходе к шагу).
  final bool Function(FinanceSnapshot? data)? include;

  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) body;

  const TutorialStep({
    required this.id,
    required this.route,
    required this.title,
    required this.body,
    this.categoriesTab,
    this.targetId,
    this.completeOn,
    this.skippable = false,
    this.include,
  });
}

/// Что показать прямо сейчас: шаг или подсказку «перейдите на нужный экран/вкладку».
class TutorialHint {
  final String? targetId;
  final String title;
  final String body;

  /// Подпись кнопки «дальше» (null — шаг завершается действием пользователя).
  final String? nextLabel;
  final bool isNavigation;

  const TutorialHint({
    required this.targetId,
    required this.title,
    required this.body,
    this.nextLabel,
    this.isNavigation = false,
  });
}

/// Состояние интерактивного обучения. Один экземпляр на приложение ([tutorialController]).
class TutorialController extends ChangeNotifier {
  TutorialController(this.steps);

  final List<TutorialStep> steps;

  bool _active = false;
  int _index = 0;
  String _location = '/';
  int _categoriesTab = 0;
  int _openPopups = 0;

  /// Даёт доступ к данным бюджета для условий шагов.
  FinanceSnapshot? Function()? dataProvider;

  /// Вызывается после завершения или прерывания обучения.
  VoidCallback? onFinished;

  final Map<String, Set<State>> _targets = {};

  late final NavigatorObserver navigatorObserver = _PopupObserver(this);

  bool get active => _active;
  int get index => _index;
  int get stepCount => steps.length;
  TutorialStep get step => steps[_index];

  /// Подсказка скрыта, пока открыт диалог, меню или нижняя панель.
  bool get paused => _openPopups > 0;

  void start() {
    _active = true;
    _index = 0;
    _skipExcluded();
    notifyListeners();
  }

  void stop() {
    if (!_active) return;
    _active = false;
    notifyListeners();
    onFinished?.call();
  }

  void next() {
    if (!_active) return;
    if (_index >= steps.length - 1) {
      stop();
      return;
    }
    _index++;
    _skipExcluded();
    notifyListeners();
  }

  void _skipExcluded() {
    while (_index < steps.length - 1 && !(steps[_index].include?.call(dataProvider?.call()) ?? true)) {
      _index++;
    }
  }

  /// Сообщить о действии пользователя. Если это действие текущего шага — переходим дальше.
  void emit(TutorialEvent event) {
    if (_active && step.completeOn == event) next();
  }

  void setLocation(String location) {
    if (_location == location) return;
    _location = location;
    if (_active && location == '/login') {
      stop();
      return;
    }
    notifyListeners();
  }

  void setCategoriesTab(int tab) {
    if (_categoriesTab == tab) return;
    _categoriesTab = tab;
    notifyListeners();
  }

  void _popupChanged(int delta) {
    _openPopups = (_openPopups + delta).clamp(0, 1 << 20);
    notifyListeners();
  }

  // ---- Цели подсветки ----

  void registerTarget(String id, State state) => (_targets[id] ??= {}).add(state);

  void unregisterTarget(String id, State state) => _targets[id]?.remove(state);

  /// Видимая сейчас цель (неактивные вкладки навигации остаются в дереве, но выключены).
  BuildContext? targetContext(String id) {
    for (final state in _targets[id] ?? const <State>{}) {
      if (!state.mounted) continue;
      final context = state.context;
      if (!TickerMode.valuesOf(context).enabled) continue;
      final box = context.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) return context;
    }
    return null;
  }

  // ---- Что показать ----

  static const _navTitles = {
    '/dashboard': _Section.dashboard,
    '/add_entry': _Section.addEntry,
    '/categories': _Section.categories,
    '/history': _Section.history,
    '/settings': _Section.settings,
  };

  TutorialHint hint(AppLocalizations l10n) {
    final s = step;
    if (!_location.startsWith(s.route)) {
      final section = switch (_navTitles[s.route]) {
        _Section.dashboard => l10n.dashboard,
        _Section.addEntry => l10n.addExpense,
        _Section.categories => l10n.categories,
        _Section.history => l10n.history,
        _Section.settings || null => l10n.settings,
      };
      return TutorialHint(
        targetId: navTargetId(s.route),
        title: s.title(l10n),
        body: l10n.tutorialGoTo(section),
        isNavigation: true,
      );
    }
    final tab = s.categoriesTab;
    if (tab != null && tab != _categoriesTab) {
      return TutorialHint(
        targetId: tab == 0 ? TutorialTargets.tabExpenses : TutorialTargets.tabSavings,
        title: s.title(l10n),
        body: l10n.tutorialOpenTab(tab == 0 ? l10n.expensesTab : l10n.savingsTab),
        isNavigation: true,
      );
    }
    final isLast = _index == steps.length - 1;
    return TutorialHint(
      targetId: s.targetId,
      title: s.title(l10n),
      body: s.body(l10n),
      nextLabel: s.completeOn == null ? (isLast ? l10n.tutorialFinish : l10n.next) : (s.skippable ? l10n.skip : null),
    );
  }

  static String navTargetId(String route) => 'nav:$route';
}

enum _Section { dashboard, addEntry, categories, history, settings }

class _PopupObserver extends NavigatorObserver {
  final TutorialController controller;
  _PopupObserver(this.controller);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) controller._popupChanged(1);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) controller._popupChanged(-1);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) controller._popupChanged(-1);
  }
}

/// Идентификаторы подсвечиваемых элементов интерфейса.
abstract final class TutorialTargets {
  static const settingsCurrency = 'settings.currency';
  static const settingsPeriod = 'settings.period';
  static const settingsIncome = 'settings.income';
  static const settingsRemainder = 'settings.remainder';
  static const tabExpenses = 'categories.tab.expenses';
  static const tabSavings = 'categories.tab.savings';
  static const addSavings = 'categories.addSavings';
  static const addCategory = 'categories.addCategory';
  static const entryFirstInput = 'entry.firstInput';
  static const entrySave = 'entry.save';
}

/// Отмечает виджет как цель подсветки обучения.
class TutorialTarget extends StatefulWidget {
  final String id;
  final Widget child;

  const TutorialTarget({super.key, required this.id, required this.child});

  @override
  State<TutorialTarget> createState() => _TutorialTargetState();
}

class _TutorialTargetState extends State<TutorialTarget> {
  @override
  void initState() {
    super.initState();
    tutorialController.registerTarget(widget.id, this);
  }

  @override
  void didUpdateWidget(TutorialTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      tutorialController.unregisterTarget(oldWidget.id, this);
      tutorialController.registerTarget(widget.id, this);
    }
  }

  @override
  void dispose() {
    tutorialController.unregisterTarget(widget.id, this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Шаги обучения: валюта → период → доход → копилка → остаток дохода → категория → траты.
final tutorialController = TutorialController([
  TutorialStep(
    id: 'currency',
    route: '/settings',
    targetId: TutorialTargets.settingsCurrency,
    completeOn: TutorialEvent.currencyChosen,
    title: (l) => l.tutorialCurrencyTitle,
    body: (l) => l.tutorialCurrencyBody,
  ),
  TutorialStep(
    id: 'period',
    route: '/settings',
    targetId: TutorialTargets.settingsPeriod,
    completeOn: TutorialEvent.periodChosen,
    title: (l) => l.tutorialPeriodTitle,
    body: (l) => l.tutorialPeriodBody,
  ),
  TutorialStep(
    id: 'income',
    route: '/settings',
    targetId: TutorialTargets.settingsIncome,
    completeOn: TutorialEvent.incomeSet,
    skippable: true,
    title: (l) => l.tutorialIncomeTitle,
    body: (l) => l.tutorialIncomeBody,
  ),
  TutorialStep(
    id: 'savings',
    route: '/categories',
    categoriesTab: 1,
    targetId: TutorialTargets.addSavings,
    completeOn: TutorialEvent.savingsSaved,
    title: (l) => l.tutorialSavingsTitle,
    body: (l) => l.tutorialSavingsBody,
  ),
  TutorialStep(
    id: 'remainder',
    route: '/settings',
    targetId: TutorialTargets.settingsRemainder,
    completeOn: TutorialEvent.remainderChosen,
    skippable: true,
    include: (data) => data?.budgetSettings.hasIncome ?? false,
    title: (l) => l.tutorialRemainderTitle,
    body: (l) => l.tutorialRemainderBody,
  ),
  TutorialStep(
    id: 'category',
    route: '/categories',
    categoriesTab: 0,
    targetId: TutorialTargets.addCategory,
    completeOn: TutorialEvent.categorySaved,
    title: (l) => l.tutorialCategoryTitle,
    body: (l) => l.tutorialCategoryBody,
  ),
  TutorialStep(
    id: 'entryIntro',
    route: '/add_entry',
    targetId: TutorialTargets.entryFirstInput,
    title: (l) => l.tutorialEntryTitle,
    body: (l) => l.tutorialEntryBody,
  ),
  TutorialStep(
    id: 'entrySave',
    route: '/add_entry',
    targetId: TutorialTargets.entrySave,
    completeOn: TutorialEvent.entrySaved,
    title: (l) => l.tutorialSaveTitle,
    body: (l) => l.tutorialSaveBody,
  ),
  TutorialStep(
    id: 'done',
    route: '/dashboard',
    title: (l) => l.tutorialDoneTitle,
    body: (l) => l.tutorialDoneBody,
  ),
]);
