import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Рамка поля ввода с подписью внутри поля (а не на кромке, как в Material).
///
/// * Windows — WinUI TextBox: тонкий контур со скруглением 4 и линия снизу,
///   которая при фокусе становится цветной и толще.
/// * Apple — заливка без рамки, при фокусе — цветной контур.
///
/// [borderSide] — нижняя линия (её InputDecorator меняет по состояниям),
/// [stroke] — общий контур.
class FieldBorder extends InputBorder {
  final BorderSide stroke;
  final double radius;

  const FieldBorder({
    super.borderSide = const BorderSide(),
    this.stroke = const BorderSide(width: 1),
    this.radius = 4,
  });

  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({BorderSide? borderSide, BorderSide? stroke, double? radius}) => FieldBorder(
        borderSide: borderSide ?? this.borderSide,
        stroke: stroke ?? this.stroke,
        radius: radius ?? this.radius,
      );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.only(bottom: borderSide.width);

  @override
  FieldBorder scale(double t) =>
      FieldBorder(borderSide: borderSide.scale(t), stroke: stroke.scale(t), radius: radius * t);

  RRect _shape(Rect rect) => RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(_shape(rect).deflate(stroke.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(_shape(rect));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is FieldBorder) {
      return FieldBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        stroke: BorderSide.lerp(a.stroke, stroke, t),
        radius: lerpDouble(a.radius, radius, t)!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is FieldBorder) {
      return FieldBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        stroke: BorderSide.lerp(stroke, b.stroke, t),
        radius: lerpDouble(radius, b.radius, t)!,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    final shape = _shape(rect);
    if (stroke.style != BorderStyle.none && stroke.width > 0) {
      canvas.drawRRect(shape.deflate(stroke.width / 2), stroke.toPaint());
    }
    if (borderSide.style != BorderStyle.none && borderSide.width > 0) {
      // Нижняя линия повторяет скругление углов, как в WinUI.
      canvas.save();
      canvas.clipRRect(shape);
      final y = rect.bottom - borderSide.width / 2;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), borderSide.toPaint());
      canvas.restore();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FieldBorder && other.borderSide == borderSide && other.stroke == stroke && other.radius == radius;

  @override
  int get hashCode => Object.hash(borderSide, stroke, radius);
}
