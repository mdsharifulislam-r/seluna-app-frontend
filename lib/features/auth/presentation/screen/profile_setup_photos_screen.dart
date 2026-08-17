import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';

class ProfileSetupPhotosScreen extends StatelessWidget {
  const ProfileSetupPhotosScreen({super.key});

  void _onContinue(AuthController controller) {
    if (controller.selectedImages.length < 2) {
      CommonSnackbar.showError(
        title: "Validation Error",
        message: "Please upload at least 2 photos to continue.",
      );
      return;
    }
    Get.toNamed(AppRoutes.onboardingInterests);
  }

  void _onSkip(AuthController controller) {
    // Proceed to Step 3 interests selection
    Get.toNamed(AppRoutes.onboardingInterests);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Scaffold(
      body: CommonBackground(
        showAppBar: true,
        showBack: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 24.h,
            bottom: 16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 16.h),

              // Step Indicator text
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  "2 / 3",
                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12.h),

              // Title
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  AppString.addFewPhotos,
                  color: context.appColors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),

              // Subtitle
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  AppString.nameHint,
                  color: context.appColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24.h),

              // Progress Dashed Indicators
              Row(
                children: [
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFAC7E5D),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 36.h),

              // Obx reactive grid & status container
              Obx(() {
                // Explicitly reference the RxList and its value getter to register the GetX dependency
                final count = controller.selectedImages.length;
                final _ = controller.selectedImages.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75, // Vertical photo card aspect ratio
                      ),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        // 1. Selected Photo preview
                        if (index < count) {
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Image.file(
                                    controller.selectedImages[index],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              // Delete button in top-right corner
                              Positioned(
                                top: -4.h,
                                right: -4.w,
                                child: GestureDetector(
                                  onTap: () => controller.removeImage(index),
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 14.r,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              // Main photo star indicator for index 0
                              if (index == 0)
                                Positioned(
                                  bottom: 6.h,
                                  left: 6.w,
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 14.r,
                                      color: const Color(0xFFAC7E5D),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }

                        // 2. Active Add Photo Dashed Card
                        if (index == count) {
                          return GestureDetector(
                            onTap: controller.pickImage,
                            child: CustomPaint(
                              painter: DashedBorderPainter(
                                color: const Color(0xFFAC7E5D),
                                borderRadius: 12.r,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    size: 28.r,
                                    color: const Color(0xFFAC7E5D),
                                  ),
                                  SizedBox(height: 4.h),
                                  CommonText(
                                    AppString.addPhoto,
                                    fontSize: 12.sp,
                                    color: context.appColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        // 3. Inactive Card slots
                        return CustomPaint(
                          painter: DashedBorderPainter(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: 12.r,
                          ),
                          child: const SizedBox.shrink(),
                        );
                      },
                    ),
                    SizedBox(height: 16.h),

                    // Photos upload counts and instructions hint
                    CommonText(
                      "$count/6 ${AppString.photoCountHint}",
                      color: context.appColors.textSecondary.withValues(alpha: 0.6),
                      fontSize: 12,
                      textAlign: TextAlign.start,
                    ),
                  ],
                );
              }),
              SizedBox(height: 36.h),

              // Continue Button
              CommonButton(
                buttonWidth: double.maxFinite,
                buttonRadius: 16.0,
                titleText: "Continue \u2192", // Renders "Continue →"
                onTap: () => _onContinue(controller),
              ),
              SizedBox(height: 24.h),

              // Skip Link
              GestureDetector(
                onTap: () => _onSkip(controller),
                child: Center(
                  child: CommonText(
                    AppString.skip,
                    color: context.appColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

/// Helper custom painter to render a clean dashed vector outline border
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dashLength;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.gap = 4.0,
    this.dashLength = 6.0,
    this.borderRadius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    double distance = 0.0;
    bool draw = true;

    for (final PathMetric measurePath in path.computeMetrics()) {
      while (distance < measurePath.length) {
        final double length = draw ? dashLength : gap;
        if (draw) {
          dashPath.addPath(
            measurePath.extractPath(distance, distance + length),
            Offset.zero,
          );
        }
        distance += length;
        draw = !draw;
      }
      distance = 0.0;
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        strokeWidth != oldDelegate.strokeWidth ||
        gap != oldDelegate.gap ||
        dashLength != oldDelegate.dashLength ||
        borderRadius != oldDelegate.borderRadius;
  }
}
