import 'package:flutter/material.dart';

class AppTheme {
  // Цветовая палитра: Ультрасовременная (Blue to Purple)
  static const Color primaryBlue = Color(0xFF4A00E0);
  static const Color primaryPurple = Color(0xFF8E2DE2);
  static const Color accentGreen = Color(0xFF00C9FF); // Modern Cyan-Green
  static const Color successGreen = Color(0xFF34C759); // iOS style success
  static const Color accentRed = Color(0xFFFF3B30); // iOS style danger
  static const Color textPrimary = Color(0xFF1D1D1F); // Apple style dark
  static const Color textSecondary = Color(0xFF86868B);
  
  // Глобальный фоновый градиент (Soft pastel blue to purple)
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFE4EBF5), Color(0xFFF3E7F9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter', // Fallbacks to system font neatly
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: primaryPurple,
        secondary: primaryBlue,
        surface: Colors.transparent, // Важно для просвечивания фона
      ),
      scaffoldBackgroundColor: Colors.transparent, // Фоном будет служить глобальный контейнер
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -1),
        titleLarge: TextStyle(color: textPrimary, fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.5),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(), // iOS-style fade+slide for smooth transitions
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
