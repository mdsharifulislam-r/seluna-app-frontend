import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/utils/constants/app_assets.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Scaffold(
      body: CommonBackground(
        showAppBar: true,
        showBack: true,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Form(
              key: controller.resetPasswordFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CommonIconContainer(
                      child: CommonImage(src: AppIcons.key)
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Title
                  Center(
                    child: CommonText(
                      AppString.resetPassword,
                      color: context.appColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Subtitle
                  Center(
                    child: CommonText(
                      AppString.choosePasswordHint,

                      fontSize: 14,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 36.h),

                  // New Password Label
                  CommonText(
                    AppString.newPassword,

                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  6.height,

                  // New Password Field
                  CommonTextField(
                    hint: "••••••••",
                    controller: controller.newPasswordTEController,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: Validators.password,
                  ),
                  SizedBox(height: 16.h),

                  // Confirm Password Label
                  CommonText(
                    AppString.confirmPassword,
                    color: context.appColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  6.height,

                  // Confirm Password Field
                  CommonTextField(
                    hint: "••••••••",
                    controller: controller.confirmNewPasswordTEController,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: (value) {
                      final requiredError = Validators.required(
                        value,
                        field: 'Confirm Password',
                      );
                      if (requiredError != null) return requiredError;
                      if (value != controller.newPasswordTEController.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),

                  // Update Password Button
                  CommonButton(
                    buttonWidth: double.maxFinite,
                    buttonRadius: 16.0,
                    titleText: AppString.updatePassword,
                    onTap: controller.submitResetPassword,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
