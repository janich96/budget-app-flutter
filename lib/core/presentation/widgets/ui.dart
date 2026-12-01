import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../platform/platform_style.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';

import 'expressive.dart';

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
                Text(title, style: theme.textTheme.headlineMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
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
  final double? radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
    this.gradient,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final borderRadius = BorderRadius.circular(radius ?? AppShapes.card);
    final card = Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: gradient == null ? (color ?? p.card) : null,
          gradient: gradient,
          borderRadius: borderRadius,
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

/// Главная карточка: сплошной основной цвет с декоративными волнистыми фигурами
/// Material 3 Expressive.
class HeroCard extends StatelessWidget {
  final Widget child;

  /// Цвет карточки; по умолчанию — основной цвет темы.
  final List<Color>? colors;
  final EdgeInsetsGeometry padding;

  const HeroCard({super.key, required this.child, this.colors, this.padding = const EdgeInsets.all(24)});

  /// Фон главной карточки: в светлой теме — основной цвет, в тёмной — его
  /// контейнер (светлый основной цвет тёмной темы слишком ярок для большой площади).
  static Color background(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return scheme.brightness == Brightness.dark ? scheme.primaryContainer : scheme.primary;
  }

  /// Цвет текста и иконок на главной карточке.
  static Color foreground(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return scheme.brightness == Brightness.dark ? scheme.onPrimaryContainer : scheme.onPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final color = colors?.first ?? background(context);
    final onColor = colors == null
        ? foreground(context)
        : (ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : Colors.black);
    final decor = Color.lerp(color, onColor, 0.12)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppShapes.hero),
      child: ColoredBox(
        color: color,
        child: Stack(
          children: [
            Positioned(
              right: -70,
              top: -80,
              child: _Decor(size: 230, color: decor, shape: ScallopBorder.sunny),
            ),
            Positioned(
              right: 80,
              bottom: -64,
              child: _Decor(size: 120, color: decor.withValues(alpha: 0.7), shape: ScallopBorder.clover),
            ),
            Padding(
              padding: padding,
              child: DefaultTextStyle.merge(style: TextStyle(color: onColor), child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _Decor extends StatelessWidget {
  final double size;
  final Color color;
  final ShapeBorder shape;
  const _Decor({required this.size, required this.color, required this.shape});

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: ShapeDecoration(color: color, shape: shape));
}

/// Основная кнопка: «пилюля» основного цвета, при нажатии пружинит.
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  const PrimaryButton({super.key, required this.label, this.icon, this.onPressed, this.expand = true});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    // На компьютере с Apple или Windows кнопка плотная, как системная.
    final dense = AppShapes.desktop && context.platformStyle != PlatformStyle.material;
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size(64, AppMetrics.primaryButtonHeight),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: dense ? 0 : 16),
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: dense ? AppMetrics.buttonFontSize : 16),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: dense ? 18 : 22), SizedBox(width: dense ? 8 : 10)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
    return PressScale(enabled: enabled, child: button);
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
            width: 72,
            height: 72,
            decoration:
                ShapeDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: ScallopBorder.cookie),
            child: Icon(icon, color: Theme.of(context).colorScheme.onPrimaryContainer, size: 32),
          ),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.muted)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            PrimaryButton(label: actionLabel!, onPressed: onAction, expand: false, icon: Icons.add_rounded),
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
    final on = HeroCard.foreground(context);
    final bg = onGradient ? on.withValues(alpha: 0.16) : color.withValues(alpha: 0.14);
    final fg = onGradient ? on : color;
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

/// Сгруппированный список Material 3 Expressive: элементы разделены тонкими
/// зазорами, сильно скруглены только внешние углы группы.
class GroupedList extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry itemPadding;
  final Color? color;

  const GroupedList({
    super.key,
    required this.children,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.color,
  });

  static double get outer => AppShapes.groupOuter;
  static double get inner => AppShapes.groupInner;

  static BorderRadius radiusFor(int index, int count) {
    final first = index == 0;
    final last = index == count - 1;
    return BorderRadius.vertical(
      top: Radius.circular(first ? outer : inner),
      bottom: Radius.circular(last ? outer : inner),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill =
        color ?? (scheme.brightness == Brightness.dark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 3),
          DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: radiusFor(i, children.length)),
            child: Padding(padding: itemPadding, child: child),
          ),
        ],
      ],
    );
  }
}
