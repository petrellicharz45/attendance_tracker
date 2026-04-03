import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF080C14);
  static const Color surface = Color(0xFF0F1623);
  static const Color card = Color(0xFF151E2E);
  static const Color cardHi = Color(0xFF1A2438);
  static const Color border = Color(0xFF1E2D45);
  static const Color borderHi = Color(0xFF2A3F5F);
  static const Color accent = Color(0xFFF97316);
  static const Color accentDim = Color(0xFF7C3A0D);
  static const Color accentGlow = Color(0x33F97316);
  static const Color green = Color(0xFF22C55E);
  static const Color greenDim = Color(0xFF14532D);
  static const Color red = Color(0xFFEF4444);
  static const Color redDim = Color(0xFF7F1D1D);
  static const Color yellow = Color(0xFFEAB308);
  static const Color blue = Color(0xFF60A5FA);
  static const Color purple = Color(0xFFA78BFA);
  static const Color muted = Color(0xFF4B6080);
  static const Color text = Color(0xFFE8F0FE);
  static const Color textSub = Color(0xFF7A95B8);
}

ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.bg,
  primaryColor: AppColors.accent,
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: AppColors.accent,
    secondary: AppColors.green,
    surface: AppColors.surface,
    error: AppColors.red,
    onPrimary: AppColors.text,
    onSecondary: AppColors.text,
    onSurface: AppColors.text,
    onError: AppColors.text,
  ),
  fontFamily: 'DM Sans',
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.surface,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: AppColors.text,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
    iconTheme: IconThemeData(color: AppColors.textSub),
  ),
  cardTheme: CardThemeData(
    color: AppColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: AppColors.border),
    ),
    margin: EdgeInsets.zero,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.borderHi),
    ),
    hintStyle: const TextStyle(color: AppColors.muted),
    labelStyle: const TextStyle(color: AppColors.muted),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.text,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  ),
);
