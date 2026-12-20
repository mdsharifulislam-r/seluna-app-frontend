import 'package:flutter/material.dart';
import 'package:travel_seluna_app/core/theme/app_radius.dart';
import 'package:travel_seluna_app/core/theme/app_typography.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';

/// Seluna theme: light, warm, soft beige. The app is light-only, so both
/// [light] and [dark] resolve to the same palette.
abstract final class AppTheme {
  static ThemeData get light => _build(ThemeColor.light);

  static ThemeData get dark => _build(ThemeColor.dark);

  static ThemeData _build(ThemeColor c) {
    final scheme = ColorScheme.light(
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryLight,
      onPrimaryContainer: c.text,
      secondary: c.secondary,
      onSecondary: c.text,
      secondaryContainer: c.secondary,
      onSecondaryContainer: c.text,
      tertiary: c.warning,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerHighest: c.surface3,
      outline: c.borderStrong,
      outlineVariant: c.border,
      error: c.error,
      onError: Colors.white,
      errorContainer: c.error.withValues(alpha: 0.12),
      onErrorContainer: c.error,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.border,
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
      textTheme: AppTypography.textTheme(c.text),
      primaryTextTheme: AppTypography.textTheme(c.text),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: c.background,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: c.text),
        titleTextStyle: AppTypography.headingSemiBold4.copyWith(color: c.text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        hintStyle: TextStyle(color: c.textSubtle),
        border: inputBorder(c.border),
        enabledBorder: inputBorder(c.border),
        focusedBorder: inputBorder(c.primary, 1.4),
        errorBorder: inputBorder(c.error),
        focusedErrorBorder: inputBorder(c.error, 1.4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.primary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: c.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface3,
        selectedColor: c.primary,
        side: BorderSide(color: c.border),
        labelStyle: TextStyle(color: c.text),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.25),
        selectionHandleColor: c.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      extensions: [c],
    );
  }
}
