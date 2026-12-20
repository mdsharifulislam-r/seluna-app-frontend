import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class CommonText extends StatelessWidget {
  const CommonText(
    this.text, {
    super.key,
    this.style,
    this.fontWeight,
    this.color,
    this.fontSize,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.height,
    this.fontStyle,
    this.decoration,
    this.serif,
  });

  final String text;
  final TextStyle? style;
  final FontWeight? fontWeight;
  final Color? color;
  final double? fontSize;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? height;
  final FontStyle? fontStyle;
  final TextDecoration? decoration;

  /// Force Playfair Display (true) or Poppins (false). When null, large
  /// semi-bold text (20sp and up) is treated as a heading.
  final bool? serif;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = style ?? theme.textTheme.bodyMedium ?? GoogleFonts.poppins();

    final double? baseFontSize = fontSize ?? baseStyle.fontSize;

    // Apply custom overrides
    final resolvedWeight = fontWeight ?? baseStyle.fontWeight ?? FontWeight.w400;
    final isHeading = serif ?? ((baseFontSize ?? 0) >= 20 && resolvedWeight.value >= 600);
    final font = isHeading ? GoogleFonts.playfairDisplay : GoogleFonts.poppins;

    final finalStyle = font(textStyle: baseStyle.copyWith(
      color: color ?? style?.color ?? context.appColors.text,
      fontSize: baseFontSize?.sp,
      fontWeight: fontWeight ?? baseStyle.fontWeight,
      height: height ?? baseStyle.height,
      fontStyle: fontStyle ?? baseStyle.fontStyle,
      decoration: decoration ?? baseStyle.decoration,
    ));

    return Text(
      text,
      style: finalStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
