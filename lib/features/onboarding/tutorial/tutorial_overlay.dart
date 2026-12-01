import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/presentation/widgets/ui.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../finance_tracker/presentation/cubit/finance_cubit.dart';
import '../../finance_tracker/presentation/cubit/finance_state_x.dart';
import 'tutorial_controller.dart';

/// Слой обучения поверх всего приложения: затемняет экран, оставляя «окно»
/// над нужной кнопкой (нажатия в окне доходят до неё), и показывает подсказку.
class TutorialHost extends StatefulWidget {
  final Widget child;
  const TutorialHost({super.key, required this.child});

  @override
  State<TutorialHost> createState() => _TutorialHostState();
}

class _TutorialHostState extends State<TutorialHost> with SingleTickerProviderStateMixin {
  final _controller = tutorialController;
  late final Ticker _ticker;
  final _stackKey = GlobalKey();

  Rect? _hole;
  String? _shownTarget;
  double _pulse = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _controller.dataProvider = () => context.read<FinanceCubit>().state.data;
    _controller.addListener(_onControllerChanged);
    appRouter.routerDelegate.addListener(_onRouteChanged);
    _onRouteChanged();
    if (_controller.active) _ticker.start();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    _ticker.dispose();
    super.dispose();
  }

  void _onRouteChanged() {
    _controller.setLocation(appRouter.routerDelegate.currentConfiguration.uri.path);
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (_controller.active && !_ticker.isActive) _ticker.start();
    if (!_controller.active && _ticker.isActive) _ticker.stop();
    // Роутер и диалоги могут оповещать прямо во время построения кадра — тогда перестраиваемся после него.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  /// Цели двигаются (прокрутка, анимации), поэтому положение окна обновляется каждый кадр.
  void _onTick(Duration elapsed) {
    if (!_controller.active || _controller.paused) return;
    final hint = _controller.hint(AppLocalizations.of(context));
    final targetId = hint.targetId;
    Rect? rect;
    if (targetId != null) {
      final targetContext = _controller.targetContext(targetId);
      if (targetContext != null) {
        if (_shownTarget != targetId) {
          _shownTarget = targetId;
          // Прокручиваем к цели, если она за пределами экрана.
          Scrollable.ensureVisible(targetContext, alignment: 0.35, duration: const Duration(milliseconds: 350));
        }
        rect = _rectOf(targetContext);
      }
    } else {
      _shownTarget = null;
    }
    final pulse = (math.sin(elapsed.inMilliseconds / 260) + 1) / 2;
    if (rect != _hole || (pulse - _pulse).abs() > 0.05) {
      setState(() {
        _hole = rect;
        _pulse = pulse;
      });
    }
  }

  Rect? _rectOf(BuildContext targetContext) {
    final box = targetContext.findRenderObject() as RenderBox?;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stackBox == null || !box.attached || !box.hasSize) return null;
    final topLeft = stackBox.globalToLocal(box.localToGlobal(Offset.zero));
    return (topLeft & box.size).inflate(6);
  }

  @override
  Widget build(BuildContext context) {
    final showOverlay = _controller.active && !_controller.paused;
    return Stack(
      key: _stackKey,
      children: [
        widget.child,
        if (showOverlay) Positioned.fill(child: _buildOverlay(context)),
      ],
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hint = _controller.hint(l10n);
    // Цель ещё не отрисована (например, экран открывается) — ждём, не затемняя.
    final waitingForTarget = hint.targetId != null && _hole == null;
    final hole = waitingForTarget ? null : _hole;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final cardWidth = math.min(380.0, size.width - 32);
        double left;
        double? top;
        double? bottom;
        if (hole == null) {
          left = (size.width - cardWidth) / 2;
          bottom = size.height * 0.18;
        } else {
          left = (hole.center.dx - cardWidth / 2).clamp(16.0, size.width - cardWidth - 16);
          final spaceBelow = size.height - hole.bottom;
          if (spaceBelow > 260 || spaceBelow > hole.top) {
            top = hole.bottom + 12;
          } else {
            bottom = size.height - hole.top + 12;
          }
        }

        return Stack(
          children: [
            if (!waitingForTarget)
              Positioned.fill(
                child: _HoleBarrier(
                  hole: hole,
                  color: Colors.black.withValues(alpha: 0.62),
                  glow: AppPalette.of(context).brandGradient,
                  pulse: _pulse,
                ),
              ),
            Positioned(
              left: left,
              top: top,
              bottom: bottom,
              width: cardWidth,
              child: _HintCard(hint: hint, controller: _controller),
            ),
          ],
        );
      },
    );
  }
}

class _HintCard extends StatelessWidget {
  final TutorialHint hint;
  final TutorialController controller;

  const _HintCard({required this.hint, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.brandGradient.first.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Row(
                children: [
                  Pill(
                    text: l10n.tutorialStepOf(controller.index + 1, controller.stepCount),
                    color: theme.colorScheme.primary,
                    icon: Icons.school_rounded,
                  ),
                  const Spacer(),
                  if (hint.isNavigation) Icon(Icons.touch_app_rounded, color: theme.colorScheme.primary, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(hint.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(hint.body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton(
                  onPressed: controller.stop,
                  style: TextButton.styleFrom(foregroundColor: p.muted),
                  child: Text(l10n.endTutorial),
                ),
                const Spacer(),
                if (hint.nextLabel != null)
                  PrimaryButton(label: hint.nextLabel!, expand: false, onPressed: controller.next),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Затемнение с вырезом. Нажатия внутри выреза проходят к интерфейсу под ним,
/// снаружи — перехватываются, чтобы пользователь не ушёл в сторону.
class _HoleBarrier extends LeafRenderObjectWidget {
  final Rect? hole;
  final Color color;
  final List<Color> glow;
  final double pulse;

  const _HoleBarrier({required this.hole, required this.color, required this.glow, required this.pulse});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHoleBarrier(hole: hole, color: color, glow: glow, pulse: pulse);

  @override
  void updateRenderObject(BuildContext context, _RenderHoleBarrier renderObject) {
    renderObject
      ..hole = hole
      ..color = color
      ..glow = glow
      ..pulse = pulse;
  }
}

class _RenderHoleBarrier extends RenderBox {
  _RenderHoleBarrier({required Rect? hole, required Color color, required List<Color> glow, required double pulse})
      : _hole = hole,
        _color = color,
        _glow = glow,
        _pulse = pulse;

  Rect? _hole;
  set hole(Rect? value) {
    if (value == _hole) return;
    _hole = value;
    markNeedsPaint();
  }

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  List<Color> _glow;
  set glow(List<Color> value) {
    _glow = value;
    markNeedsPaint();
  }

  double _pulse;
  set pulse(double value) {
    if (value == _pulse) return;
    _pulse = value;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => !(_hole?.contains(position) ?? false);

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final full = Path()..addRect(offset & size);
    final hole = _hole;
    if (hole == null) {
      canvas.drawPath(full, Paint()..color = _color);
      return;
    }
    final rrect = RRect.fromRectAndRadius(hole.shift(offset), const Radius.circular(16));
    canvas.drawPath(Path.combine(PathOperation.difference, full, Path()..addRRect(rrect)), Paint()..color = _color);

    final ring = rrect.inflate(2 + _pulse * 3);
    canvas.drawRRect(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..shader = LinearGradient(colors: _glow).createShader(ring.outerRect),
    );
  }
}
