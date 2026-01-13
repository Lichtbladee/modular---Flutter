import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // LinkedIn Colors
  static const Color linkedInBlue = Color(0xFF0077B5);
  static const Color linkedInDarkBlue = Color(0xFF004182);
  static const Color linkedInGray = Color(0xFF666666);
  static const Color linkedInLightGray = Color(0xFFE8E8E8);
  static const Color linkedInWhite = Color(0xFFFFFFFF);
  static const Color linkedInBlack = Color(0xFF000000);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: linkedInBlue,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.openSansTextTheme().apply(
        bodyColor: linkedInBlack,
        displayColor: linkedInBlack,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: linkedInWhite,
        foregroundColor: linkedInBlack,
        elevation: 1,
        centerTitle: false,
      ),
      scaffoldBackgroundColor: linkedInLightGray,
      cardTheme: const CardThemeData(
        color: linkedInWhite,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),

      // 🔹 Global Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: linkedInBlue,
          foregroundColor: linkedInWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: linkedInBlue,
          side: const BorderSide(color: linkedInBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: linkedInGray,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: linkedInBlue,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.openSansTextTheme().apply(
        bodyColor: linkedInWhite,
        displayColor: linkedInWhite,
      ),
      scaffoldBackgroundColor: const Color(0xFF1B1F23),
      cardTheme: const CardThemeData(
        color: Color(0xFF2D3339),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),

      // 🔹 Dark Mode Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: linkedInBlue,
          foregroundColor: linkedInWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: linkedInBlue,
          side: const BorderSide(color: linkedInBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: linkedInLightGray,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
