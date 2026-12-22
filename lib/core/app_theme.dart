import 'package:flutter/material.dart';

class AppTheme {
  static const Color obsidian = Color(0xFF181820);
  static const Color royalGold = Color(0xFFD4AF37);
  static const Color softChampagne = Color(0xFFF8F4EC);
  static const Color cardMint = Color(0xFFEAF6F6);
  static const Color fieldGrey = Color(0xFFE5E5E5);
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color dangerRed = Color(0xFFC62828);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: obsidian,
        primary: obsidian,
        secondary: royalGold,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: obsidian,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: obsidian,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: obsidian,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
