import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:material_ui/material_ui.dart';

import '../../platform/platform_style.dart';
import '../../theme/app_theme.dart';

/// Кнопка диалога. Порядок и вид кнопок диалог выбирает сам — по правилам платформы.
class DialogAction {
  final String label;

  /// Обработчик. У кнопки отмены без обработчика диалог просто закрывается.
  final VoidCallback? onPressed;

  /// Основное действие: акцентная кнопка, срабатывает по умолчанию.
  final bool primary;

  /// Удаление и другие необратимые действия — красным.
  final bool destructive;

  /// Отмена: у Apple — слева или внизу, в WinUI — последней.
  final bool cancel;

  const DialogAction(this.label, {this.onPressed, this.primary = false, this.destructive = false}) : cancel = false;

  const DialogAction.cancel(this.label, {this.onPressed})
      : primary = false,
        destructive = false,
        cancel = true;
}

/// Показывает диалог с переходом платформы: у Apple — появление с масштабом,
/// как у системных алертов, в остальных случаях — переход Material.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return switch (context.platformStyle) {
    PlatformStyle.apple =>
      showCupertinoDialog<T>(context: context, builder: builder, barrierDismissible: barrierDismissible),
    PlatformStyle.windows => showDialog<T>(
        context: context,
        builder: builder,
        barrierDismissible: barrierDismissible,
        // WinUI затемняет окно под ContentDialog слабее, чем Material.
        barrierColor: Colors.black.withValues(alpha: 0.3),
      ),
    PlatformStyle.material => showDialog<T>(context: context, builder: builder, barrierDismissible: barrierDismissible),
  };
}

/// Диалог, который выглядит по-своему на каждой платформе:
///
/// * Material — AlertDialog Material 3;
/// * Apple — системный алерт для простого вопроса, а для формы — карточка
///   с заголовком по центру и кнопками-плашками внизу;
/// * Windows — ContentDialog из WinUI: заголовок слева, кнопки на сером
///   подвале одинаковой ширины, основная — первой.
class AppDialog extends StatelessWidget {
  final String? title;
  final Widget content;
  final List<DialogAction> actions;

  /// Отступы содержимого. Списки задают маленькие боковые отступы — у строк свои.
  final EdgeInsets? contentPadding;

  /// Содержимое — только текст вопроса: у Apple это системный алерт.
  final bool _isMessage;

  const AppDialog({super.key, this.title, required this.content, this.actions = const [], this.contentPadding})
      : _isMessage = false;

  /// Короткий вопрос или предупреждение без полей ввода.
  AppDialog.message({super.key, required String this.title, required String message, required this.actions})
      : content = Text(message),
        contentPadding = null,
        _isMessage = true;

  static const _padding = 24.0;

  VoidCallback? _handler(BuildContext context, DialogAction action) =>
      action.onPressed ?? (action.cancel ? () => Navigator.of(context).pop() : null);

  @override
  Widget build(BuildContext context) {
    // Диалог выбора без кнопок закрывается касанием мимо него. На Apple и в Windows
    // так не принято — добавляем явную «Отмену».
    if (actions.isEmpty && context.platformStyle != PlatformStyle.material) {
      return AppDialog(
        title: title,
        content: content,
        contentPadding: contentPadding,
        actions: [DialogAction.cancel(MaterialLocalizations.of(context).cancelButtonLabel)],
      );
    }
    return switch (context.platformStyle) {
      PlatformStyle.material => _material(context),
      PlatformStyle.apple => _isMessage ? _appleAlert(context) : _appleForm(context),
      PlatformStyle.windows => _windows(context),
    };
  }

  // ---------- Material ----------

  Widget _material(BuildContext context) {
    final p = AppPalette.of(context);
    return AlertDialog(
      title: title == null ? null : Text(title!),
      content: content,
      contentPadding: contentPadding,
      actions: [
        for (final a in actions)
          a.primary
              ? FilledButton(
                  onPressed: _handler(context, a),
                  style: a.destructive ? FilledButton.styleFrom(backgroundColor: p.danger) : null,
                  child: Text(a.label),
                )
              : TextButton(
                  onPressed: _handler(context, a),
                  style: a.destructive ? TextButton.styleFrom(foregroundColor: p.danger) : null,
                  child: Text(a.label),
                ),
      ],
    );
  }

  // ---------- Apple ----------

  /// Простой вопрос — системный алерт. При трёх кнопках и больше они идут
  /// столбиком, и отмена по правилам Apple оказывается внизу.
  Widget _appleAlert(BuildContext context) {
    final ordered =
        actions.length > 2 ? [...actions.where((a) => !a.cancel), ...actions.where((a) => a.cancel)] : actions;
    return CupertinoAlertDialog(
      title: Text(title!),
      content: content,
      actions: [
        for (final a in ordered)
          CupertinoDialogAction(
            onPressed: _handler(context, a),
            isDefaultAction: a.primary,
            isDestructiveAction: a.destructive,
            child: Text(a.label),
          ),
      ],
    );
  }

  /// Форма: заголовок по центру, кнопки-плашки внизу. На iPhone кнопки делят
  /// ширину поровну, на Mac — стоят справа, а удаление уходит к левому краю.
  Widget _appleForm(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = context.isDesktop;
    final cp = contentPadding ?? const EdgeInsets.symmetric(horizontal: _padding);

    Widget button(DialogAction a, {bool expand = false}) {
      final scheme = theme.colorScheme;
      final p = AppPalette.of(context);
      final style = FilledButton.styleFrom(
        backgroundColor:
            a.primary ? (a.destructive ? p.danger : scheme.primary) : scheme.onSurface.withValues(alpha: 0.08),
        foregroundColor: a.primary
            ? (a.destructive ? Colors.white : scheme.onPrimary)
            : (a.destructive ? p.danger : scheme.onSurface),
        minimumSize: Size(desktop ? 80 : 64, desktop ? AppMetrics.buttonHeight : 48),
      );
      final b = FilledButton(onPressed: _handler(context, a), style: style, child: Text(a.label));
      return expand ? Expanded(child: b) : b;
    }

    Widget footer;
    if (desktop) {
      final extra = actions.where((a) => !a.primary && !a.cancel);
      footer = Row(
        children: [
          for (final a in extra) ...[button(a), const SizedBox(width: 8)],
          const Spacer(),
          for (final a in actions.where((a) => a.cancel)) ...[button(a), const SizedBox(width: 8)],
          for (final a in actions.where((a) => a.primary)) button(a),
        ],
      );
    } else if (actions.length <= 2) {
      footer = Row(
        children: [
          for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(width: 10), button(a, expand: true)],
        ],
      );
    } else {
      // Столбиком: основное действие сверху, отмена внизу.
      final ordered = [
        ...actions.where((a) => a.primary),
        ...actions.where((a) => !a.primary && !a.cancel),
        ...actions.where((a) => a.cancel),
      ];
      footer = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in ordered.indexed) ...[if (i > 0) const SizedBox(height: 8), button(a)],
        ],
      );
    }

    return Dialog(
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.dialog)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        // Ширину задаёт содержимое (как у AlertDialog: списки оборачивают в SizedBox с шириной).
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(_padding, desktop ? 20 : 24, _padding, 0),
                  child: Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: (desktop ? theme.textTheme.titleMedium : theme.textTheme.titleLarge)
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              SizedBox(height: title != null ? 16 : cp.top),
              Flexible(child: Padding(padding: EdgeInsets.only(left: cp.left, right: cp.right), child: content)),
              if (actions.isNotEmpty)
                Padding(padding: EdgeInsets.fromLTRB(desktop ? 20 : 16, 20, desktop ? 20 : 16, 16), child: footer)
              else
                const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Windows ----------

  /// ContentDialog из WinUI: слой с тонкой рамкой, заголовок 20 px, подвал
  /// с кнопками одинаковой ширины. Порядок WinUI: основная, дополнительная, отмена.
  Widget _windows(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = AppPalette.of(context);
    final cp = contentPadding ?? const EdgeInsets.symmetric(horizontal: _padding);
    final ordered = [
      ...actions.where((a) => a.primary),
      ...actions.where((a) => !a.primary && !a.cancel),
      ...actions.where((a) => a.cancel),
    ];

    Widget button(DialogAction a) {
      final onPressed = _handler(context, a);
      final child = Text(a.label, overflow: TextOverflow.ellipsis);
      if (a.primary) {
        return FilledButton(
          onPressed: onPressed,
          style:
              a.destructive ? FilledButton.styleFrom(backgroundColor: p.danger, foregroundColor: Colors.white) : null,
          child: child,
        );
      }
      return OutlinedButton(
        onPressed: onPressed,
        style: a.destructive ? OutlinedButton.styleFrom(foregroundColor: p.danger) : null,
        child: child,
      );
    }

    return Dialog(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShapes.dialog),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: ConstrainedBox(
        // Ширина ContentDialog в WinUI — от 320 до 548 px.
        constraints: const BoxConstraints(minWidth: 320, maxWidth: 548),
        // Ширину задаёт содержимое (как у AlertDialog: списки оборачивают в SizedBox с шириной).
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(_padding, _padding, _padding, 12),
                  child: Text(
                    title!,
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                )
              else
                SizedBox(height: cp.top),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: cp.left, right: cp.right, bottom: _padding),
                  child: DefaultTextStyle.merge(style: theme.textTheme.bodyMedium, child: content),
                ),
              ),
              if (ordered.isNotEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_padding),
                    child: Row(
                      children: [
                        for (final (i, a) in ordered.indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: button(a)),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Шторка снизу на телефоне и планшете, диалог на компьютере: на Mac и в Windows
/// панелей, выезжающих снизу окна, не бывает.
///
/// [builder] получает контроллер прокрутки шторки (на компьютере — `null`).
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, ScrollController? scrollController) builder,
  double maxWidth = 640,
  bool draggable = false,
  String? closeTooltip,
}) {
  if (context.isDesktop) {
    return showAppDialog<T>(
      context: context,
      builder: (dialogContext) => _SheetDialog(
        maxWidth: maxWidth,
        closeTooltip: closeTooltip ?? MaterialLocalizations.of(dialogContext).closeButtonTooltip,
        child: builder(dialogContext, null),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: maxWidth),
    builder: (sheetContext) => draggable
        ? DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            maxChildSize: 0.95,
            builder: (context, controller) => builder(context, controller),
          )
        : builder(sheetContext, null),
  );
}

class _SheetDialog extends StatelessWidget {
  final double maxWidth;
  final String closeTooltip;
  final Widget child;

  const _SheetDialog({required this.maxWidth, required this.closeTooltip, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final windows = context.platformStyle == PlatformStyle.windows;
    final height = MediaQuery.sizeOf(context).height;
    return Dialog(
      backgroundColor: windows ? scheme.surface : scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShapes.dialog),
        side: windows ? BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)) : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: math.min(height * 0.85, 760)),
        child: Stack(
          children: [
            Padding(padding: const EdgeInsets.only(top: 24), child: child),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: closeTooltip,
                iconSize: 20,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
