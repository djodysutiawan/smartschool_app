// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color brand800 = Color(0xFF0F3D99);
  static const Color brand700 = Color(0xFF1750C0);
  static const Color brand600 = Color(0xFF1F63DB);
  static const Color brand500 = Color(0xFF3582F0);
  static const Color brand100 = Color(0xFFD9EBFF);
  static const Color brand50 = Color(0xFFEEF6FF);

  // Surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF8FAFC);
  static const Color surface3 = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color border2 = Color(0xFFCBD5E1);

  // Text
  static const Color text = Color(0xFF0F172A);
  static const Color text2 = Color(0xFF334155);
  static const Color text3 = Color(0xFF64748B);
  static const Color text4 = Color(0xFF94A3B8);

  // Status
  static const Color green = Color(0xFF15803D);
  static const Color greenBg = Color(0xFFF0FDF4);
  static const Color yellow = Color(0xFFA16207);
  static const Color yellowBg = Color(0xFFFEFCE8);
  static const Color red = Color(0xFFDC2626);
  static const Color redBg = Color(0xFFFFF0F0);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleBg = Color(0xFFFDF4FF);
  static const Color orange = Color(0xFFC2410C);
  static const Color orangeBg = Color(0xFFFFF7ED);

  static Color roleColor(String role) {
    return switch (role) {
      'admin' => brand600,
      'guru' => const Color(0xFFBE185D),
      'guru_piket' => const Color(0xFFD97706),
      'siswa' => const Color(0xFF059669),
      'orang_tua' => purple,
      _ => text3,
    };
  }

  static String roleLabel(String role) {
    return switch (role) {
      'admin' => 'Administrator',
      'guru' => 'Guru',
      'guru_piket' => 'Guru Piket',
      'siswa' => 'Siswa',
      'orang_tua' => 'Orang Tua',
      _ => role,
    };
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brand600,
        brightness: Brightness.light,
        primary: AppColors.brand600,
        onPrimary: Colors.white,
        secondary: AppColors.brand500,
        surface: AppColors.surface,
        error: AppColors.red,
      ),
      scaffoldBackgroundColor: AppColors.surface3,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          borderSide: const BorderSide(color: AppColors.brand600, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppColors.text3, fontSize: 14),
        hintStyle: const TextStyle(color: AppColors.text4, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand600,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.1,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: AppColors.text2),
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 0,
      ),
    );
  }
}
