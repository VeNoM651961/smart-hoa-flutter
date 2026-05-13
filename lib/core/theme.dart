import 'package:flutter/material.dart';

class AppTheme {
  // ─── Основная палитра ───────────────────────────────────────────────────────
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color primaryBlue   = Color(0xFF4F46E5);
  static const Color accentMint    = Color(0xFF10B981); // Emerald green
  static const Color accentOrange  = Color(0xFFF59E0B); // Amber
  static const Color accentBlue    = Color(0xFF3B82F6); // Sky blue
  static const Color accentPink    = Color(0xFFEC4899); // Pink

  // ─── Статусы ────────────────────────────────────────────────────────────────
  static const Color statusNew        = Color(0xFF3B82F6); // blue
  static const Color statusInProgress = Color(0xFFF59E0B); // amber
  static const Color statusDone       = Color(0xFF10B981); // green
  static const Color statusRejected   = Color(0xFFEF4444); // red

  // ─── Текст ──────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted     = Color(0xFF9CA3AF);

  // ─── Успех / Ошибка ─────────────────────────────────────────────────────────
  static const Color successGreen = Color(0xFF10B981);
  static const Color accentRed    = Color(0xFFEF4444);

  // ─── Градиенты ──────────────────────────────────────────────────────────────
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFEDE9FE), Color(0xFFE0E7FF), Color(0xFFECFDF5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF6D28D9), Color(0xFF4338CA), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Тени / Glow ────────────────────────────────────────────────────────────
  static List<BoxShadow> get purpleGlow => [
    BoxShadow(
      color: primaryPurple.withOpacity(0.35),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get mintGlow => [
    BoxShadow(
      color: accentMint.withOpacity(0.35),
      blurRadius: 20,
      spreadRadius: 0,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 20,
      spreadRadius: 0,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: const Color(0xFF7C3AED).withOpacity(0.08),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  // ─── Радиусы ────────────────────────────────────────────────────────────────
  static const double radiusSm = 10.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 28.0;
  static const double radiusFull = 100.0;

  // ─── Тема ───────────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: primaryPurple,
        secondary: accentMint,
        surface: Colors.transparent,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge:  TextStyle(color: textPrimary,   fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1.0),
        displayMedium: TextStyle(color: textPrimary,   fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge:    TextStyle(color: textPrimary,   fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
        titleMedium:   TextStyle(color: textPrimary,   fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge:     TextStyle(color: textPrimary,   fontSize: 15, height: 1.5),
        bodyMedium:    TextStyle(color: textSecondary, fontSize: 13, height: 1.4),
        labelSmall:    TextStyle(color: textMuted,     fontSize: 11, letterSpacing: 0.3),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS:     CupertinoPageTransitionsBuilder(),
        },
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
