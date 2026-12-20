import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchReportSuccessBottomSheet extends StatelessWidget {
  const MatchReportSuccessBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
        border: Border.all(
          color: context.appColors.border,
          width: 1.r,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Close button at top right
          Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Icon(
                Icons.close_rounded,
                color: context.appColors.white.withValues(alpha: 0.6),
                size: 20.r,
              ),
            ),
          ),

          // Circle success checked badge
          Center(
            child: Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: context.appColors.buttonGradientStart.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.appColors.buttonGradientStart.withValues(alpha: 0.35),
                  width: 1.r,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check,
                color: context.appColors.buttonGradientStart,
                size: 28.r,
              ),
            ),
          ),
          SizedBox(height: 24.h),

          // Title
          Center(
            child: CommonText(
              AppString.reportSubmitted,
              color: context.appColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),

          // Subtitle
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: CommonText(
                AppString.reportSuccessMessage,
                color: context.appColors.textSecondary,
                fontSize: 13,
                textAlign: TextAlign.center,
                height: 1.4,
              ),
            ),
          ),
          SizedBox(height: 32.h),

          // Done Button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  colors: [
                    context.appColors.buttonGradientStart,
                    context.appColors.buttonGradientEnd,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              alignment: Alignment.center,
              child: CommonText(
                AppString.done,
                color: context.appColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
