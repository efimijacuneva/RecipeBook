import 'package:material_ui/material_ui.dart';

/// The warm color palette used across the app.
abstract final class AppColors {
  static const Color background = Color(0xFFFDF8F1);
  static const Color card = Colors.white;
  static const Color accent = Color(0xFFB84E2B);
  static const Color accentSoft = Color(0xFFFBE6DA);
  static const Color text = Color(0xFF2E211B);
  static const Color textMuted = Color(0xFF75635A);
  static const Color border = Color(0xFFEFE3D6);
}

abstract final class AppTheme {
  static const double cardRadius = 20;
  static const double screenPadding = 16;

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.accent)
        .copyWith(
          primary: AppColors.accent,
          onPrimary: Colors.white,
          surface: AppColors.background,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.textMuted,
          outlineVariant: AppColors.border,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme,
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        // A wide, faint shadow makes the cards look lighter.
        shadowColor: AppColors.accent.withValues(alpha: 0.22),
        elevation: 6,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        prefixIconColor: AppColors.accent,
        suffixIconColor: AppColors.textMuted,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.accent),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    headlineMedium: TextStyle(
      color: AppColors.text,
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
    ),
    titleLarge: TextStyle(
      color: AppColors.text,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      color: AppColors.text,
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
    titleSmall: TextStyle(
      color: AppColors.text,
      fontSize: 14,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(color: AppColors.text, fontSize: 16, height: 1.55),
    bodyMedium: TextStyle(
      color: AppColors.textMuted,
      fontSize: 14,
      height: 1.4,
    ),
  );

  static OutlineInputBorder _inputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 1.2),
    );
  }
}
