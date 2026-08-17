import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/app_bar/common_app_bar.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/image/common_svg_icon.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';

import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_assets.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';



class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Scaffold(
      body: CommonBackground(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Form(
              key: controller.loginFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 48.h),
                  Center(
                    child: CommonIconContainer(
                      child: CommonSvgIcon(
                        asset: AppIcons.appLogo,
                        size: 40.r,
                        color: context.appColors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Greeting Titles
                  Center(
                    child: CommonText(
                      color: context.appColors.white,
                      AppString.welcomeBack,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Center(
                    child: CommonText(
                      color: context.appColors.textSecondary,
                      AppString.signInSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 36.h),

                  CommonText(
                    AppString.email,

                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  10.height,

                  // Email Field
                  CommonTextField(

                    hint: "example@gmail.com",
                    controller: controller.emailController,
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.email,
                  ),
                  SizedBox(height: 20.h),

                  CommonText(
                    "Password",
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  10.height,

                  // Password Field
                  CommonTextField(

                    hint: "Enter your password",

                    controller: controller.passwordController,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: Validators.password,
                  ),
                  SizedBox(height: 16.h),

                  // Forgot Password Row (Only Forgot Password, aligned to the right, no underline)
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.forgotPassword),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: CommonText(
                        decoration: TextDecoration.underline,
                       AppString.forgotPassword,
                        color: const Color(0xFFAC7E5D),
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(height: 36.h),

                  // Login Button
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return CommonButton(
                      isLoading: controller.isLoading.value,
                      borderWidth: 1,
                      buttonRadius: 16.0,
                      titleText:AppString.signIn,
                      buttonWidth: double.maxFinite,
                      onTap: controller.submitLogin,
                    );
                  }),
                  SizedBox(height: 24.h),

                  // OR Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: context.appColors.border.withValues(alpha: 0.3),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: CommonText(
                         AppString.or,
                          color: context.appColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: context.appColors.border.withValues(alpha: 0.3),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Continue with Google Button
                  CommonButton(
                    border: true,
                    borderColor: const Color(0x28FFFFFF),
                    buttonColor: Colors.transparent,
                    buttonRadius: 16.0,
                    titleColor: context.appColors.white,
                    titleText:AppString.continueWithGoogle,
                    buttonWidth: double.maxFinite,
                    prefix: SvgPicture.string(
                      AppIcons.googleLogoSvg,
                      width: 20.r,
                      height: 20.r,
                    ),
                    onTap: () {
                      // Google Sign-In trigger callback placeholder
                    },
                  ),
                  SizedBox(height: 48.h),

                  // Register Redirection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CommonText(
                        "Don't have an account ?  ",
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.register),
                        child: CommonText(
                          "Create one",
                          color: const Color(0xFFAC7E5D),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),



                  20.height,

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
