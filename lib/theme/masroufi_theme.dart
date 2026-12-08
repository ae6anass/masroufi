import 'package:flutter/material.dart';

/// Palette Material 3 d'inspiration marocaine fidèle au prototype Masroufi.
class MasroufiColors {
  MasroufiColors._();

  static const Color emeraldMa = Color(0xFF0D6E52);
  static const Color emeraldDark = Color(0xFF09523D);
  static const Color emeraldSoft = Color(0xFFE6F2EE);
  static const Color terracotta = Color(0xFFD94E4E);
  static const Color terracottaAlert = Color(0xFFA63434);
  static const Color terracottaSoft = Color(0xFFFDECEC);
  static const Color amberMa = Color(0xFFE89B3C);
  static const Color amberSoft = Color(0xFFFEF5E7);
  static const Color canvas = Color(0xFFFAF8F5);
  static const Color ink = Color(0xFF1A2421);
  static const Color muted = Color(0xFF64726D);
  static const Color borderSubtle = Color(0xFFEAE6DF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
}

class MasroufiTheme {
  MasroufiTheme._();

  static ThemeData buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MasroufiColors.emeraldMa,
      primary: MasroufiColors.emeraldMa,
      secondary: MasroufiColors.amberMa,
      error: MasroufiColors.terracotta,
      surface: MasroufiColors.surfaceLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MasroufiColors.canvas,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: MasroufiColors.ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: MasroufiColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: MasroufiColors.ink,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        bodyMedium: TextStyle(
          color: MasroufiColors.ink,
          fontSize: 13,
        ),
        bodySmall: TextStyle(
          color: MasroufiColors.muted,
          fontSize: 11,
        ),
      ),
      cardTheme: CardThemeData(
        color: MasroufiColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: MasroufiColors.ink.withValues(alpha: 0.06),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MasroufiColors.ink,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static BoxDecoration m3CardDecoration({Color? backgroundColor}) {
    return BoxDecoration(
      color: backgroundColor ?? MasroufiColors.surfaceLight,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: MasroufiColors.ink.withValues(alpha: 0.05),
      ),
      boxShadow: [
        BoxShadow(
          color: MasroufiColors.ink.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: MasroufiColors.ink.withValues(alpha: 0.04),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }
}
