import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Кривая, повторяющая движение пружины: позволяет использовать пружины
/// Material 3 Expressive ([Springs]) в неявных анимациях — AnimatedContainer,
/// AnimatedScale, TweenAnimationBuilder. Длительность анимации берётся из [duration]:
/// это время, за которое пружина успокаивается.
class SpringCurve extends Curve {
  final SpringDescription spring;
  final Duration duration;

  SpringCurve(this.spring) : duration = _settleTime(spring);

  late final SpringSimulation _simulation = SpringSimulation(spring, 0, 1, 0);

  @override
  double transformInternal(double t) => _simulation.x(t * duration.inMicroseconds / Duration.microsecondsPerSecond);

  static Duration _settleTime(SpringDescription spring) {
    final simulation = SpringSimulation(
      spring,
      0,
      1,
      0,
      tolerance: const Tolerance(distance: 0.002, velocity: 0.02),
    );
    const step = 1 / 240;
    var t = 0.0;
    while (!simulation.isDone(t) && t < 3) {
      t += step;
    }
    return Duration(microseconds: (t * Duration.microsecondsPerSecond).round());
  }
}

/// Движение в духе Material 3 Expressive.
///
/// * Пространственные пружины (размер, положение, масштаб, скругление) слегка
///   перелетают и возвращаются — элементы «пружинят».
/// * Пружины эффектов (цвет, прозрачность, заполнение прогресса) не перелетают:
///   прогресс не должен показывать больше, чем есть на самом деле.
abstract final class AppMotion {
  /// Выбор, переключение, смена формы.
  static final spatial = SpringCurve(Springs.expressiveDefaultSpatial);

  /// Мелкие элементы и отклик на нажатие.
  static final spatialFast = SpringCurve(Springs.expressiveFastSpatial);

  /// Цвет и прозрачность.
  static final effects = SpringCurve(Springs.expressiveDefaultEffects);

  /// Заполнение прогресса — крупное, неторопливое движение без перелёта.
  static final effectsSlow = SpringCurve(Springs.expressiveSlowEffects);

  /// Насколько сжимается элемент при нажатии.
  static const pressedScale = 0.95;
}

/// Элемент, который при нажатии слегка сжимается и пружинит обратно.
/// Не перехватывает нажатия — только отслеживает касание.
class PressScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double scale;

  const PressScale({super.key, required this.child, this.enabled = true, this.scale = AppMotion.pressedScale});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final curve = AppMotion.spatialFast;
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: curve.duration,
        curve: curve,
        child: widget.child,
      ),
    );
  }
}
