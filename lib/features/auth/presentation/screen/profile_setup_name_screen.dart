import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';

class ProfileSetupNameScreen extends StatefulWidget {
  const ProfileSetupNameScreen({super.key});

  @override
  State<ProfileSetupNameScreen> createState() => _ProfileSetupNameScreenState();
}

class _ProfileSetupNameScreenState extends State<ProfileSetupNameScreen> {
  final _formKey = GlobalKey<FormState>();

  void _onContinue() {
    if (_formKey.currentState?.validate() ?? false) {
      Get.toNamed(AppRoutes.onboardingPhotos);
    }
  }

  void _onSkip() {
    // Clear name field and proceed to photos step
    Get.find<AuthController>().nameController.clear();
    Get.toNamed(AppRoutes.onboardingPhotos);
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
          child: Form(
            key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 16.h),

                  // Step Indicator text
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CommonText(
                      "1 / 3",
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
                      AppString.whatShouldWeCallYou,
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

                  // Label
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CommonText(
                      AppString.displayName,
                      color: context.appColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  10.height,

                  // Display Name Text Field
                  CommonTextField(
                    hint: "Enter your name",
                    controller: controller.nameController,
                    prefixIcon: Icons.person_outline,
                    validator: (value) =>
                        Validators.required(value, field: 'Display name'),
                  ),
                  SizedBox(height: 24.h),

                  // Continue Button
                  CommonButton(
                    buttonWidth: double.maxFinite,
                    buttonRadius: 16.0,
                    titleText: "Continue \u2192", // Renders "Continue →"
                    onTap: _onContinue,
                  ),
                  SizedBox(height: 24.h),

                  // Skip Link
                  GestureDetector(
                    onTap: _onSkip,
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
        ),
      );
  }
}
