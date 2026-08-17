import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class CommonIconContainer extends StatelessWidget {
  const CommonIconContainer({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      width: 60.w,
      padding: padding ?? EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: color ?? context.appColors.primary,
        borderRadius: BorderRadius.circular(borderRadius ?? 10.r),
      ),
      child: child,
    );
  }
}
