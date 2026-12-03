import 'package:flutter/material.dart';

class AppColors {
  static const maroon = Color(0xFF880C25);
  static const blush = Color(0xFFF8DADA);
  static const background = Color(0xFFF7F5F8);
  static const navBar = Color(0xFFFCE8E8);
  static const text = Color(0xFF1D1B1E);
  static const subtext = Color(0xFF4F4548);
  static const outline = Color(0xFF7D7679);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.maroon,
    primary: AppColors.maroon,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 24, color: AppColors.text),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.navBar,
      indicatorColor: AppColors.blush,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.outline),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
  );
}
