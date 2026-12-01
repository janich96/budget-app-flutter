import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';
import '../../../features/onboarding/tutorial/tutorial_controller.dart';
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
    final l10n = AppLocalizations.of(context);
    final destinations = [
      _Destination(_Tab.dashboard, Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l10n.dashboard),
      _Destination(_Tab.history, Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.history),
      _Destination(_Tab.categories, Icons.donut_large_outlined, Icons.donut_large_rounded, l10n.categories),
      _Destination(_Tab.settings, Icons.tune_outlined, Icons.tune_rounded, l10n.settings),
    ];

    // navigationShell — IndexedStack веток; его нельзя пересоздавать, иначе вкладки теряют состояние.
    final Widget body = navigationShell;

    if (context.isCompact) {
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

    return Scaffold(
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
            ),
            Expanded(child: body),
          ],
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

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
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
    final color = selected ? Theme.of(context).colorScheme.primary : p.muted;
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
              color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(selected ? destination.selectedIcon : destination.icon, color: color, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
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
    final p = AppPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: PressScale(
        scale: 0.9,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: p.brand,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: p.brandGradient.last.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 4)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 54,
                height: 46,
                child: Icon(selected ? Icons.edit_note_rounded : Icons.add_rounded, color: Colors.white, size: 28),
              ),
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

  const _SideBar({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.extended,
    required this.addLabel,
    required this.appName,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final theme = Theme.of(context);

    return Container(
      width: extended ? 248 : 96,
      decoration: BoxDecoration(
        color: p.card,
        border: Border(right: BorderSide(color: p.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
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
              child: GradientButton(label: addLabel, icon: Icons.add_rounded, onPressed: () => onSelect(_Tab.add)),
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
                onTap: () => onSelect(d.index),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  const _SideItem({required this.destination, required this.selected, required this.extended, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final color = selected ? primary : p.muted;
    final icon = Icon(selected ? destination.selectedIcon : destination.icon, color: color, size: 22);
    final label = Text(
      destination.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: selected ? null : p.muted),
    );

    return Tooltip(
      message: extended ? '' : destination.label,
      child: PressScale(
        scale: 0.97,
        child: Material(
          color: selected ? primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: extended ? 14 : 8, vertical: 12),
              child: extended
                  ? Row(children: [icon, const SizedBox(width: 14), Expanded(child: label)])
                  : Column(children: [
                      icon,
                      const SizedBox(height: 4),
                      DefaultTextStyle.merge(style: const TextStyle(fontSize: 11), child: label),
                    ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Логотип: кошелёк на фирменном градиенте.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: p.brand,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
              color: p.brandGradient.first.withValues(alpha: 0.3),
              blurRadius: size * 0.4,
              offset: Offset(0, size * 0.08))
        ],
      ),
      child: Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}
