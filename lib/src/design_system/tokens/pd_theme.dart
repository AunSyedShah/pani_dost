import 'package:flutter/material.dart';

import 'pd_colors.dart';
import 'pd_radius.dart';
import 'pd_spacing.dart';
import 'pd_typography.dart';

class PDTheme {
  PDTheme._();

  static ThemeData get light => _buildTheme(
    colorScheme: PDColors.lightScheme,
    brightness: Brightness.light,
  );

  static ThemeData get dark => _buildTheme(
    colorScheme: PDColors.darkScheme,
    brightness: Brightness.dark,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Brightness brightness,
  }) {
    final bool isDark = brightness == Brightness.dark;

    final Color scaffoldColor =
    isDark ? PDColors.darkBackground : PDColors.background;

    final Color surfaceColor = isDark ? PDColors.darkSurface : PDColors.surface;

    final Color textColor =
    isDark ? PDColors.darkTextPrimary : PDColors.textPrimary;

    final Color secondaryTextColor =
    isDark ? PDColors.darkTextSecondary : PDColors.textSecondary;

    final Color borderColor = isDark ? PDColors.darkBorder : PDColors.border;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme: PDTypography.textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),

      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldColor,
        foregroundColor: textColor,
        titleTextStyle: PDTypography.textTheme.titleLarge?.copyWith(
          color: textColor,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),

      iconTheme: IconThemeData(
        color: secondaryTextColor,
        size: 24,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: PDColors.primary,
          foregroundColor: PDColors.white,
          disabledBackgroundColor:
          isDark ? PDColors.darkSurfaceSoft : PDColors.surfaceSoft,
          disabledForegroundColor: PDColors.textMuted,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: PDSpacing.lg,
            vertical: PDSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          foregroundColor: PDColors.primary,
          side: BorderSide(color: borderColor),
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: PDSpacing.lg,
            vertical: PDSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PDColors.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: PDSpacing.md,
            vertical: PDSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PDRadius.md),
          ),
          textStyle: PDTypography.textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PDSpacing.lg,
          vertical: PDSpacing.md,
        ),
        hintStyle: PDTypography.textTheme.bodyMedium?.copyWith(
          color: PDColors.textMuted,
        ),
        labelStyle: PDTypography.textTheme.bodyMedium?.copyWith(
          color: secondaryTextColor,
          fontWeight: FontWeight.w600,
        ),
        errorStyle: PDTypography.textTheme.bodySmall?.copyWith(
          color: PDColors.error,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: secondaryTextColor,
        suffixIconColor: secondaryTextColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PDRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PDRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PDRadius.md),
          borderSide: const BorderSide(
            color: PDColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PDRadius.md),
          borderSide: const BorderSide(color: PDColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PDRadius.md),
          borderSide: const BorderSide(
            color: PDColors.error,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}