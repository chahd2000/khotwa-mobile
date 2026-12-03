import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Thème Material 3 aux couleurs et à la typographie de la maquette :
/// Tajawal, titres 24–30 px extra-gras, corps 14 px, légendes 11 px.
class AppTheme {
  AppTheme._();

  static const font = 'Tajawal';
  static const radius = 20.0;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      onPrimary: Colors.white,
      secondary: AppColors.amber,
      error: AppColors.red,
      surface: Colors.white,
      onSurface: AppColors.navy,
    );

    const text = TextTheme(
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy),
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy),
      titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navy),
      bodyLarge: TextStyle(fontSize: 15, height: 1.8, color: AppColors.navy),
      bodyMedium: TextStyle(fontSize: 14, height: 1.7, color: AppColors.navy),
      bodySmall: TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
    );

    final roundedField = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AppColors.line),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: font,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.mint,
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: font,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: roundedField,
        enabledBorder: roundedField,
        focusedBorder: roundedField.copyWith(
          borderSide: const BorderSide(color: AppColors.blue, width: 1.6),
        ),
        errorBorder: roundedField.copyWith(borderSide: const BorderSide(color: AppColors.red)),
        focusedErrorBorder: roundedField.copyWith(
          borderSide: const BorderSide(color: AppColors.red, width: 1.6),
        ),
        errorStyle: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600),
        prefixIconColor: AppColors.faint,
        labelStyle: const TextStyle(color: AppColors.muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.blue,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: AppColors.line),
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.blue,
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.blueSoft,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: font,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.selected) ? AppColors.blue : AppColors.faint,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? AppColors.blue : AppColors.faint,
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.green : Colors.transparent,
        ),
        side: const BorderSide(color: AppColors.faint, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: TextStyle(fontFamily: font, color: Colors.white, fontSize: 14),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    );
  }
}
