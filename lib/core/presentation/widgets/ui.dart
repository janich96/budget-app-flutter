import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../theme/motion.dart';

export 'expressive.dart' show CategoryAvatar, ProgressBar, RingProgress, ScallopBorder;

/// Ширины экрана, на которых меняется раскладка.
extension Breakpoints on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Телефон: нижняя панель навигации, одна колонка.
  bool get isCompact => screenWidth < 640;

  /// Большой экран: боковое меню с подписями, несколько колонок.
  bool get isExpanded => screenWidth >= 1100;
}

/// Ограничивает ширину содержимого и задаёт отступы страницы,
/// чтобы на широком мониторе контент не растягивался на весь экран.
class PageBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const PageBody({super.key, required this.child, this.maxWidth = 1180});

  static EdgeInsets padding(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: context.isCompact ? 16 : 28, vertical: 8);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Заголовок экрана в стиле приложения (вместо стандартного AppBar).
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;

  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.leading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(context.isCompact ? 20 : 28, 16, context.isCompact ? 12 : 20, 8),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!,
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppPalette.of(context).muted)),
                  ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Базовая карточка: фон, скругление и тонкая рамка.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
    this.gradient,
    this.radius = AppTheme.radius,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final borderRadius = BorderRadius.circular(radius);
    final card = Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: gradient == null ? (color ?? p.card) : null,
          gradient: gradient,
          borderRadius: borderRadius,
          border: gradient == null ? Border.all(color: p.border) : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return onTap == null ? card : PressScale(scale: 0.98, child: card);
  }
}

/// Яркая карточка с градиентом, мягким свечением и декоративными кругами.
class HeroCard extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final EdgeInsetsGeometry padding;

  const HeroCard({super.key, required this.child, this.colors, this.padding = const EdgeInsets.all(24)});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final gradientColors = colors ?? p.brandGradient;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -70,
              child: _Circle(size: 200, color: Colors.white.withValues(alpha: 0.12)),
            ),
            Positioned(
              right: 50,
              bottom: -90,
              child: _Circle(size: 160, color: Colors.white.withValues(alpha: 0.08)),
            ),
            Padding(
                padding: padding,
                child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: child)),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;
  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

/// Основная кнопка с фирменным градиентом.
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  const GradientButton({super.key, required this.label, this.icon, this.onPressed, this.expand = true});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final enabled = onPressed != null;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 10)],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white, fontSize: 15),
          ),
        ),
      ],
    );
    return PressScale(
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: p.brand,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              if (enabled)
                BoxShadow(
                    color: p.brandGradient.last.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onPressed,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16), child: content),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12, top: 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Пустое состояние с иконкой, текстом и необязательной кнопкой.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({super.key, required this.icon, required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: [
                p.brandGradient.first.withValues(alpha: 0.22),
                p.brandGradient.last.withValues(alpha: 0.12),
              ]),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 30),
          ),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.muted)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            GradientButton(label: actionLabel!, onPressed: onAction, expand: false, icon: Icons.add_rounded),
          ],
        ],
      ),
    );
  }
}

/// Раскладывает карточки сеткой: число колонок зависит от доступной ширины.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  const ResponsiveGrid({super.key, required this.children, this.minItemWidth = 300, this.spacing = 16});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = math.max(1, ((constraints.maxWidth + spacing) / (minItemWidth + spacing)).floor());
        final itemWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [for (final child in children) SizedBox(width: itemWidth, child: child)],
        );
      },
    );
  }
}

/// Плашка с цветным фоном для коротких меток и сумм.
class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool onGradient;

  const Pill({super.key, required this.text, required this.color, this.icon, this.onGradient = false});

  @override
  Widget build(BuildContext context) {
    final bg = onGradient ? Colors.white.withValues(alpha: 0.18) : color.withValues(alpha: 0.14);
    final fg = onGradient ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700).tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// Прокручиваемый список внутри диалога или шторки.
///
/// Фон выбранного элемента и эффекты наведения/нажатия рисуются на ближайшем
/// Material. Без своего Material это был бы фон диалога, и подсветка уехавшего
/// при прокрутке элемента оставалась бы видна за заголовком и полем поиска.
/// Здесь она рисуется на Material списка и обрезается по его границам.
class ClippedList extends StatelessWidget {
  final Widget child;

  const ClippedList({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRect(child: Material(type: MaterialType.transparency, child: child));
  }
}
