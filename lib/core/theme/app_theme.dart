import 'package:flutter/material.dart';

/// Tasarım değerlerinin tamamı bu dosyadadır. Kurallar: `docs/TASARIM.md`.
abstract final class AppColors {
  static const background = Color(0xFFFAF9F6);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFECEAE4);
  static const primary = Color(0xFF0D4DB8);
  static const onPrimary = Color(0xFFFFFFFF);
  static const teal = Color(0xFF14B8C8);
  static const textPrimary = Color(0xFF1F2330);
  static const textSecondary = Color(0xFF6B6F7B);
  static const iconInactive = Color(0xFF55585F);
  static const progressTrack = Color(0xFFE9E7E1);
  static const error = Color(0xFFC62828);
}

/// Rozet ve ikon kutularında kullanılan ön plan / açık zemin çiftleri.
enum AppTone {
  blue(Color(0xFF0D4DB8), Color(0xFFE8EEFB)),
  teal(Color(0xFF00838F), Color(0xFFE0F4F5)),
  purple(Color(0xFF5E35B1), Color(0xFFEFEAFA)),
  orange(Color(0xFFD9531E), Color(0xFFFDEDE6)),
  green(Color(0xFF2E7D32), Color(0xFFE7F3E8)),
  error(Color(0xFFC62828), Color(0xFFFDECEC));

  const AppTone(this.foreground, this.background);

  final Color foreground;
  final Color background;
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

  static ThemeData get light {
    const textTheme = TextTheme(
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontSize: 14),
      bodyMedium: TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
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
      fontFamily: fontFamily,
      textTheme: textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.teal,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        outlineVariant: AppColors.border,
      ),
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.border,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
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
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: fieldBorder(AppColors.border),
        enabledBorder: fieldBorder(AppColors.border),
        focusedBorder: fieldBorder(AppColors.primary, 1.5),
        errorBorder: fieldBorder(AppColors.error),
        focusedErrorBorder: fieldBorder(AppColors.error, 1.5),
        errorMaxLines: 2,
      ),
    );
  }
}
