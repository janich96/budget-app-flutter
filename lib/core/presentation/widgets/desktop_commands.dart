import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../platform/platform_style.dart';

/// Команды приложения для компьютера.
///
/// * macOS — системная строка меню (приложение, Файл, Правка, Вид, Окно)
///   с привычными сочетаниями ⌘N, ⌘1–⌘3, ⌘,.
/// * Windows и Linux — те же сочетания с Ctrl.
/// * Телефоны и браузер — ничего: в браузере эти сочетания заняты им самим.
class DesktopCommands extends StatefulWidget {
  final VoidCallback onNewExpense;
  final VoidCallback onDashboard;
  final VoidCallback onHistory;
  final VoidCallback onCategories;
  final VoidCallback onSettings;
  final Widget child;

  const DesktopCommands({
    super.key,
    required this.onNewExpense,
    required this.onDashboard,
    required this.onHistory,
    required this.onCategories,
    required this.onSettings,
    required this.child,
  });

  @override
  State<DesktopCommands> createState() => _DesktopCommandsState();
}

class _DesktopCommandsState extends State<DesktopCommands> {
  ModalRoute<Object?>? _route;

  /// На macOS сочетания обрабатывает строка меню, здесь — только Windows и Linux.
  bool get _usesKeyHandler => isNativeDesktop && !isNativeMacOS;

  @override
  void initState() {
    super.initState();
    if (_usesKeyHandler) HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    if (_usesKeyHandler) HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  /// Сочетания работают, только пока каркас — верхний экран: поверх открытого
  /// диалога или отдельной страницы переключать вкладки нельзя.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !(_route?.isCurrent ?? true)) return false;
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.isControlPressed || keyboard.isAltPressed || keyboard.isShiftPressed || keyboard.isMetaPressed) {
      return false;
    }
    final command = switch (event.logicalKey) {
      LogicalKeyboardKey.keyN => widget.onNewExpense,
      LogicalKeyboardKey.digit1 => widget.onDashboard,
      LogicalKeyboardKey.digit2 => widget.onHistory,
      LogicalKeyboardKey.digit3 => widget.onCategories,
      LogicalKeyboardKey.comma => widget.onSettings,
      _ => null,
    };
    if (command == null) return false;
    command();
    return true;
  }

  static List<PlatformMenuItem> _provided(List<PlatformProvidedMenuItemType> types) => [
        for (final type in types)
          if (PlatformProvidedMenuItem.hasMenu(type)) PlatformProvidedMenuItem(type: type),
      ];

  @override
  Widget build(BuildContext context) {
    if (!isNativeMacOS) return widget.child;
    final l10n = AppLocalizations.of(context);
    const cause = SelectionChangedCause.keyboard;

    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: l10n.appName,
          menus: [
            ..._provided([PlatformProvidedMenuItemType.about]),
            PlatformMenuItemGroup(members: [
              PlatformMenuItem(
                label: '${l10n.settings}…',
                shortcut: const SingleActivator(LogicalKeyboardKey.comma, meta: true),
                onSelected: widget.onSettings,
              ),
            ]),
            PlatformMenuItemGroup(members: _provided([PlatformProvidedMenuItemType.servicesSubmenu])),
            PlatformMenuItemGroup(
              members: _provided([
                PlatformProvidedMenuItemType.hide,
                PlatformProvidedMenuItemType.hideOtherApplications,
                PlatformProvidedMenuItemType.showAllApplications,
              ]),
            ),
            PlatformMenuItemGroup(members: _provided([PlatformProvidedMenuItemType.quit])),
          ],
        ),
        PlatformMenu(
          label: l10n.menuFile,
          menus: [
            PlatformMenuItem(
              label: l10n.addExpense,
              shortcut: const SingleActivator(LogicalKeyboardKey.keyN, meta: true),
              onSelected: widget.onNewExpense,
            ),
          ],
        ),
        // Своя строка меню заменяет стандартную, поэтому «Правку» собираем сами:
        // команды уходят в поле ввода, на котором фокус.
        PlatformMenu(
          label: l10n.menuEdit,
          menus: [
            PlatformMenuItemGroup(members: [
              PlatformMenuItem(
                label: l10n.menuUndo,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
                onSelectedIntent: const UndoTextIntent(cause),
              ),
              PlatformMenuItem(
                label: l10n.menuRedo,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true),
                onSelectedIntent: const RedoTextIntent(cause),
              ),
            ]),
            PlatformMenuItemGroup(members: [
              PlatformMenuItem(
                label: l10n.menuCut,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyX, meta: true),
                onSelectedIntent: const CopySelectionTextIntent.cut(cause),
              ),
              PlatformMenuItem(
                label: l10n.menuCopy,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyC, meta: true),
                onSelectedIntent: CopySelectionTextIntent.copy,
              ),
              PlatformMenuItem(
                label: l10n.menuPaste,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyV, meta: true),
                onSelectedIntent: const PasteTextIntent(cause),
              ),
              PlatformMenuItem(
                label: l10n.menuSelectAll,
                shortcut: const SingleActivator(LogicalKeyboardKey.keyA, meta: true),
                onSelectedIntent: const SelectAllTextIntent(cause),
              ),
            ]),
          ],
        ),
        PlatformMenu(
          label: l10n.menuView,
          menus: [
            PlatformMenuItemGroup(members: [
              PlatformMenuItem(
                label: l10n.dashboard,
                shortcut: const SingleActivator(LogicalKeyboardKey.digit1, meta: true),
                onSelected: widget.onDashboard,
              ),
              PlatformMenuItem(
                label: l10n.history,
                shortcut: const SingleActivator(LogicalKeyboardKey.digit2, meta: true),
                onSelected: widget.onHistory,
              ),
              PlatformMenuItem(
                label: l10n.categories,
                shortcut: const SingleActivator(LogicalKeyboardKey.digit3, meta: true),
                onSelected: widget.onCategories,
              ),
            ]),
            PlatformMenuItemGroup(members: _provided([PlatformProvidedMenuItemType.toggleFullScreen])),
          ],
        ),
        PlatformMenu(
          label: l10n.menuWindow,
          menus: [
            ..._provided([
              PlatformProvidedMenuItemType.minimizeWindow,
              PlatformProvidedMenuItemType.zoomWindow,
            ]),
            PlatformMenuItemGroup(members: _provided([PlatformProvidedMenuItemType.arrangeWindowsInFront])),
          ],
        ),
      ],
      child: widget.child,
    );
  }
}
