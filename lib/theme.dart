import 'package:flutter/material.dart';

class AppColors {
  static const night = Color(0xFF0D1F17);
  static const moss = Color(0xFF16301F);
  static const leaf = Color(0xFF2B5A3A);
  static const lime = Color(0xFFC6F16B);
  static const sun = Color(0xFFFFB547);
  static const clay = Color(0xFFE8673A);
  static const water = Color(0xFF6FB8D2);
  static const text = Color(0xFFF2F5EC);
  static const textDim = Color(0xB3F2F5EC);
  static const textFaint = Color(0x73F2F5EC);

  static const padi = Color(0xFF58A33F);
  static const jagung = Color(0xFFD9C24A);
  static const cabai = Color(0xFFE5553A);
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.night,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.lime,
      onPrimary: AppColors.night,
      surface: AppColors.night,
      onSurface: AppColors.text,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.moss,
      contentTextStyle: TextStyle(color: AppColors.text),
    ),
  );
}

/// Format angka gaya Indonesia: koma sebagai pemisah desimal.
String idNum(double v, [int frac = 1]) =>
    v.toStringAsFixed(frac).replaceAll('.', ',');
