import 'package:flutter/material.dart';

/// Tasarım değerlerinin tamamı bu dosyadadır. Kurallar: `docs/TASARIM.md`.
/// Açık ve koyu temanın renkleri. Widget içinde `context.colors` ile okunur.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.hero,
    required this.onHero,
    required this.teal,
    required this.textPrimary,
    required this.textSecondary,
    required this.iconInactive,
    required this.progressTrack,
    required this.error,
  });

  static const light = AppColors(
    background: Color(0xFFFAF9F6),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFECEAE4),
    primary: Color(0xFF0D4DB8),
    onPrimary: Color(0xFFFFFFFF),
    hero: Color(0xFF0D4DB8),
    onHero: Color(0xFFFFFFFF),
    teal: Color(0xFF14B8C8),
    textPrimary: Color(0xFF1F2330),
    textSecondary: Color(0xFF6B6F7B),
    iconInactive: Color(0xFF55585F),
    progressTrack: Color(0xFFE9E7E1),
    error: Color(0xFFC62828),
  );

  static const dark = AppColors(
    background: Color(0xFF121317),
    surface: Color(0xFF1C1E24),
    border: Color(0xFF31343D),
    primary: Color(0xFF8FB4FF),
    onPrimary: Color(0xFF08224F),
    // Mavi özet kartı koyu temada da beyaz yazı taşır.
    hero: Color(0xFF17489F),
    onHero: Color(0xFFFFFFFF),
    teal: Color(0xFF3FD0DE),
    textPrimary: Color(0xFFECEDF1),
    textSecondary: Color(0xFFA9ADB8),
    iconInactive: Color(0xFF9CA0AB),
    progressTrack: Color(0xFF353842),
    error: Color(0xFFFF8A80),
  );

  final Color background;
  final Color surface;
  final Color border;
  final Color primary;
  final Color onPrimary;

  /// Öne çıkan dolu kartın zemini ve üzerindeki yazı.
  final Color hero;
  final Color onHero;
  final Color teal;
  final Color textPrimary;
  final Color textSecondary;
  final Color iconInactive;
  final Color progressTrack;
  final Color error;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      hero: mix(hero, other.hero),
      onHero: mix(onHero, other.onHero),
      teal: mix(teal, other.teal),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      iconInactive: mix(iconInactive, other.iconInactive),
      progressTrack: mix(progressTrack, other.progressTrack),
      error: mix(error, other.error),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

/// Rozet ve ikon kutularında kullanılan ön plan / zemin çiftleri.
enum AppTone {
  blue(
    Color(0xFF0D4DB8),
    Color(0xFFE8EEFB),
    Color(0xFF9CBCFF),
    Color(0xFF1F2C4A),
  ),
  teal(
    Color(0xFF00838F),
    Color(0xFFE0F4F5),
    Color(0xFF5FD4DF),
    Color(0xFF12343A),
  ),
  purple(
    Color(0xFF5E35B1),
    Color(0xFFEFEAFA),
    Color(0xFFC3ADFF),
    Color(0xFF2C2547),
  ),
  orange(
    Color(0xFFD9531E),
    Color(0xFFFDEDE6),
    Color(0xFFFF9B6B),
    Color(0xFF3D2418),
  ),
  green(
    Color(0xFF2E7D32),
    Color(0xFFE7F3E8),
    Color(0xFF81D489),
    Color(0xFF18321D),
  ),
  error(
    Color(0xFFC62828),
    Color(0xFFFDECEC),
    Color(0xFFFF8A80),
    Color(0xFF3E1F20),
  );

  const AppTone(
    this._lightForeground,
    this._lightBackground,
    this._darkForeground,
    this._darkBackground,
  );

  final Color _lightForeground;
  final Color _lightBackground;
  final Color _darkForeground;
  final Color _darkBackground;

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color foreground(BuildContext context) =>
      _isDark(context) ? _darkForeground : _lightForeground;

  Color background(BuildContext context) =>
      _isDark(context) ? _darkBackground : _lightBackground;
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const tag = 6.0;
  static const button = 10.0;
  static const tile = 12.0;
  static const field = 14.0;
  static const card = 16.0;
  static const hero = 20.0;
  static const pill = 999.0;
}

abstract final class AppSizes {
  static const maxContentWidth = 720.0;
  static const maxFormWidth = 420.0;
  static const bottomBarHeight = 56.0;
  static const iconTile = 44.0;
  static const progressHeight = 6.0;
  static const buttonHeight = 48.0;

  /// Sabit alt barlı sayfalarda içeriğin altında bırakılan boşluk.
  static const stickyBarClearance = 120.0;
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 2)),
  ];
}

abstract final class AppTheme {
  static const fontFamily = 'Roboto';

  static ThemeData get light => _build(AppColors.light, Brightness.light);

  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final textTheme = TextTheme(
      headlineSmall: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
      titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      titleMedium: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      titleSmall: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      bodyLarge: const TextStyle(fontSize: 14),
      bodyMedium: const TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 13, color: colors.textSecondary),
      labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    );

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: color, width: width),
        );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );

    return ThemeData(
      useMaterial3: true,
      extensions: [colors],
      fontFamily: fontFamily,
      textTheme: textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.light.primary,
            brightness: brightness,
          ).copyWith(
            primary: colors.primary,
            onPrimary: colors.onPrimary,
            secondary: colors.teal,
            surface: colors.surface,
            onSurface: colors.textPrimary,
            error: colors.error,
            outlineVariant: colors.border,
          ),
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.border,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: fieldBorder(colors.border),
        enabledBorder: fieldBorder(colors.border),
        focusedBorder: fieldBorder(colors.primary, 1.5),
        errorBorder: fieldBorder(colors.error),
        focusedErrorBorder: fieldBorder(colors.error, 1.5),
        errorMaxLines: 2,
      ),
    );
  }
}
