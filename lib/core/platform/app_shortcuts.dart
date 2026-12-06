import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:quick_actions/quick_actions.dart';

import '../l10n/app_localizations.dart';
import '../router/app_router.dart';

/// Быстрые действия на значке приложения (долгое нажатие на Android и iPhone):
/// «Новая трата» и «История». Названия — на языке приложения и меняются вместе с ним.
///
/// Если вход ещё не выполнен, экран откроется сразу после входа (см. [appRouter]).
class AppShortcuts extends StatefulWidget {
  final Widget child;

  const AppShortcuts({super.key, required this.child});

  static bool get isSupported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Тип действия → экран. Типы хранит система, поэтому их не переименовываем.
  static const routes = {
    'add_expense': '/add_entry',
    'history': '/history',
  };

  @override
  State<AppShortcuts> createState() => _AppShortcutsState();
}

class _AppShortcutsState extends State<AppShortcuts> {
  static const _quickActions = QuickActions();
  AppLanguage? _language;

  @override
  void initState() {
    super.initState();
    if (!AppShortcuts.isSupported) return;
    // Вызывается и при запуске приложения из действия, и когда оно уже открыто.
    _quickActions.initialize((type) {
      final route = AppShortcuts.routes[type];
      if (route != null) appRouter.go(route);
    }).catchError((Object e) => debugPrint('Quick actions: $e'));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppShortcuts.isSupported) return;
    final l10n = AppLocalizations.of(context);
    if (l10n.language == _language) return;
    _language = l10n.language;
    // Значки: drawable на Android (android/app/src/phone/res), картинки в Assets.xcassets на iOS.
    _quickActions.setShortcutItems([
      ShortcutItem(type: 'add_expense', localizedTitle: l10n.newExpense, icon: 'ic_shortcut_add'),
      ShortcutItem(type: 'history', localizedTitle: l10n.history, icon: 'ic_shortcut_history'),
    ]).catchError((Object e) => debugPrint('Quick actions: $e'));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
