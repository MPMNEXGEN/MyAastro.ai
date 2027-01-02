import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MyAstro AI — Spiritual theme built to compete with AstroSage.com
/// Palette: Deep purple (spirit), Saffron (sacred fire), Gold (divine light),
/// Cream parchment (vedic scrolls), Emerald (auspicious).
class AppTheme {
  // ---------- Core sacred colors ----------
  static const primaryPurple = Color(0xFF2D1B4E);   // deep spirit
  static const purpleDeep = Color(0xFF1A0F2B);      // darker spirit
  static const purpleSoft = Color(0xFF4B2C73);      // medium spirit
  static const saffron = Color(0xFFFF8C00);         // sacred fire
  static const saffronSoft = Color(0xFFFDEBD3);     // saffron tint
  static const saffronGlow = Color(0x33FF8C00);     // saffron glow overlay
  static const gold = Color(0xFFD4AF37);            // divine light
  static const goldSoft = Color(0x1AD4AF37);        // gold tint
  static const parchment = Color(0xFFFAF3E7);       // vedic scroll
  static const parchmentDeep = Color(0xFFF1E6D2);   // scroll shadow
  static const emerald = Color(0xFF2E8B57);         // auspicious
  static const ink = Color(0xFF2B1608);             // vedic ink
  static const inkSoft = Color(0xFF4A3728);         // soft ink
  static const mist = Color(0xFF8A7A6A);            // muted parchment

  // ---------- ThemeData ----------
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: parchment,
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryPurple,
        unselectedItemColor: mist,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: parchmentDeep, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: parchmentDeep, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: saffron, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.notoSansTextTheme(base.textTheme).copyWith(
        displayLarge: const TextStyle(
          fontFamily: 'Noto Sans Devanagari',
          fontWeight: FontWeight.w900,
          color: primaryPurple,
          fontSize: 32,
        ),
        headlineLarge: const TextStyle(
          fontWeight: FontWeight.w900,
          color: primaryPurple,
          fontSize: 26,
        ),
        headlineMedium: const TextStyle(
          fontWeight: FontWeight.w800,
          color: ink,
          fontSize: 20,
        ),
        titleLarge: const TextStyle(
          fontWeight: FontWeight.w800,
          color: ink,
          fontSize: 18,
        ),
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w700,
          color: inkSoft,
          fontSize: 16,
        ),
        bodyLarge: const TextStyle(
          fontWeight: FontWeight.w500,
          color: ink,
          fontSize: 15,
          height: 1.5,
        ),
        bodyMedium: const TextStyle(
          fontWeight: FontWeight.w500,
          color: inkSoft,
          fontSize: 13,
          height: 1.5,
        ),
        labelLarge: const TextStyle(
          fontWeight: FontWeight.w700,
          color: mist,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: saffronGlow,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            letterSpacing: 0.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryPurple,
          side: const BorderSide(color: primaryPurple, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: saffron,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: CircleBorder(),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: purpleDeep,
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: primaryPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: primaryPurple,
        selectedItemColor: saffron,
        unselectedItemColor: purpleSoft,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: purpleSoft,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: purpleDeep, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: purpleDeep, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: saffron, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.notoSansTextTheme(base.textTheme).copyWith(
        displayLarge: const TextStyle(
          fontFamily: 'Noto Sans Devanagari',
          fontWeight: FontWeight.w900,
          color: saffron,
          fontSize: 32,
        ),
        headlineLarge: const TextStyle(
          fontWeight: FontWeight.w900,
          color: saffron,
          fontSize: 26,
        ),
        headlineMedium: const TextStyle(
          fontWeight: FontWeight.w800,
          color: parchment,
          fontSize: 20,
        ),
        titleLarge: const TextStyle(
          fontWeight: FontWeight.w800,
          color: parchment,
          fontSize: 18,
        ),
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w700,
          color: parchment,
          fontSize: 16,
        ),
        bodyLarge: const TextStyle(
          fontWeight: FontWeight.w500,
          color: parchment,
          fontSize: 15,
          height: 1.5,
        ),
        bodyMedium: const TextStyle(
          fontWeight: FontWeight.w500,
          color: mist,
          fontSize: 13,
          height: 1.5,
        ),
        labelLarge: const TextStyle(
          fontWeight: FontWeight.w700,
          color: saffronSoft,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: purpleDeep,
          elevation: 6,
          shadowColor: saffronGlow,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            letterSpacing: 0.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: saffron,
          side: const BorderSide(color: saffron, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: saffron,
        foregroundColor: purpleDeep,
        elevation: 8,
        shape: CircleBorder(),
      ),
    );
  }

  // ---------- Gradient helpers ----------
  static LinearGradient get saffronGradient => const LinearGradient(
        colors: [Color(0xFFFF8C00), Color(0xFFE65100)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get spiritGradient => const LinearGradient(
        colors: [primaryPurple, purpleSoft],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get parchmentGradient => const LinearGradient(
        colors: [Color(0xFFFAF3E7), Color(0xFFF1E6D2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get deepSpiritGradient => const LinearGradient(
        colors: [purpleDeep, primaryPurple, purpleSoft],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
