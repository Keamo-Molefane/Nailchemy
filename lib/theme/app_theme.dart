import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: AppColors.cream,

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.deepMauve,
      primary: AppColors.deepMauve,
      secondary: AppColors.periwinkleBlue,
      surface: AppColors.cream,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.deepPlum,
      elevation: 0,
      centerTitle: false,
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.deepPlum),
      bodyMedium: TextStyle(color: AppColors.deepPlum),
      titleLarge: TextStyle(
        color: AppColors.deepPlum,
        fontWeight: FontWeight.w600,
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.deepMauve,
      foregroundColor: Colors.white,
    ),

    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: AppColors.deepMauve.withValues(alpha: 0.15),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.deepMauve
              : AppColors.slateBlue,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? AppColors.deepMauve : AppColors.slateBlue,
        );
      }),
    ),
  );
}
