import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/platform_style.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';

/// Смысл сообщения: от него зависят значок и цвет.
enum NoticeKind { info, success, error }

/// Короткое сообщение о результате действия, по правилам платформы
/// (успех и ошибка ещё и с вибрацией):
///
/// * Material — SnackBar внизу экрана;
/// * Apple — баннер сверху (на iPhone — стеклянная капсула), как системные
///   уведомления: всплывающих плашек снизу у Apple нет;
/// * Windows — InfoBar из WinUI сверху: цветной значок важности, текст, кнопка, крестик.
void showAppNotice(
  BuildContext context,
  String message, {
  NoticeKind kind = NoticeKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  // Итог действия ощущается рукой, как в системных приложениях: на iPhone —
  // UINotificationFeedbackGenerator, на Android — CONFIRM и REJECT. На компьютерах ничего.
  switch (kind) {
    case NoticeKind.success:
      HapticFeedback.successNotification();
    case NoticeKind.error:
      HapticFeedback.errorNotification();
    case NoticeKind.info:
      break;
  }
  if (context.platformStyle == PlatformStyle.material) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: kind == NoticeKind.error ? Theme.of(context).colorScheme.error : null,
        action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ));
    return;
  }
  AppNoticeHost._of(context)?._show(_Notice(message, kind, actionLabel, onAction));
}

class _Notice {
  final String message;
  final NoticeKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _Notice(this.message, this.kind, this.actionLabel, this.onAction);
}

/// Слой для сообщений [showAppNotice] у Apple и в Windows. Ставится над навигатором
/// (в `MaterialApp.builder`), чтобы сообщение пережило смену экрана.
class AppNoticeHost extends StatefulWidget {
  final Widget child;
  const AppNoticeHost({super.key, required this.child});

  static _AppNoticeHostState? _of(BuildContext context) => context.findAncestorStateOfType<_AppNoticeHostState>();

  @override
  State<AppNoticeHost> createState() => _AppNoticeHostState();
}

class _AppNoticeHostState extends State<AppNoticeHost> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.spatial.duration,
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: AppMotion.spatial, reverseCurve: Curves.easeInCubic);
  _Notice? _notice;
  Timer? _timer;

  void _show(_Notice notice) {
    setState(() => _notice = notice);
    _controller.forward(from: 0);
    _startTimer();
  }

  /// С кнопкой «Отменить» сообщение висит дольше — чтобы успеть нажать.
  void _startTimer() {
    _timer?.cancel();
    final notice = _notice;
    if (notice == null) return;
    _timer = Timer(Duration(seconds: notice.actionLabel == null ? 4 : 6), _dismiss);
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    final notice = _notice;
    await _controller.reverse();
    if (mounted && identical(_notice, notice)) setState(() => _notice = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    return Stack(
      children: [
        widget.child,
        if (notice != null)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 16,
            right: 16,
            child: Align(
              alignment: Alignment.topCenter,
              child: MouseRegion(
                // Пока курсор над сообщением, оно не исчезает.
                onEnter: (_) => _timer?.cancel(),
                onExit: (_) => _startTimer(),
                child: AnimatedBuilder(
                  animation: _curve,
                  builder: (context, child) => Opacity(
                    opacity: _curve.value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, (1 - _curve.value) * -24),
                      child: Transform.scale(scale: 0.9 + 0.1 * _curve.value, child: child),
                    ),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: switch (context.platformStyle) {
                        PlatformStyle.windows => _InfoBar(notice: notice, onClose: _dismiss),
                        _ => _AppleBanner(notice: notice, onClose: _dismiss),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Баннер Apple: полупрозрачная размытая плашка со значком, текстом и действием.
/// На iPhone — капсула, на Mac — скруглённый прямоугольник поменьше.
class _AppleBanner extends StatelessWidget {
  final _Notice notice;
  final VoidCallback onClose;
  const _AppleBanner({required this.notice, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = AppPalette.of(context);
    final desktop = context.isDesktop;
    final dark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(desktop ? 12 : 999);
    final (icon, color) = switch (notice.kind) {
      NoticeKind.success => (Icons.check_circle_rounded, p.success),
      NoticeKind.error => (Icons.error_rounded, p.danger),
      NoticeKind.info => (Icons.info_rounded, scheme.primary),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: desktop ? 420 : 400),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.4 : 0.12), blurRadius: 24, offset: const Offset(0, 8))
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: dark ? 0.72 : 0.78),
                borderRadius: radius,
                border: Border.all(color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.08)),
              ),
              padding:
                  EdgeInsets.fromLTRB(desktop ? 12 : 16, 6, notice.actionLabel == null ? (desktop ? 14 : 20) : 6, 6),
              constraints: BoxConstraints(minHeight: desktop ? 40 : 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: desktop ? 18 : 22),
                  SizedBox(width: desktop ? 8 : 10),
                  Flexible(
                    child: Text(
                      notice.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: (desktop ? theme.textTheme.bodyMedium : theme.textTheme.bodyLarge)
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (notice.actionLabel != null) ...[
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () {
                        notice.onAction?.call();
                        onClose();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.primary,
                        textStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      child: Text(notice.actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// InfoBar из WinUI: светлая подложка с оттенком важности, круглый значок,
/// текст, необязательная кнопка и крестик.
class _InfoBar extends StatelessWidget {
  final _Notice notice;
  final VoidCallback onClose;
  const _InfoBar({required this.notice, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    // Цвета важности InfoBar из Fluent.
    final (icon, iconColor, background) = switch (notice.kind) {
      NoticeKind.success => (
          Icons.check_circle,
          dark ? const Color(0xFF6CCB5F) : const Color(0xFF0F7B0F),
          dark ? const Color(0xFF393D1B) : const Color(0xFFDFF6DD),
        ),
      NoticeKind.error => (
          Icons.error,
          dark ? const Color(0xFFFF99A4) : const Color(0xFFC42B1C),
          dark ? const Color(0xFF442726) : const Color(0xFFFDE7E9),
        ),
      NoticeKind.info => (
          Icons.info,
          scheme.primary,
          dark ? const Color(0xFF2B2B2B) : const Color(0xFFF6F6F6),
        ),
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560, minHeight: 48),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.black.withValues(alpha: dark ? 0.2 : 0.06)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.35 : 0.1), blurRadius: 16, offset: const Offset(0, 4))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 12),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(notice.message, style: theme.textTheme.bodyMedium),
                ),
              ),
              if (notice.actionLabel != null) ...[
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    notice.onAction?.call();
                    onClose();
                  },
                  child: Text(notice.actionLabel!),
                ),
              ],
              const SizedBox(width: 4),
              // Без подсказки: слой сообщений лежит над навигатором, а подсказкам нужен Overlay.
              IconButton(
                onPressed: onClose,
                iconSize: 16,
                style: IconButton.styleFrom(
                  minimumSize: const Size(36, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                icon: Icon(Icons.close_rounded, semanticLabel: MaterialLocalizations.of(context).closeButtonTooltip),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
