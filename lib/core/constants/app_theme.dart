import 'package:flutter/material.dart';

class AppTheme {
  // === COLOR PALETTE ===
  static const Color bgDeep = Color(0xFF0A0E1A);
  static const Color bgCard = Color(0xFF111827);
  static const Color bgSurface = Color(0xFF1C2333);
  static const Color primary = Color(0xFF00D4FF); // Cyan accent
  static const Color secondary = Color(0xFF7C3AED); // Purple accent
  static const Color accent = Color(0xFFFF6B35); // Orange highlight
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);
  static const Color borderColor = Color(0xFF1E293B);

  // Saaty scale colors
  static const List<Color> saatyColors = [
    Color(0xFF10B981), // 1 - Equal
    Color(0xFF34D399),
    Color(0xFF6EE7B7),
    Color(0xFFF59E0B), // 4 - Moderate
    Color(0xFFFBBF24),
    Color(0xFFFCD34D),
    Color(0xFFFF6B35), // 7 - Strong
    Color(0xFFFF8C61),
    Color(0xFFEF4444), // 9 - Extreme
  ];

  static ThemeData get darkTheme => ThemeData(
        useMaterial3:
            true, // Mengaktifkan Material 3 untuk UI yang lebih modern
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: secondary,
          surface: bgCard,
          error: error,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),
        // PERBAIKAN: Menggunakan CardThemeData
        cardTheme: CardThemeData(
          color: bgCard,
          elevation: 0,
          margin: const EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: borderColor, width: 1),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: bgDeep,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: bgSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          labelStyle: const TextStyle(color: textSecondary),
          hintStyle: const TextStyle(color: textMuted),
        ),
        textTheme: const TextTheme(
          displayLarge:
              TextStyle(color: textPrimary, fontWeight: FontWeight.w800),
          displayMedium:
              TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
          bodyLarge: TextStyle(color: textPrimary),
          bodyMedium: TextStyle(color: textSecondary),
          labelSmall: TextStyle(color: textMuted),
        ),
        dividerTheme: const DividerThemeData(
          color: borderColor,
          thickness: 1,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: bgDeep,
          shape: CircleBorder(),
        ),
      );
}
