import 'package:flutter/material.dart';

@immutable
class ThemeColor extends ThemeExtension<ThemeColor> {
  const ThemeColor({
    required this.primary,
    required this.primaryHover,
    required this.primaryLight,
    required this.primaryDark,
    required this.onPrimary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.surface3,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.textSubtle,
    required this.success,
    required this.warning,
    required this.error,
    required this.danger,
    required this.info,
    required this.accent,
    required this.tertiary,
    required this.buttonGradientStart,
    required this.buttonGradientEnd,
    required this.primaryColor,
    required this.primaryGradient,
    required this.bgGradient,
    required this.primaryButtonGradient,
  });

  final Color primary;
  final Color primaryHover;
  final Color primaryLight;
  final Color primaryDark;
  final Color onPrimary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color surface3;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color textSubtle;
  final Color success;
  final Color warning;
  final Color error;
  final Color danger;
  final Color info;
  final Color accent;
  final Color tertiary;
  final Color buttonGradientStart;
  final Color buttonGradientEnd;
  final Color primaryColor;
  final Gradient primaryGradient;
  final Gradient bgGradient;
  final Gradient primaryButtonGradient;

  // ===================== DARK THEME (SELUNA) =====================

  static const ThemeColor dark = ThemeColor(
    primary: Color(0xFFC9A27E),
    primaryHover: Color(0xFF9A7456),
    primaryLight: Color(0xFFE2C4A3),
    primaryDark: Color(0xFF9A7456),
    onPrimary: Color(0xFF1A120C),
    secondary: Color(0xFFA8988A),

    background: Color(0xFF0E0A08),
    surface: Color(0xFF17110D),
    surfaceSecondary: Color(0xFF1F1712),
    surface3: Color(0xFF2A2019),
    border: Color(0xFF33271F),
    borderStrong: Color(0xFF4A392C),

    text: Color(0xFFF4ECE3),
    textSecondary: Color(0xFFA8988A),
    textMuted: Color(0xFFA8988A),
    textSubtle: Color(0xFF6E6156),

    success: Color(0xFF7BC59A),
    warning: Color(0xFFE6B85C),
    error: Color(0xFFE07A6B),
    danger: Color(0xFFE07A6B),
    info: Color(0xFF8FB3D9),

    accent: Color(0xFFC9A27E),
    tertiary: Color(0xFFE2C4A3),
    buttonGradientStart: Color(0xFFD8B593),
    buttonGradientEnd: Color(0xFFB08866),
    primaryColor: Color(0xFF0E0A08),
    primaryGradient: RadialGradient(
      center: Alignment.topLeft,
      radius: 1.4,
      colors: [
        Color(0x9E653F29),
        Color(0x00653F29),
      ],
      stops: [0.0, 1.0],
    ),
    bgGradient: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.2,
      colors: [
        Color(0xFF2A1E16),
        Color(0xFF120D0A),
        Color(0xFF0B0807),
      ],
      stops: [0.0, 0.55, 1.0],
    ),
    primaryButtonGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFD8B593),
        Color(0xFFB08866),
      ],
    ),
  );

  // ===================== LIGHT THEME =====================

  static const ThemeColor light = ThemeColor(
    primary: Color(0xFFC9A27E),
    primaryHover: Color(0xFF9A7456),
    primaryLight: Color(0xFFE2C4A3),
    primaryDark: Color(0xFF9A7456),
    onPrimary: Color(0xFF1A120C),
    secondary: Color(0xFF191615),

    background: Color(0xFF0E0A08),
    surface: Color(0xFF17110D),
    surfaceSecondary: Color(0xFF1F1712),
    surface3: Color(0xFF2A2019),
    border: Color(0xFF33271F),
    borderStrong: Color(0xFF4A392C),

    text: Color(0xFFF4ECE3),
    textSecondary: Color(0xFFA8988A),
    textMuted: Color(0xFFA8988A),
    textSubtle: Color(0xFF6E6156),

    success: Color(0xFF7BC59A),
    warning: Color(0xFFE6B85C),
    error: Color(0xFFE07A6B),
    danger: Color(0xFFE07A6B),
    info: Color(0xFF8FB3D9),

    accent: Color(0xFFC9A27E),
    tertiary: Color(0xFFE2C4A3),
    buttonGradientStart: Color(0xFFAC7E5D),
    buttonGradientEnd: Color(0xFF3E2B1E),
    primaryColor: Color(0xFF191615),
    primaryGradient: RadialGradient(
      center: Alignment.topLeft,
      radius: 1.4,
      colors: [
        Color(0x9E653F29), // #653F29 at 62% opacity
        Color(0x00653F29), // #653F29 at 0% opacity
      ],
      stops: [0.0, 1.0],
    ),
    bgGradient: RadialGradient(
      center: Alignment.topCenter,
      radius: 1.2,
      colors: [
        Color(0xFF2A1E16),
        Color(0xFF120D0A),
        Color(0xFF0B0807),
      ],
      stops: [0.0, 0.55, 1.0],
    ),
    primaryButtonGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFD8B593),
        Color(0xFFB08866),
      ],
    ),
  );

  // ===================== COMMON COLORS =====================

  Color get transparent => Colors.transparent;
  Color get white => Colors.white;
  Color get black => Colors.black;
  Color get red => Colors.red;

  // ===================== COPY WITH =====================

  @override
  ThemeColor copyWith({
    Color? primary,
    Color? primaryHover,
    Color? primaryLight,
    Color? primaryDark,
    Color? onPrimary,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceSecondary,
    Color? surface3,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? textSubtle,
    Color? success,
    Color? warning,
    Color? error,
    Color? danger,
    Color? info,
    Color? accent,
    Color? tertiary,
    Color? buttonGradientStart,
    Color? buttonGradientEnd,
    Color? primaryColor,
    Gradient? primaryGradient,
    Gradient? bgGradient,
    Gradient? primaryButtonGradient,
  }) {
    return ThemeColor(
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surface3: surface3 ?? this.surface3,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      accent: accent ?? this.accent,
      tertiary: tertiary ?? this.tertiary,
      buttonGradientStart: buttonGradientStart ?? this.buttonGradientStart,
      buttonGradientEnd: buttonGradientEnd ?? this.buttonGradientEnd,
      primaryColor: primaryColor ?? this.primaryColor,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      bgGradient: bgGradient ?? this.bgGradient,
      primaryButtonGradient: primaryButtonGradient ?? this.primaryButtonGradient,
    );
  }

  // ===================== LERP =====================

  @override
  ThemeColor lerp(ThemeExtension<ThemeColor>? other, double t) {
    if (other is! ThemeColor) return this;

    return ThemeColor(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSecondary: Color.lerp(
        surfaceSecondary,
        other.surfaceSecondary,
        t,
      )!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      buttonGradientStart: Color.lerp(buttonGradientStart, other.buttonGradientStart, t)!,
      buttonGradientEnd: Color.lerp(buttonGradientEnd, other.buttonGradientEnd, t)!,
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t)!,
      primaryGradient: Gradient.lerp(primaryGradient, other.primaryGradient, t)!,
      bgGradient: Gradient.lerp(bgGradient, other.bgGradient, t)!,
      primaryButtonGradient: Gradient.lerp(primaryButtonGradient, other.primaryButtonGradient, t)!,
    );
  }
}
