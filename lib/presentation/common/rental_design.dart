import 'package:flutter/material.dart';

/// Tokens for the approved rental redesign. The legacy app theme remains
/// unchanged until each screen has been reviewed.
abstract final class RentalDesign {
  static const background = Color(0xFFF4F5F1);
  static const ink = Color(0xFF161815);
  static const lime = Color(0xFFEAFD35);
  static const surface = Colors.white;
  static const muted = Color(0xFF70756B);
  static const border = Color(0xFFE5E7E0);
  static const danger = Color(0xFFB3261E);
  static const green = Color(0xFF25653D);
  static const radius = 22.0;
  static const greenTint = Color(0xFFE4F1E6);
  static const warning = Color(0xFF996410);
  static const warningTint = Color(0xFFFFF4D9);
  static const dangerTint = Color(0xFFFCE8E6);
  static const unreadTint = Color(0xFFFCFDE9);
  static const unreadBorder = Color(0xFFE0E9A6);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light(
      primary: green,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: ink,
      error: danger,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,
      hintStyle: const TextStyle(fontSize: 14, color: muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: green, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lime,
        foregroundColor: ink,
        elevation: 0,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
