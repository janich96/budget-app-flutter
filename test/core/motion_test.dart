import 'package:budget_app/core/presentation/widgets/expressive.dart';
import 'package:budget_app/core/theme/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('spring curves start at 0, end at 1 and settle in a reasonable time', () {
    for (final curve in [AppMotion.spatial, AppMotion.spatialFast, AppMotion.effects, AppMotion.effectsSlow]) {
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
      expect(curve.duration, greaterThan(const Duration(milliseconds: 100)));
      expect(curve.duration, lessThan(const Duration(milliseconds: 1500)));
    }
  });

  test('spatial springs overshoot, effects springs do not', () {
    double peak(SpringCurve curve) =>
        [for (var i = 0; i <= 200; i++) curve.transform(i / 200)].reduce((a, b) => a > b ? a : b);

    expect(peak(AppMotion.spatialFast), greaterThan(1.02));
    expect(peak(AppMotion.effects), lessThanOrEqualTo(1.0 + 1e-6));
    expect(peak(AppMotion.effectsSlow), lessThanOrEqualTo(1.0 + 1e-6));
  });

  test('scallop shape stays inside its box and keeps its lobes when interpolated', () {
    const rect = Rect.fromLTWH(0, 0, 40, 40);
    final bounds = ScallopBorder.cookie.getOuterPath(rect).getBounds();
    expect(bounds.left, greaterThanOrEqualTo(-0.01));
    expect(bounds.right, lessThanOrEqualTo(40.01));
    expect(bounds.width, greaterThan(38));

    final halfway = ScallopBorder.cookie.lerpFrom(const ScallopBorder(amplitude: 0.01), 0.5);
    expect(halfway, isA<ScallopBorder>());
    expect((halfway! as ScallopBorder).amplitude, closeTo(0.04, 1e-9));
  });
}
