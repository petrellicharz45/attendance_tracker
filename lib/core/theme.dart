import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF09111D);
  static const Color surface = Color(0xFF101A29);
  static const Color card = Color(0xFF142133);
  static const Color cardHi = Color(0xFF19293E);
  static const Color border = Color(0xFF223246);
  static const Color borderHi = Color(0xFF314963);
  static const Color accent = Color(0xFF4FB848);
  static const Color accentDim = Color(0xFF234F1C);
  static const Color accentGlow = Color(0x334FB848);
  static const Color green = Color(0xFF3FAE4B);
  static const Color greenDim = Color(0xFF14532D);
  static const Color red = Color(0xFFEF4444);
  static const Color redDim = Color(0xFF7F1D1D);
  static const Color yellow = Color(0xFFEAB308);
  static const Color blue = Color(0xFF60A5FA);
  static const Color purple = Color(0xFFA78BFA);
  static const Color muted = Color(0xFF6C809D);
  static const Color text = Color(0xFFE8F0FE);
  static const Color textSub = Color(0xFF93A9C7);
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
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.border),
    ),
    margin: EdgeInsets.zero,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.accent),
    ),
    hintStyle: const TextStyle(color: AppColors.muted),
    labelStyle: const TextStyle(color: AppColors.muted),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.text,
      side: const BorderSide(color: AppColors.borderHi),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    ),
  ),
);
