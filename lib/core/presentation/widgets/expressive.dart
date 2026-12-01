import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../platform/platform_style.dart';
import '../../theme/app_theme.dart';
import '../../theme/motion.dart';

/// Волнистая фигура из набора Material 3 Expressive (cookie, flower, sunny, clover):
/// окружность, радиус которой плавно колеблется [lobes] раз за оборот.
class ScallopBorder extends OutlinedBorder {
  final int lobes;

  /// Глубина волн как доля радиуса.
  final double amplitude;

  /// Поворот фигуры в радианах.
  final double rotation;

  const ScallopBorder({this.lobes = 9, this.amplitude = 0.07, this.rotation = 0, super.side});

  /// Печенье — основная фигура иконок категорий.
  static const cookie = ScallopBorder();

  /// Цветок — копилки.
  static const flower = ScallopBorder(lobes: 8, amplitude: 0.12);

  /// Солнышко — мелкие частые волны.
  static const sunny = ScallopBorder(lobes: 12, amplitude: 0.05);

  /// Клевер — четыре крупных лепестка.
  static const clover = ScallopBorder(lobes: 4, amplitude: 0.16, rotation: math.pi / 4);

  Path _path(Rect rect) {
    final center = rect.center;
    final radius = rect.shortestSide / 2;
    final base = radius * (1 - amplitude);
    final path = Path();
    const steps = 180;
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * 2 * math.pi;
      final r = base + radius * amplitude * math.cos(lobes * a);
      final point = center + Offset(math.cos(a + rotation), math.sin(a + rotation)) * r;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect.deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_path(rect.deflate(side.strokeInset / 2)), side.toPaint());
  }

  @override
  ScallopBorder scale(double t) =>
      ScallopBorder(lobes: lobes, amplitude: amplitude, rotation: rotation, side: side.scale(t));

  @override
  ScallopBorder copyWith({BorderSide? side, int? lobes, double? amplitude, double? rotation}) => ScallopBorder(
        lobes: lobes ?? this.lobes,
        amplitude: amplitude ?? this.amplitude,
        rotation: rotation ?? this.rotation,
        side: side ?? this.side,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ScallopBorder && a.lobes == lobes) {
      return copyWith(
        amplitude: lerpDouble(a.amplitude, amplitude, t),
        rotation: lerpDouble(a.rotation, rotation, t),
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  bool operator ==(Object other) =>
      other is ScallopBorder &&
      other.lobes == lobes &&
      other.amplitude == amplitude &&
      other.rotation == rotation &&
      other.side == side;

  @override
  int get hashCode => Object.hash(lobes, amplitude, rotation, side);
}

/// Иконка категории или копилки в волнистой фигуре её цвета.
class CategoryAvatar extends StatelessWidget {
  final Color color;
  final IconData icon;
  final double size;
  final ScallopBorder shape;

  const CategoryAvatar({
    super.key,
    required this.color,
    required this.icon,
    this.size = 44,
    this.shape = ScallopBorder.cookie,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(color: color.withValues(alpha: dark ? 0.26 : 0.20), shape: shape),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// Линейный прогресс Material 3 Expressive: заполненная часть — волна,
/// после зазора — ровная дорожка с точкой на конце. Больше 1 — цвет перерасхода.
/// Изменение значения анимируется пружиной без перелёта.
class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  /// Толщина линии.
  final double height;

  const ProgressBar({super.key, required this.value, required this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final over = value > 1;
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final curve = AppMotion.effectsSlow;
    final stroke = height * 0.75;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: curve.duration,
      curve: curve,
      builder: (context, animated, _) => SizedBox(
        height: stroke + 5,
        width: double.infinity,
        child: CustomPaint(
          painter: _WavyBarPainter(
            value: animated,
            stroke: stroke,
            color: over ? p.danger : color,
            track: (over ? p.danger : color).withValues(alpha: 0.18),
            wavy: AppShapes.wavyProgress,
          ),
        ),
      ),
    );
  }
}

class _WavyBarPainter extends CustomPainter {
  final double value;
  final double stroke;
  final Color color;
  final Color track;
  final bool wavy;

  _WavyBarPainter({
    required this.value,
    required this.stroke,
    required this.color,
    required this.track,
    this.wavy = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final amplitude = wavy ? (size.height - stroke) / 2 : 0.0;
    final start = stroke / 2;
    final end = size.width - stroke / 2;
    final length = end - start;
    final fillEnd = start + length * value;
    const gap = 5.0;
    const wavelength = 26.0;

    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // Дорожка и точка на конце.
    final trackStart = value <= 0 ? start : fillEnd + gap + stroke;
    if (trackStart < end) {
      canvas.drawLine(Offset(trackStart, y), Offset(end, y), line(track));
    }
    if (value < 1) {
      canvas.drawCircle(Offset(end, y), stroke / 2, Paint()..color = color);
    }

    // Волна заполненной части; амплитуда плавно нарастает в начале, чтобы короткая полоса не «дёргалась».
    if (value <= 0) return;
    final path = Path()..moveTo(start, y);
    for (var x = start; x <= fillEnd; x += 1) {
      final ramp = ((x - start) / wavelength).clamp(0.0, 1.0);
      path.lineTo(x, y + math.sin((x - start) / wavelength * 2 * math.pi) * amplitude * ramp);
    }
    canvas.drawPath(path, line(color));
  }

  @override
  bool shouldRepaint(_WavyBarPainter old) =>
      old.value != value || old.color != color || old.track != track || old.stroke != stroke;
}

/// Кольцевой прогресс с волнистой заполненной дугой и содержимым в центре.
class RingProgress extends StatelessWidget {
  final double value;
  final double size;
  final double stroke;
  final List<Color> colors;
  final Color? trackColor;
  final Widget? child;

  const RingProgress({
    super.key,
    required this.value,
    required this.colors,
    this.size = 64,
    this.stroke = 7,
    this.trackColor,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final over = value > 1;
    final curve = AppMotion.effectsSlow;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.isNaN ? 0 : value.clamp(0.0, 1.0)),
        duration: curve.duration,
        curve: curve,
        builder: (context, animated, _) => CustomPaint(
          painter: _WavyRingPainter(
            value: animated,
            stroke: stroke,
            colors: over ? [p.danger.withValues(alpha: 0.8), p.danger] : colors,
            track: trackColor ?? colors.last.withValues(alpha: 0.16),
            wavy: AppShapes.wavyProgress,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _WavyRingPainter extends CustomPainter {
  final double value;
  final double stroke;
  final List<Color> colors;
  final Color track;
  final bool wavy;

  _WavyRingPainter({
    required this.value,
    required this.stroke,
    required this.colors,
    required this.track,
    this.wavy = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final amplitude = wavy ? stroke * 0.2 : 0.0;
    final radius = size.shortestSide / 2 - stroke / 2 - amplitude;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (value <= 0) return;

    // Число волн зависит от длины окружности, чтобы шаг волны был одинаковым на любом размере.
    final waves = (2 * math.pi * radius / 26).roundToDouble();
    final sweep = 2 * math.pi * value;
    final path = Path();
    const step = math.pi / 180;
    for (var t = 0.0; t <= sweep + 1e-9; t += step) {
      final r = radius + amplitude * math.sin(t * waves);
      final point = center + Offset(math.cos(t - math.pi / 2), math.sin(t - math.pi / 2)) * r;
      if (t == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        // Градиент только вдоль дуги (с запасом на скругления концов): иначе у начала
        // дуги проступает конечный цвет на стыке кругового градиента.
        ..shader = SweepGradient(
          colors: colors,
          endAngle: sweep + 2 * (stroke / 2 / radius),
          transform: GradientRotation(-math.pi / 2 - stroke / 2 / radius),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_WavyRingPainter old) =>
      old.value != value || old.colors != colors || old.track != track || old.stroke != stroke;
}
