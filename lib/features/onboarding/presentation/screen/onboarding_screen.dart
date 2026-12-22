import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/utils/constants/app_images.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/features/onboarding/presentation/controller/onboarding_controller.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OnboardingController>();

    return Scaffold(
      body: Stack(
        children: [


          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updateIndex,
            children: const [
              _OnboardingPage(
                image: AppImages.firstOnboardingImage,
                title: AppString.appTagline1,
                description: AppString.onboardSubtitle1,
              ),
              _OnboardingPage(
                image: AppImages.secondOnboardingImage,
                title: AppString.appTagline2,
                description: AppString.onboardSubtitle2,
              ),
              _OnboardingPage(
                image: AppImages.thirdOnboardingImage,
                title: AppString.appTagline3,
                description: AppString.onboardSubtitle3,
              ),
            ],
          ),

          // Bottom Content (Indicators and Buttons)
          Positioned(
            bottom: 40.h,
            left: 24.w,
            right: 24.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Indicators
                Obx(
                  () => _buildIndicators(
                    context,
                    controller.currentIndex.value,
                  ),
                ),
                SizedBox(height: 48.h),

                // Skip and Next Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: controller.finish,
                      child: Padding(
                        padding: EdgeInsets.all(8.r),
                        child: CommonText(
                          AppString.skip,
                          color: context.appColors.onImage,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Obx(() {
                      final isLast = controller.currentIndex.value == 2;
                      return InkWell(
                        onTap: isLast ? controller.finish : controller.nextPage,
                        child: Padding(
                          padding: EdgeInsets.all(8.r),
                          child: CommonText(
                            isLast ? AppString.done : AppString.next,
                            color: context.appColors.onImage,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicators(BuildContext context, int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isSelected = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          height: 8.h,
          width: 8.w,
          decoration: BoxDecoration(
            color: isSelected ? context.appColors.primary : context.appColors.onImage.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Image
        Positioned.fill(
          child: CommonImage(
            src: image,
            fit: BoxFit.cover,
          ),
        ),

        // Gradient Overlay
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                  Colors.black.withValues(alpha: 0.8),
                  Colors.black,
                ],
                stops: const [0.0, 0.5, 0.8, 1.0],
              ),
            ),
          ),
        ),

        // Text Content
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CommonText(
                maxLines: 2,
                title,
                color: context.appColors.onImage,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              CommonText(
                description,
                color: context.appColors.onImage.withValues(alpha: 0.85),
                fontSize: 14,
                textAlign: TextAlign.center,
                maxLines: 3,
                fontWeight: FontWeight.w400,
              ),
              SizedBox(height: 160.h), // Space for indicators and buttons
            ],
          ),
        ),
      ],
    );
  }
}
