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

/// Компьютер (а не телефон или планшет): мышь, клавиатура, плотные элементы.
bool isDesktopPlatform(TargetPlatform platform) => switch (platform) {
      TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => true,
      _ => false,
    };

/// Стиль платформы, на которой запущено приложение (в браузере — по системе устройства).
PlatformStyle get currentPlatformStyle => platformStyleFor(defaultTargetPlatform);

/// Шрифты системы доступны только в нативном приложении, в браузере — свой шрифт.
bool get usesSystemFont => !kIsWeb && currentPlatformStyle != PlatformStyle.material;

/// Нативное приложение для macOS: только у него есть системная строка меню.
bool get isNativeMacOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

/// Нативное приложение для компьютера: горячие клавиши приложения не спорят с браузером.
bool get isNativeDesktop => !kIsWeb && isDesktopPlatform(defaultTargetPlatform);

extension PlatformStyleContext on BuildContext {
  PlatformStyle get platformStyle => platformStyleFor(Theme.of(this).platform);

  /// Компьютер: вместо нижних шторок — диалоги, элементы плотнее.
  bool get isDesktop => isDesktopPlatform(Theme.of(this).platform);
}

/// Скругления и размеры, зависящие от платформы.
///
/// На Android — Material 3 Expressive как есть. На Windows формы строже, как в WinUI.
/// На macOS — настольный масштаб: небольшие скругления и элементы, как в AppKit.
/// На iPhone — крупные элементы под палец, но без «пилюль» Material там, где их нет у Apple.
abstract final class AppShapes {
  static PlatformStyle style = currentPlatformStyle;
  static bool desktop = isDesktopPlatform(defaultTargetPlatform);

  static bool get _win => style == PlatformStyle.windows;
  static bool get _mac => style == PlatformStyle.apple && desktop;

  /// Обычная карточка.
  static double get card => _win ? 8 : (_mac ? 12 : 28);

  /// Главная карточка (баланс, период).
  static double get hero => _win ? 8 : (_mac ? 16 : 32);

  /// Внешние углы сгруппированного списка.
  static double get groupOuter => _win ? 8 : (_mac ? 10 : 24);

  /// Внутренние углы сгруппированного списка.
  static double get groupInner => _win ? 3 : (_mac ? 4 : 6);

  /// Кнопки: «пилюля» или прямоугольник со скруглением 4, как в WinUI.
  static OutlinedBorder get button =>
      _win ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)) : const StadiumBorder();

  /// Поля ввода, чипы, плитки.
  static double get control => _win ? 4 : (_mac ? 8 : 16);

  /// Диалоги.
  static double get dialog => _win ? 8 : (_mac ? 14 : 28);

  /// Волнистые индикаторы прогресса — только в Material. У Apple и Windows индикаторы прямые.
  static bool get wavyProgress => style == PlatformStyle.material;
}

/// Размеры элементов управления: крупные на телефоне, плотные на компьютере.
abstract final class AppMetrics {
  static bool get _win => AppShapes.style == PlatformStyle.windows;
  static bool get _mac => AppShapes.style == PlatformStyle.apple && AppShapes.desktop;

  /// Высота обычной кнопки: WinUI — 32, macOS — 28, иначе — Material под палец.
  static double get buttonHeight => _win ? 32 : (_mac ? 28 : 52);

  /// Высота главной кнопки экрана («Сохранить», «Записать расход»).
  static double get primaryButtonHeight => _win ? 36 : (_mac ? 32 : 56);

  /// Горизонтальный отступ текста в кнопке.
  static double get buttonPadding => _win || _mac ? 14 : 24;

  /// Размер текста кнопок.
  static double get buttonFontSize => _win ? 14 : (_mac ? 13 : 15);

  /// Отступы внутри поля ввода.
  static EdgeInsets get fieldPadding => _win
      ? const EdgeInsets.symmetric(horizontal: 11, vertical: 10)
      : (_mac ? const EdgeInsets.symmetric(horizontal: 12, vertical: 12) : const EdgeInsets.all(16));
}
