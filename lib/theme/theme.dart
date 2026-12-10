import 'package:flutter/material.dart';

import 'colors.dart';

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: const ColorScheme.light(
    primary: CustomColors.navy,
    onPrimary: Colors.white,
    secondary: CustomColors.gold,
    onSecondary: CustomColors.navy,

    surface: CustomColors.surface,

    onSurface: CustomColors.ink,
    
    onSurfaceVariant: CustomColors.mutedInk,
    outline: CustomColors.gold,
    outlineVariant: CustomColors.border,
      surfaceContainerHighest: CustomColors.surfaceRaised,
    error: CustomColors.statusError,
    onError: Colors.white,
  ),
  textTheme: Typography.whiteRedmond.apply(
    bodyColor: CustomColors.ink,
    displayColor: CustomColors.ink,
  ),
  scaffoldBackgroundColor: CustomColors.page,
  cardColor: CustomColors.surface,  
  appBarTheme: const AppBarTheme(
    backgroundColor: CustomColors.navy, 
    foregroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    color: CustomColors.surface,
    elevation: 1,
    shadowColor: CustomColors.navy.withValues(alpha: 0.08),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: CustomColors.gold.withValues(alpha: 0.3)),
    ),
  ),
  dividerTheme: const DividerThemeData(color: CustomColors.border),
  inputDecorationTheme: _inputDecorationTheme(
    fillColor: CustomColors.surface,
    borderColor: CustomColors.border,
    focusColor: CustomColors.gold,
    labelColor: CustomColors.mutedInk,
  ),
  elevatedButtonTheme: _elevatedButtonTheme(
    backgroundColor: CustomColors.gold,
    foregroundColor: CustomColors.navy,
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: CustomColors.deepGold),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: CustomColors.deepGold,
      side: const BorderSide(color: CustomColors.gold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: CustomColors.surface,
    selectedItemColor: CustomColors.deepGold,
    unselectedItemColor: CustomColors.mutedInk,
    elevation: 8,
    type: BottomNavigationBarType.fixed,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: CustomColors.deepGold,
  ),
  iconTheme: const IconThemeData(color: CustomColors.darkGold),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: CustomColors.gold,
    foregroundColor: CustomColors.navy,
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: CustomColors.navy,
    contentTextStyle: TextStyle(color: Colors.white),
    behavior: SnackBarBehavior.floating,
  ),
);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: CustomColors.lightBlue,
    onPrimary: CustomColors.darkNavy,
    secondary: CustomColors.darkGold,
    onSecondary: CustomColors.darkNavy,
    surface: CustomColors.darkSurface,
    onSurface: CustomColors.darkInk,
    onSurfaceVariant: CustomColors.darkMutedInk,
    outline: CustomColors.darkGold,
    outlineVariant: CustomColors.darkBorder,
    surfaceContainerHighest: CustomColors.darkRaisedSurface,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
  ),
  textTheme: Typography.whiteRedmond.apply(
    bodyColor: CustomColors.darkInk,
    displayColor: CustomColors.darkInk,
  ),
  scaffoldBackgroundColor: CustomColors.darkPage,
  cardColor: CustomColors.darkSurface,
  appBarTheme: const AppBarTheme(
    backgroundColor: CustomColors.darkNavy,
    foregroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
      color: CustomColors.darkSurface,
    elevation: 1,
    shadowColor: Colors.black.withValues(alpha: 0.2),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: CustomColors.darkGold.withValues(alpha: 0.25)),
    ),
  ),
  dividerTheme: const DividerThemeData(color: CustomColors.darkBorder),
  inputDecorationTheme: _inputDecorationTheme(
    fillColor: CustomColors.darkSurface,
    borderColor: CustomColors.darkBorder,
    focusColor: CustomColors.darkGold,
    labelColor: CustomColors.darkMutedInk,
  ),
  elevatedButtonTheme: _elevatedButtonTheme(
    backgroundColor: CustomColors.darkGold,
    foregroundColor: CustomColors.darkNavy,
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: CustomColors.darkGold),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: CustomColors.darkGold,
        side: const BorderSide(color: CustomColors.darkGold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: CustomColors.darkSurface,
    selectedItemColor: CustomColors.darkGold,
    unselectedItemColor: CustomColors.darkMutedInk,
    elevation: 8,
    type: BottomNavigationBarType.fixed,
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: CustomColors.darkGold,
  ),
  iconTheme: const IconThemeData(color: CustomColors.darkGold),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: CustomColors.darkGold,
    foregroundColor: CustomColors.darkNavy,
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: CustomColors.darkSurface,
    contentTextStyle: TextStyle(color: CustomColors.darkInk),
    behavior: SnackBarBehavior.floating,
  ),
);

InputDecorationTheme _inputDecorationTheme({
  required Color fillColor,
   required Color borderColor,
    required Color focusColor,
  required Color labelColor,
}) {
  OutlineInputBorder border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecorationTheme(
    filled: true,
    fillColor: fillColor,
    border: border(borderColor),
    enabledBorder: border(borderColor),
      focusedBorder: border(focusColor, width: 1.5),
    errorBorder: border(CustomColors.statusError),
    focusedErrorBorder: border(CustomColors.statusError, width: 1.5),
      floatingLabelStyle: TextStyle(color: focusColor),
    labelStyle: TextStyle(color: labelColor),
    iconColor: focusColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

ElevatedButtonThemeData _elevatedButtonTheme({
  required Color backgroundColor,
  required Color foregroundColor,
}) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0,
      minimumSize: const Size(64, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
