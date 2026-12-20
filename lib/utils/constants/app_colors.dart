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

  // ===================== SELUNA LIGHT PALETTE =====================
  //
  // Primary            #B67C67   Secondary          #EDE0CC
  // Primary background #F7F1E8   Secondary bg       #FFFFFF
  // Primary text       #2B2621   Secondary text     #7A7268
  // Border / alternate #E5DCC9
  // Success #6E9E77   Warning #D6A15C   Error #C96A6A
  //
  // NOTE: `white` is the foreground "ink" colour: it is dark brown here so
  // that the many widgets written as white-on-dark stay readable. Use
  // `onImage` (always white) for text that sits on photos or on the primary
  // button colour.

  static const ThemeColor light = ThemeColor(
    primary: Color(0xFFB67C67),
    primaryHover: Color(0xFFA56A55),
    primaryLight: Color(0xFFEDE0CC),
    primaryDark: Color(0xFF8F5A47),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFEDE0CC),

    background: Color(0xFFF7F1E8),
    surface: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFFBF8F2),
    surface3: Color(0xFFF1E8DA),
    border: Color(0xFFE5DCC9),
    borderStrong: Color(0xFFD8CBB2),

    text: Color(0xFF2B2621),
    textSecondary: Color(0xFF7A7268),
    textMuted: Color(0xFF7A7268),
    textSubtle: Color(0xFFA69D91),

    success: Color(0xFF6E9E77),
    warning: Color(0xFFD6A15C),
    error: Color(0xFFC96A6A),
    danger: Color(0xFFC96A6A),
    info: Color(0xFF8AA4B8),

    accent: Color(0xFFB67C67),
    tertiary: Color(0xFFEDE0CC),
    buttonGradientStart: Color(0xFFB67C67),
    buttonGradientEnd: Color(0xFFA56A55),
    // Used for sheets, dialogs and the drawer surface.
    primaryColor: Color(0xFFFFFFFF),
    primaryGradient: RadialGradient(
      center: Alignment.topLeft,
      radius: 1.4,
      colors: [
        Color(0x1FB67C67), // soft blush glow
        Color(0x00B67C67),
      ],
      stops: [0.0, 1.0],
    ),
    bgGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFBF7F0),
        Color(0xFFF7F1E8),
        Color(0xFFF2EADC),
      ],
      stops: [0.0, 0.5, 1.0],
    ),
    primaryButtonGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFC28872),
        Color(0xFFB67C67),
      ],
    ),
  );

  /// The app is light-only. Dark mode maps to the same palette.
  static const ThemeColor dark = light;

  // ===================== COMMON COLORS =====================

  Color get transparent => Colors.transparent;

  /// Foreground ink (dark brown). See the note above.
  Color get white => text;

  /// Always white: text/icons on photos and on the primary colour.
  Color get onImage => Colors.white;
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
