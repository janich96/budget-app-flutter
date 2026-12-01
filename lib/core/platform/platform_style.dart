import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Под какую систему подстраивается внешний вид.
///
/// * [material] — Android, Linux и браузер на них: Material 3 Expressive как есть.
/// * [apple] — iOS и macOS (и браузер на них): переходы и шрифт Apple, стеклянная панель на iPhone.
/// * [windows] — Windows: шрифт Segoe UI, строгие формы, меню в стиле WinUI.
enum PlatformStyle { material, apple, windows }

PlatformStyle platformStyleFor(TargetPlatform platform) => switch (platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => PlatformStyle.apple,
      TargetPlatform.windows => PlatformStyle.windows,
      _ => PlatformStyle.material,
    };

/// Стиль платформы, на которой запущено приложение (в браузере — по системе устройства).
PlatformStyle get currentPlatformStyle => platformStyleFor(defaultTargetPlatform);

/// Шрифты системы доступны только в нативном приложении, в браузере — свой шрифт.
bool get usesSystemFont => !kIsWeb && currentPlatformStyle != PlatformStyle.material;

extension PlatformStyleContext on BuildContext {
  PlatformStyle get platformStyle => platformStyleFor(Theme.of(this).platform);
}

/// Скругления, зависящие от платформы: на Windows формы строже, как в WinUI.
abstract final class AppShapes {
  static PlatformStyle style = currentPlatformStyle;

  static bool get _win => style == PlatformStyle.windows;

  /// Обычная карточка.
  static double get card => _win ? 8 : 28;

  /// Главная карточка (баланс, период).
  static double get hero => _win ? 8 : 32;

  /// Внешние углы сгруппированного списка.
  static double get groupOuter => _win ? 8 : 24;

  /// Внутренние углы сгруппированного списка.
  static double get groupInner => _win ? 3 : 6;

  /// Кнопки: «пилюля» или прямоугольник со скруглением 4, как в WinUI.
  static OutlinedBorder get button =>
      _win ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)) : const StadiumBorder();

  /// Поля ввода, чипы, плитки.
  static double get control => _win ? 4 : 16;

  /// Волнистые индикаторы прогресса — только вне Windows (там системные прямые).
  static bool get wavyProgress => !_win;
}
