import 'package:material_ui/material_ui.dart';

/// Дополнительные цвета дизайна, которых нет в [ColorScheme].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Главный градиент: карточка баланса, основная кнопка, активные элементы.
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

class AppTheme {
  static const double radius = 24;

  static const _violet = Color(0xFF7B61FF);
  static const _blue = Color(0xFF3D8BFF);
  static const _mint = Color(0xFF19D3A2);
  static const _teal = Color(0xFF14B8C8);

  static const _dark = AppPalette(
    brandGradient: [_violet, _blue],
    savingsGradient: [_mint, _teal],
    background: Color(0xFF0A0D14),
    card: Color(0xFF131826),
    cardHigh: Color(0xFF1B2234),
    border: Color(0x14FFFFFF),
    muted: Color(0xFF8A93A8),
    success: Color(0xFF2BD9A0),
    warning: Color(0xFFFFB547),
    danger: Color(0xFFFF5C7A),
  );

  static const _light = AppPalette(
    brandGradient: [_violet, _blue],
    savingsGradient: [Color(0xFF0FBF91), Color(0xFF0EA5B7)],
    background: Color(0xFFF3F5FA),
    card: Color(0xFFFFFFFF),
    cardHigh: Color(0xFFF1F3F9),
    border: Color(0x120B1020),
    muted: Color(0xFF6B7389),
    success: Color(0xFF0FA97F),
    warning: Color(0xFFE59400),
    danger: Color(0xFFE5385A),
  );

  static final ThemeData darkTheme = _build(Brightness.dark, _dark);
  static final ThemeData lightTheme = _build(Brightness.light, _light);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final onSurface = isDark ? const Color(0xFFF2F4FA) : const Color(0xFF0E1324);

    final scheme = ColorScheme.fromSeed(
      seedColor: _violet,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFF9B87FF) : _violet,
      onPrimary: Colors.white,
      secondary: _blue,
      tertiary: p.success,
      error: p.danger,
      surface: p.background,
      onSurface: onSurface,
      onSurfaceVariant: p.muted,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.cardHigh,
      surfaceContainerHighest: p.cardHigh,
      outline: p.border,
      outlineVariant: p.border,
    );

    final base = ThemeData(useMaterial3: true, brightness: brightness, colorScheme: scheme, fontFamily: 'Manrope');
    final text = base.textTheme.apply(
      fontFamily: 'Manrope',
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      extensions: [p],
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        bodySmall: text.bodySmall?.copyWith(color: p.muted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 24),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.muted.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? p.cardHigh : const Color(0xFF151A28),
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: shape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: shape,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: shape,
          side: BorderSide(color: p.border, width: 1.5),
          foregroundColor: onSurface,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: onSurface),
        variant: StyleVariant.material3Expressive,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.cardHigh,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: p.muted),
        hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.7)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.danger),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: p.cardHigh,
          selectedBackgroundColor: scheme.primary.withValues(alpha: isDark ? 0.25 : 0.14),
          selectedForegroundColor: isDark ? Colors.white : _violet,
          side: BorderSide(color: p.border),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: p.muted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicator: BoxDecoration(
          gradient: LinearGradient(colors: p.brandGradient),
          borderRadius: BorderRadius.circular(14),
        ),
        splashBorderRadius: BorderRadius.circular(14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.cardHigh,
        selectedColor: scheme.primary.withValues(alpha: isDark ? 0.3 : 0.16),
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      listTileTheme: ListTileThemeData(
        shape: shape,
        iconColor: p.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.cardHigh,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: p.cardHigh, borderRadius: BorderRadius.circular(8)),
        textStyle: text.bodySmall?.copyWith(color: onSurface),
      ),
    );
  }
}

/// Стиль для денежных сумм: цифры одинаковой ширины, чтобы колонки не «прыгали».
extension MoneyTextStyle on TextStyle? {
  TextStyle? get tabular => this?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
