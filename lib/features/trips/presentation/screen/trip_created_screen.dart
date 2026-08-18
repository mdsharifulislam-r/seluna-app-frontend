import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class TripCreatedScreen extends StatelessWidget {
  const TripCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cityName = Get.arguments as String? ?? 'your destination';

    return Scaffold(
      body: MainBackground(
        showAppBar: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(
                  color: context.appColors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: context.appColors.white,
                  size: 40.r,
                ),
              ),
              SizedBox(height: 32.h),

              // Title
              CommonText(
                AppString.tripCreated,
                color: context.appColors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(height: 12.h),

              // Subtitle
              CommonText(
                "Trip to $cityName is now on your calendar.",
                color: context.appColors.textSecondary.withValues(alpha: 0.7),
                fontSize: 15,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 48.h),

              // View Trip Button
              GestureDetector(
                onTap: () => Get.offNamed(AppRoutes.tripDetails),
                child: Container(
                  height: 56.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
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
                    AppString.viewYourTrip,
                    color: context.appColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Done Button
              GestureDetector(
                onTap: () => Get.offAllNamed(AppRoutes.mainBottomNavScreen),
                child: Container(
                  height: 56.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: context.appColors.white.withValues(alpha: 0.1),
                    ),
                    color: context.appColors.white.withValues(alpha: 0.03),
                  ),
                  alignment: Alignment.center,
                  child: CommonText(
                    AppString.done,
                    color: context.appColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
