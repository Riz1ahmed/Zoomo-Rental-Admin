import 'package:flutter/material.dart';

import 'rental_design.dart';

/// Compatibility names for existing presentation state; all colors source
/// the common approved rental palette.
abstract final class AppColors {
  static const background = RentalDesign.background;
  static const surface = RentalDesign.surface;
  static const surfaceHigh = RentalDesign.background;
  static const primary = RentalDesign.green;
  static const primaryDark = RentalDesign.green;
  static const danger = RentalDesign.danger;
  static const warning = RentalDesign.warning;
  static const textPrimary = RentalDesign.ink;
  static const textSecondary = RentalDesign.muted;
  static const border = RentalDesign.border;
}

ThemeData buildAppTheme() => RentalDesign.lightTheme.copyWith(
  appBarTheme: const AppBarTheme(
    backgroundColor: RentalDesign.background,
    foregroundColor: RentalDesign.ink,
    elevation: 0,
    centerTitle: false,
  ),
  cardTheme: CardThemeData(
    color: RentalDesign.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  textTheme: RentalDesign.lightTheme.textTheme.copyWith(
    titleLarge: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      color: RentalDesign.ink,
    ),
    titleMedium: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: RentalDesign.ink,
    ),
  ),
  dividerColor: RentalDesign.border,
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  dialogTheme: DialogThemeData(
    backgroundColor: RentalDesign.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: RentalDesign.lime,
      foregroundColor: RentalDesign.ink,
      minimumSize: const Size(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      backgroundColor: RentalDesign.surface,
      foregroundColor: RentalDesign.ink,
      side: const BorderSide(color: RentalDesign.border),
      minimumSize: const Size(0, 45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: RentalDesign.green,
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: RentalDesign.surface,
    selectedColor: RentalDesign.ink,
    side: const BorderSide(color: RentalDesign.border),
    labelStyle: const TextStyle(color: RentalDesign.ink),
    secondaryLabelStyle: const TextStyle(color: Colors.white),
    showCheckmark: false,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
);
