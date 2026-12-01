import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import '../platform/platform_style.dart';
import 'field_border.dart';

/// Дополнительные цвета дизайна, которых нет в [ColorScheme].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Фирменный цвет (бывший градиент; теперь оба цвета — основной цвет темы).
  final List<Color> brandGradient;

  /// Градиент для копилок и положительных сумм.
  final List<Color> savingsGradient;
  final Color background;
  final Color card;
  final Color cardHigh;
  final Color border;
  final Color muted;
  final Color success;
  final Color warning;
  final Color danger;

  const AppPalette({
    required this.brandGradient,
    required this.savingsGradient,
    required this.background,
    required this.card,
    required this.cardHigh,
    required this.border,
    required this.muted,
    required this.success,
    required this.warning,
    required this.danger,
  });

  LinearGradient get brand => LinearGradient(
        colors: brandGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get savings => LinearGradient(
        colors: savingsGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static AppPalette of(BuildContext context) => Theme.of(context).extension<AppPalette>()!;

  @override
  AppPalette copyWith({
    List<Color>? brandGradient,
    List<Color>? savingsGradient,
    Color? background,
    Color? card,
    Color? cardHigh,
    Color? border,
    Color? muted,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return AppPalette(
      brandGradient: brandGradient ?? this.brandGradient,
      savingsGradient: savingsGradient ?? this.savingsGradient,
      background: background ?? this.background,
      card: card ?? this.card,
      cardHigh: cardHigh ?? this.cardHigh,
      border: border ?? this.border,
      muted: muted ?? this.muted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    List<Color> lerpList(List<Color> a, List<Color> b) =>
        [for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!];
    return AppPalette(
      brandGradient: lerpList(brandGradient, other.brandGradient),
      savingsGradient: lerpList(savingsGradient, other.savingsGradient),
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardHigh: Color.lerp(cardHigh, other.cardHigh, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

/// Тема в стиле Material 3 Expressive: тональная палитра от фирменного фиолетового,
/// шрифт Roboto Flex (расширенный — для заголовков и сумм), крупные скругления
/// и «пилюли» у кнопок.
class AppTheme {
  /// Скругление карточек (M3: extra-large).
  static const double radius = 28;

  /// Шрифт текста: системный в приложениях для Apple и Windows, Roboto Flex — на Android и в вебе.
  static String get textFont => !usesSystemFont
      ? 'RobotoFlex'
      : (currentPlatformStyle == PlatformStyle.apple ? 'CupertinoSystemText' : 'Segoe UI Variable Text');

  /// Начертание для заголовков и крупных сумм.
  static String get wideFont => !usesSystemFont
      ? 'RobotoFlexWide'
      : (currentPlatformStyle == PlatformStyle.apple ? 'CupertinoSystemDisplay' : 'Segoe UI Variable Display');

  /// Запасные шрифты, если системного нет (Windows 10 без Segoe UI Variable).
  static const _fallback = ['Segoe UI', 'RobotoFlex'];

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF5B47D6),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE5DEFF),
    onPrimaryContainer: Color(0xFF1A0A6B),
    secondary: Color(0xFF5D5C72),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE2E0F9),
    onSecondaryContainer: Color(0xFF1A1A2C),
    tertiary: Color(0xFF006A60),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFC8F0E8),
    onTertiaryContainer: Color(0xFF00201C),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFDF8FF),
    onSurface: Color(0xFF1C1B20),
    onSurfaceVariant: Color(0xFF48454E),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F2FC),
    surfaceContainer: Color(0xFFF3EDF7),
    surfaceContainerHigh: Color(0xFFECE6F0),
    surfaceContainerHighest: Color(0xFFE6E0EB),
    outline: Color(0xFF79757F),
    outlineVariant: Color(0xFFC9C4D0),
    inverseSurface: Color(0xFF313036),
    onInverseSurface: Color(0xFFF4EFF4),
    inversePrimary: Color(0xFFC7BCFF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFF5B47D6),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFC7BCFF),
    onPrimary: Color(0xFF2B1A8F),
    primaryContainer: Color(0xFF4331BE),
    onPrimaryContainer: Color(0xFFE5DEFF),
    secondary: Color(0xFFC6C4DD),
    onSecondary: Color(0xFF2F2F42),
    secondaryContainer: Color(0xFF45455A),
    onSecondaryContainer: Color(0xFFE2E0F9),
    tertiary: Color(0xFF82D5C8),
    onTertiary: Color(0xFF003731),
    tertiaryContainer: Color(0xFF005048),
    onTertiaryContainer: Color(0xFF9EF2E4),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF141218),
    onSurface: Color(0xFFE6E0E9),
    onSurfaceVariant: Color(0xFFCAC4D0),
    surfaceContainerLowest: Color(0xFF0F0D13),
    surfaceContainerLow: Color(0xFF1D1B20),
    surfaceContainer: Color(0xFF211F26),
    surfaceContainerHigh: Color(0xFF2B2930),
    surfaceContainerHighest: Color(0xFF36343B),
    outline: Color(0xFF938F99),
    outlineVariant: Color(0xFF49454F),
    inverseSurface: Color(0xFFE6E0E9),
    onInverseSurface: Color(0xFF322F35),
    inversePrimary: Color(0xFF5B47D6),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFFC7BCFF),
  );

  static AppPalette _palette(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    return AppPalette(
      // Градиенты больше не используются: «фирменный» цвет — сплошной основной.
      brandGradient: [s.primary, s.primary],
      savingsGradient: [s.tertiary, s.tertiary],
      background: s.surface,
      card: s.surfaceContainer,
      cardHigh: s.surfaceContainerHigh,
      border: s.outlineVariant.withValues(alpha: dark ? 0.6 : 0.7),
      muted: s.onSurfaceVariant,
      success: dark ? const Color(0xFF6DDBA0) : const Color(0xFF006D3F),
      warning: dark ? const Color(0xFFFFB870) : const Color(0xFF8A5100),
      danger: s.error,
    );
  }

  /// Начертание с учётом шрифта. Roboto Flex рассчитан на очень жирные заголовки
  /// Material 3 Expressive. В системных шрифтах такие начертания слишком тяжёлые:
  /// у Apple крупные заголовки — Bold, в Fluent (Windows) почти всё — Semibold.
  static FontWeight _weight(FontWeight w) {
    if (!usesSystemFont) return w;
    final windows = currentPlatformStyle == PlatformStyle.windows;
    if (w.value >= 800) return windows ? FontWeight.w600 : FontWeight.w700;
    if (w.value >= 700) return FontWeight.w600;
    return w;
  }

  /// Поля ввода в стиле WinUI TextBox: светлая подложка, тонкий контур,
  /// линия снизу становится цветом акцента при фокусе.
  static InputDecorationTheme _fluentInputs(ColorScheme scheme, AppPalette p) {
    final dark = scheme.brightness == Brightness.dark;
    final stroke = BorderSide(color: scheme.onSurface.withValues(alpha: dark ? 0.09 : 0.07));
    final line = scheme.onSurface.withValues(alpha: dark ? 0.55 : 0.45);
    FieldBorder border(Color color, double width) =>
        FieldBorder(stroke: stroke, borderSide: BorderSide(color: color, width: width));
    return InputDecorationTheme(
      filled: true,
      fillColor: dark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.75),
      isDense: true,
      contentPadding: AppMetrics.fieldPadding,
      labelStyle: TextStyle(color: p.muted),
      hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.7)),
      border: border(line, 1),
      enabledBorder: border(line, 1),
      focusedBorder: border(scheme.primary, 2),
      errorBorder: border(scheme.error, 1),
      focusedErrorBorder: border(scheme.error, 2),
      disabledBorder: border(line.withValues(alpha: 0.2), 1),
    );
  }

  /// Поля ввода Apple: заливка без рамки, подпись внутри поля, при фокусе —
  /// цветной контур (как кольцо фокуса в macOS).
  static InputDecorationTheme _appleInputs(ColorScheme scheme, AppPalette p) {
    FieldBorder border([BorderSide stroke = BorderSide.none]) =>
        FieldBorder(stroke: stroke, borderSide: BorderSide.none, radius: AppShapes.control);
    return InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      contentPadding: AppMetrics.fieldPadding,
      labelStyle: TextStyle(color: p.muted),
      hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.7)),
      border: border(),
      enabledBorder: border(),
      disabledBorder: border(),
      focusedBorder: border(BorderSide(color: scheme.primary, width: 2)),
      errorBorder: border(BorderSide(color: scheme.error, width: 1.5)),
      focusedErrorBorder: border(BorderSide(color: scheme.error, width: 2)),
    );
  }

  static final ThemeData darkTheme = _build(_darkScheme);
  static final ThemeData lightTheme = _build(_lightScheme);

  static ThemeData _build(ColorScheme scheme) {
    final p = _palette(scheme);
    final onSurface = scheme.onSurface;

    final style = currentPlatformStyle;
    final material = style == PlatformStyle.material;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: textFont,
      fontFamilyFallback: _fallback,
      // Волна от нажатия — примета Android. У Apple и в WinUI нажатие лишь чуть
      // меняет цвет элемента, поэтому там остаётся только ровная подсветка.
      splashFactory: material ? null : NoSplash.splashFactory,
      highlightColor: material ? null : onSurface.withValues(alpha: 0.08),
      hoverColor: material ? null : onSurface.withValues(alpha: 0.04),
      // На iOS и macOS — привычные переходы со сдвигом и жестом «назад».
      pageTransitionsTheme: style == PlatformStyle.apple
          ? const PageTransitionsTheme(builders: {
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            })
          : null,
    );
    final text = base.textTheme.apply(fontFamily: textFont, bodyColor: onSurface, displayColor: onSurface);
    TextStyle? wide(TextStyle? s, FontWeight w, {double spacing = 0}) => s?.copyWith(
        fontFamily: wideFont,
        fontFamilyFallback: _fallback,
        fontWeight: _weight(w),
        // Системные шрифты Apple и Windows не расширенные — убираем сжатие трекинга.
        letterSpacing: usesSystemFont ? 0 : spacing);

    final pill = AppShapes.button;
    final buttonSize = Size(48, AppMetrics.buttonHeight);
    final buttonPadding = EdgeInsets.symmetric(horizontal: AppMetrics.buttonPadding, vertical: material ? 14 : 0);
    final rounded16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.control));

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      extensions: [p],
      textTheme: text.copyWith(
        displayLarge: wide(text.displayLarge, FontWeight.w800, spacing: -1.5),
        displayMedium: wide(text.displayMedium, FontWeight.w800, spacing: -1),
        displaySmall: wide(text.displaySmall, FontWeight.w800, spacing: -1),
        headlineLarge: wide(text.headlineLarge, FontWeight.w800, spacing: -0.5),
        headlineMedium: wide(text.headlineMedium, FontWeight.w800, spacing: -0.5),
        headlineSmall: wide(text.headlineSmall, FontWeight.w700, spacing: -0.3),
        titleLarge: wide(text.titleLarge, FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: _weight(FontWeight.w700)),
        titleSmall: text.titleSmall?.copyWith(fontWeight: _weight(FontWeight.w700)),
        labelLarge: text.labelLarge?.copyWith(fontWeight: _weight(FontWeight.w700)),
        bodySmall: text.bodySmall?.copyWith(color: p.muted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: wide(text.headlineSmall, FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.card)),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.dialog)),
        titleTextStyle: wide(text.headlineSmall, FontWeight.w700),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: rounded16,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: pill,
          textStyle: text.labelLarge?.copyWith(fontSize: AppMetrics.buttonFontSize),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: pill,
          // В WinUI и AppKit обычная кнопка — светлая плашка с тонкой рамкой.
          backgroundColor: material ? null : p.card,
          side: BorderSide(color: scheme.outlineVariant, width: material ? 1.5 : 1),
          foregroundColor: onSurface,
          textStyle: text.labelLarge?.copyWith(fontSize: AppMetrics.buttonFontSize),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          textStyle: text.labelLarge,
          minimumSize: material ? null : Size(48, AppMetrics.buttonHeight),
          padding: material ? null : buttonPadding,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: onSurface),
        variant: StyleVariant.material3Expressive,
      ),
      inputDecorationTheme: switch (style) {
        PlatformStyle.windows => _fluentInputs(scheme, p),
        PlatformStyle.apple => _appleInputs(scheme, p),
        PlatformStyle.material => InputDecorationTheme(
            filled: true,
            fillColor: scheme.surfaceContainerHighest,
            contentPadding: AppMetrics.fieldPadding,
            labelStyle: TextStyle(color: p.muted),
            hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.7)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShapes.control),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShapes.control),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShapes.control),
              borderSide: BorderSide(color: scheme.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppShapes.control),
              borderSide: BorderSide(color: scheme.error, width: 1.5),
            ),
          ),
      },
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHigh,
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
          side: BorderSide.none,
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: scheme.onPrimary,
        unselectedLabelColor: p.muted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicator: ShapeDecoration(color: scheme.primary, shape: pill),
        splashBorderRadius: BorderRadius.circular(24),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      listTileTheme: ListTileThemeData(
        shape: rounded16,
        iconColor: p.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: rounded16,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: scheme.inverseSurface, borderRadius: BorderRadius.circular(8)),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }
}

/// Стиль для денежных сумм: цифры одинаковой ширины, чтобы колонки не «прыгали».
extension MoneyTextStyle on TextStyle? {
  TextStyle? get tabular => this?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
