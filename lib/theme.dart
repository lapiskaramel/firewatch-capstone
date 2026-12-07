import 'package:flutter/material.dart';

/// Warna diambil dari variabel CSS di versi React (index.css).
class AppColors {
  static const red = Color(0xFFE62F22);
  static const redDark = Color(0xFFB91F18);
  static const orange = Color(0xFFF0642B);
  static const yellow = Color(0xFFF4B72A);
  static const green = Color(0xFF249B68);
  static const blue = Color(0xFF2C78D4);
  static const ink = Color(0xFF17212B);
  static const muted = Color(0xFF6B7885);
  static const line = Color(0xFFE5E9ED);
  static const bg = Color(0xFFF5F7F8);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.red,
      primary: AppColors.red,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );

  final textTheme = base.textTheme.apply(
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFFFF4F1),
      height: 70,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22,
          color: selected ? AppColors.red : const Color(0xFF82909C),
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 10,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.red : const Color(0xFF82909C),
        );
      }),
    ),
  );
}
