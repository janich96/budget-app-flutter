import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../platform/platform_style.dart';
import '../../platform/window_effects.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';
import '../../../features/onboarding/tutorial/tutorial_controller.dart';
import '../widgets/desktop_commands.dart';
import '../widgets/ui.dart';

/// Индексы веток роутера (см. app_router.dart).
abstract final class _Tab {
  static const dashboard = 0;
  static const add = 1;
  static const categories = 2;
  static const history = 3;
  static const settings = 4;

  static const _routes = ['/dashboard', '/add_entry', '/categories', '/history', '/settings'];

  /// Цель подсветки обучения для кнопки навигации.
  static String target(int index) => TutorialController.navTargetId(_routes[index]);
}

class _Destination {
  final int index;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _Destination(this.index, this.icon, this.selectedIcon, this.label);
}

/// Каркас приложения: нижняя панель с центральной кнопкой «+» на телефоне
/// и боковое меню на планшете и компьютере.
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  void _go(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    // «Назад» на Android с любой вкладки сначала возвращает на главную, как принято
    // в Android; выход из приложения — только с неё (тогда виден предпросмотр рабочего стола).
    return PopScope(
      canPop: navigationShell.currentIndex == _Tab.dashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_Tab.dashboard);
      },
      child: _commands(context),
    );
  }

  Widget _commands(BuildContext context) {
    // Строка меню на macOS и сочетания клавиш на компьютере.
    return DesktopCommands(
      onNewExpense: () => _go(_Tab.add),
      onDashboard: () => _go(_Tab.dashboard),
      onHistory: () => _go(_Tab.history),
      onCategories: () => _go(_Tab.categories),
      onSettings: () => _go(_Tab.settings),
      child: _layout(context),
    );
  }

  Widget _layout(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [
      _Destination(_Tab.dashboard, Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l10n.dashboard),
      _Destination(_Tab.history, Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.history),
      _Destination(_Tab.categories, Icons.donut_large_outlined, Icons.donut_large_rounded, l10n.categories),
      _Destination(_Tab.settings, Icons.tune_outlined, Icons.tune_rounded, l10n.settings),
    ];

    // navigationShell — IndexedStack веток; его нельзя пересоздавать, иначе вкладки теряют состояние.
    final Widget body = navigationShell;
    final style = context.platformStyle;

    if (context.isCompact) {
      if (style == PlatformStyle.apple) {
        // iPhone: стеклянная капсула поверх контента, контент прокручивается под ней.
        return Scaffold(
          extendBody: true,
          body: SafeArea(bottom: false, child: body),
          bottomNavigationBar: _GlassTabBar(
            destinations: destinations,
            currentIndex: navigationShell.currentIndex,
            onSelect: _go,
            addLabel: l10n.addExpense,
          ),
        );
      }
      return Scaffold(
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: _BottomBar(
          destinations: destinations,
          currentIndex: navigationShell.currentIndex,
          onSelect: _go,
          addLabel: l10n.addExpense,
        ),
      );
    }

    return ValueListenableBuilder<bool>(
      valueListenable: WindowEffects.translucent,
      builder: (context, translucent, _) {
        Widget content = body;
        if (style == PlatformStyle.windows) {
          // WinUI: область контента — отдельный слой со скруглённым верхним левым углом.
          final scheme = Theme.of(context).colorScheme;
          content = Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8)),
              border: Border(
                top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                left: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
              ),
            ),
            child: body,
          );
        }
        return Scaffold(
          // С материалом окна (Mica, вибрация macOS) фон под боковым меню прозрачный.
          backgroundColor: translucent ? Colors.transparent : null,
          body: SafeArea(
            child: Row(
              children: [
                _SideBar(
                  destinations: destinations,
                  currentIndex: navigationShell.currentIndex,
                  onSelect: _go,
                  extended: context.isExpanded,
                  addLabel: l10n.addExpense,
                  appName: l10n.appName,
                  style: style,
                  translucent: translucent,
                ),
                Expanded(child: content),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Нижнее меню iPhone в духе Liquid Glass: плавающая стеклянная капсула с разделами
/// и отдельная круглая кнопка «+». Под стеклом видно размытый контент.
class _GlassTabBar extends StatelessWidget {
  final List<_Destination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final String addLabel;

  const _GlassTabBar({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.addLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 16),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            Expanded(
              child: _Glass(
                radius: 32,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    children: [
                      for (final d in destinations)
                        Expanded(
                          child: TutorialTarget(
                            id: _Tab.target(d.index),
                            child: _GlassItem(
                              destination: d,
                              selected: currentIndex == d.index,
                              onTap: () => onSelect(d.index),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            TutorialTarget(
              id: _Tab.target(_Tab.add),
              child: Tooltip(
                message: addLabel,
                child: PressScale(
                  scale: 0.9,
                  child: _Glass(
                    radius: 32,
                    tint: scheme.primary,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => onSelect(_Tab.add),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(
                            currentIndex == _Tab.add ? Icons.edit_note_rounded : Icons.add_rounded,
                            color: scheme.onPrimary,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Стекло: размытие и насыщение того, что под ним, полупрозрачная заливка,
/// светлый край и мягкая тень.
class _Glass extends StatelessWidget {
  final double radius;
  final Color? tint;
  final Widget child;

  const _Glass({required this.radius, required this.child, this.tint});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final base = tint ?? scheme.surface;
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.35 : 0.14), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: tint != null
                    ? [base.withValues(alpha: 0.95), base.withValues(alpha: 0.82)]
                    : [base.withValues(alpha: dark ? 0.62 : 0.72), base.withValues(alpha: dark ? 0.48 : 0.5)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0.6)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  const _GlassItem({required this.destination, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurface;
    return PressScale(
      scale: 0.92,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: AppMotion.spatial.duration,
            curve: AppMotion.spatial,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: selected ? scheme.surface.withValues(alpha: 0.85) : Colors.transparent,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? destination.selectedIcon : destination.icon, color: color, size: 24),
                const SizedBox(height: 2),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final List<_Destination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final String addLabel;

  const _BottomBar({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.addLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget item(_Destination d) => Expanded(
          child: TutorialTarget(
            id: _Tab.target(d.index),
            child: _NavItem(destination: d, selected: currentIndex == d.index, onTap: () => onSelect(d.index)),
          ),
        );

    return ColoredBox(
      color: p.card,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              item(destinations[0]),
              item(destinations[1]),
              Expanded(
                child: Center(
                  child: TutorialTarget(
                    id: _Tab.target(_Tab.add),
                    child: _AddButton(
                      selected: currentIndex == _Tab.add,
                      tooltip: addLabel,
                      onTap: () => onSelect(_Tab.add),
                    ),
                  ),
                ),
              ),
              item(destinations[2]),
              item(destinations[3]),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.destination, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.onSecondaryContainer : p.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: AppMotion.spatial.duration,
            curve: AppMotion.spatial,
            padding: EdgeInsets.symmetric(horizontal: selected ? 18 : 14, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? scheme.secondaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(selected ? destination.selectedIcon : destination.icon, color: color, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? scheme.onSurface : p.muted,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  const _AddButton({required this.selected, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: PressScale(
        scale: 0.9,
        // FAB основного цвета; на открытой вкладке скругляется сильнее.
        child: Material(
          color: scheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(selected ? 24 : 16)),
          child: InkWell(
            onTap: onTap,
            customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(selected ? 24 : 16)),
            child: SizedBox(
              width: 56,
              height: 52,
              child: Icon(selected ? Icons.edit_note_rounded : Icons.add_rounded, color: scheme.onPrimary, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideBar extends StatelessWidget {
  final List<_Destination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool extended;
  final String addLabel;
  final String appName;
  final PlatformStyle style;
  final bool translucent;

  const _SideBar({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.extended,
    required this.addLabel,
    required this.appName,
    required this.style,
    required this.translucent,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final theme = Theme.of(context);

    final windows = style == PlatformStyle.windows;
    return Container(
      width: extended ? (windows ? 280 : 248) : (windows ? 72 : 96),
      color: translucent ? Colors.transparent : (windows ? theme.colorScheme.surfaceContainerLow : p.card),
      padding: EdgeInsets.symmetric(horizontal: windows ? 6 : 14, vertical: windows ? 12 : 20),
      child: Column(
        crossAxisAlignment: extended ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: extended ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              const AppLogo(size: 40),
              if (extended) ...[
                const SizedBox(width: 12),
                Expanded(child: Text(appName, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
              ],
            ],
          ),
          const SizedBox(height: 28),
          if (extended)
            TutorialTarget(
              id: _Tab.target(_Tab.add),
              child: PrimaryButton(label: addLabel, icon: Icons.add_rounded, onPressed: () => onSelect(_Tab.add)),
            )
          else
            TutorialTarget(
              id: _Tab.target(_Tab.add),
              child: _AddButton(selected: currentIndex == _Tab.add, tooltip: addLabel, onTap: () => onSelect(_Tab.add)),
            ),
          const SizedBox(height: 24),
          for (final d in destinations) ...[
            TutorialTarget(
              id: _Tab.target(d.index),
              child: _SideItem(
                destination: d,
                selected: currentIndex == d.index,
                extended: extended,
                style: style,
                onTap: () => onSelect(d.index),
              ),
            ),
            SizedBox(height: windows ? 4 : 6),
          ],
        ],
      ),
    );
  }
}

/// Пункт бокового меню. Material — «пилюля» тонального цвета; macOS — компактная
/// строка как в боковой панели Finder; Windows — как в NavigationView: лёгкая
/// подсветка и цветная полоска слева у выбранного пункта.
class _SideItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final bool extended;
  final PlatformStyle style;
  final VoidCallback onTap;

  const _SideItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = AppPalette.of(context);

    final (radius, selectedColor, vertical) = switch (style) {
      PlatformStyle.material => (28.0, scheme.secondaryContainer, 12.0),
      PlatformStyle.apple => (8.0, scheme.primary.withValues(alpha: 0.16), 8.0),
      PlatformStyle.windows => (4.0, scheme.onSurface.withValues(alpha: 0.06), 10.0),
    };
    final windows = style == PlatformStyle.windows;
    final iconColor = selected ? (windows ? scheme.primary : scheme.onSecondaryContainer) : p.muted;
    final icon = Icon(selected ? destination.selectedIcon : destination.icon, color: iconColor, size: 22);
    final label = Text(
      destination.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (windows || style == PlatformStyle.apple ? theme.textTheme.bodyMedium : theme.textTheme.labelLarge)
          ?.copyWith(color: selected || windows ? scheme.onSurface : p.muted),
    );
    final borderRadius = BorderRadius.circular(radius);

    Widget item = Material(
      color: selected ? selectedColor : Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: extended ? 14 : 8, vertical: vertical),
          child: extended
              ? Row(children: [icon, const SizedBox(width: 14), Expanded(child: label)])
              : windows
                  ? Center(child: icon)
                  : Column(children: [
                      icon,
                      const SizedBox(height: 4),
                      DefaultTextStyle.merge(style: const TextStyle(fontSize: 11), child: label),
                    ]),
        ),
      ),
    );
    if (windows) {
      // Полоска выбранного пункта, как в NavigationView WinUI.
      item = Stack(
        alignment: Alignment.centerLeft,
        children: [
          item,
          AnimatedContainer(
            duration: AppMotion.spatialFast.duration,
            curve: AppMotion.spatialFast,
            width: 3,
            height: selected ? 16 : 0,
            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      );
    } else {
      item = PressScale(scale: 0.97, child: item);
    }
    return Tooltip(message: extended ? '' : destination.label, child: item);
  }
}

/// Логотип: кошелёк на фирменном градиенте.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(size * 0.3)),
      child: Icon(Icons.account_balance_wallet_rounded, color: scheme.onPrimary, size: size * 0.55),
    );
  }
}
