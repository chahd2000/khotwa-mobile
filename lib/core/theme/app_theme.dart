import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Thème Material 3 : grands rayons, ombres très douces, beaucoup d'air,
/// titres affirmés. Même palette qu'avant, style plus actuel.
class AppTheme {
  AppTheme._();

  static const font = 'Tajawal';
  static const radius = 22.0;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      onPrimary: Colors.white,
      secondary: AppColors.amber,
      error: AppColors.red,
      surface: AppColors.surface,
      onSurface: AppColors.navy,
    );

    const text = TextTheme(
      displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.2),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.25),
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.3),
      titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.35),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy, height: 1.4),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navy),
      bodyLarge: TextStyle(fontSize: 16, height: 1.75, color: AppColors.navy),
      bodyMedium: TextStyle(fontSize: 14.5, height: 1.6, color: AppColors.navy),
      bodySmall: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.muted),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      labelSmall: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
    );

    OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );

    final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return ThemeData(
      useMaterial3: true,
      fontFamily: font,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: field(AppColors.line),
        enabledBorder: field(AppColors.line),
        focusedBorder: field(AppColors.blue, 1.8),
        errorBorder: field(AppColors.red),
        focusedErrorBorder: field(AppColors.red, 1.8),
        errorStyle: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600),
        prefixIconColor: AppColors.faint,
        labelStyle: const TextStyle(color: AppColors.muted),
        hintStyle: const TextStyle(color: AppColors.faint),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 54),
          elevation: 0,
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w800, fontSize: 15.5),
          shape: pill,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.blue,
          minimumSize: const Size(48, 50),
          side: const BorderSide(color: AppColors.line, width: 1.2),
          backgroundColor: AppColors.surface,
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
          shape: pill,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.blue,
          textStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
          shape: pill,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.blueSoft,
        secondarySelectedColor: AppColors.blueSoft,
        side: const BorderSide(color: AppColors.line),
        shape: const StadiumBorder(),
        labelStyle: const TextStyle(fontFamily: font, fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 13),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(pill),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? AppColors.navy : AppColors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.navy,
          ),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: font, fontWeight: FontWeight.w700)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: AppColors.blueSoft,
        indicatorShape: const StadiumBorder(),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: font,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.selected) ? AppColors.navy : AppColors.faint,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? AppColors.blue : AppColors.faint, size: 24),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.green : Colors.transparent,
        ),
        side: const BorderSide(color: AppColors.faint, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.green : AppColors.greySoft,
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentTextStyle: const TextStyle(fontFamily: font, color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.line,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        iconColor: AppColors.blue,
        collapsedIconColor: AppColors.faint,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        iconColor: AppColors.blue,
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navy),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.blue),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1, thickness: 1),
    );
  }
}
