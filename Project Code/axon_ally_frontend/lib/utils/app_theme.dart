import 'package:flutter/material.dart';

class AppTheme {
  // Define your core brand colors
  static const Color primaryColor = Color(0xFF6A5AE0); // Your main purple

  // --- DEFINITIVE FIX: Added the missing accent colors ---
  static const Color cyanAccent = Color(0xFF00B8D4);
  static const Color greenAccent = Color(0xFF00C853);
  // --- END FIX ---

  static const Color lightCreamBackground = Color(0xFFFBFBF8);

  // --- Final Light Theme ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightCreamBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      background: lightCreamBackground,
      secondary: const Color(0xFFE8E8F0),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
      iconTheme: IconThemeData(color: Colors.black),
    ),
  );
}
