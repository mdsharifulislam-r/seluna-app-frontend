import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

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
              key: controller.forgotPasswordFormKey,
              child: Column(



                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CommonIconContainer(
                      child: Icon(
                        Icons.email_outlined,
                        color: context.appColors.white,
                        size: 32.r,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Title
                  Center(
                    child: CommonText(
                      AppString.forgotPassword,
                      color: context.appColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Subtitle
                  Center(
                    child: CommonText(
                      AppString.forgotPasswordSubtitle,
                      fontSize: 14,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 36.h),

                  // Field Label
                  CommonText(
                    AppString.email,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  6.height,

                  // Email Field
                  CommonTextField(
                    hint: AppString.emailHint,
                    controller: controller.emailController,
                    validator: Validators.email,
                    prefixIcon: Icons.email_outlined,
                  ),
                  SizedBox(height: 24.h),

                  // Send Code Button
                  CommonButton(
                    titleText: AppString.sendCode,
                    buttonRadius: 16.0,
                    buttonWidth: double.maxFinite,
                    onTap: controller.submitForgotPassword,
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

