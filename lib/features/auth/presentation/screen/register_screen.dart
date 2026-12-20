import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_svg_icon.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isAgeConfirmed = false;
  bool _isTermsAgreed = false;

  @override
  void initState() {
    super.initState();
    // Do not carry over credentials typed on the login screen.
    Get.find<AuthController>().clearCredentialFields();
  }

  void _submit() {
    final controller = Get.find<AuthController>();
    final isValid = controller.registerFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (!_isAgeConfirmed || !_isTermsAgreed) {
      CommonSnackbar.showError(
        title: "Validation Error",
        message: "Please agree to all terms and age confirmation.",
      );
      return;
    }

    // Call controller to register via API
    controller.submitRegister();
  }

  Widget _buildCircularCheckbox({
    required bool value,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20.r,
            height: 20.r,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: value
                    ? const Color(0xFFB67C67)
                    : context.appColors.textSecondary.withValues(alpha: 0.5),
                width: 2.r,
              ),
              color: value ? const Color(0xFFB67C67) : Colors.transparent,
            ),
            child: value
                ? const Icon(
                    Icons.check,
                    size: 12,
                    color: Colors.white,
                  )
                : null,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: CommonText(
              text,
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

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
              key: controller.registerFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 32.h),
                  Center(
                    child: CommonIconContainer(
                      child: CommonSvgIcon(
                        asset: AppIcons.appLogo,
                        size: 40.r,
                        color: context.appColors.onImage,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Title
                  Center(
                    child: CommonText(
                      AppString.signUp,
                      color: context.appColors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Subtitle
                  Center(
                    child: CommonText(
                      AppString.createAccountSubtitle,

                      fontSize: 14,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 36.h),

                  // Email Label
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
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.email,
                  ),
                  SizedBox(height: 16.h),

                  // Password Label
                  CommonText(
                    AppString.password,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  6.height,

                  // Password Field
                  CommonTextField(
                    hint: "••••••••",
                    controller: controller.passwordController,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: Validators.password,
                  ),
                  SizedBox(height: 16.h),

                  // Confirm Password Label
                  CommonText(
                    AppString.confirmPassword,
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
                      if (value != controller.passwordController.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),

                  // Circular Checkboxes
                  _buildCircularCheckbox(
                    value: _isAgeConfirmed,
                    text: AppString.ageConfirmation,
                    onTap: () {
                      setState(() {
                        _isAgeConfirmed = !_isAgeConfirmed;
                      });
                    },
                  ),
                  SizedBox(height: 16.h),
                  _buildCircularCheckbox(
                    value: _isTermsAgreed,
                    text: AppString.agreeTerms,
                    onTap: () {
                      setState(() {
                        _isTermsAgreed = !_isTermsAgreed;
                      });
                    },
                  ),
                  SizedBox(height: 36.h),

                  // Create Account Button
                  CommonButton(
                    buttonWidth: double.maxFinite,
                    buttonRadius: 16.0,
                    titleText: AppString.createAccount,
                    onTap: _submit,
                  ),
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
                          "OR",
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
                    borderColor: const Color(0xFFE5DCC9),
                    buttonColor: Colors.transparent,
                    buttonRadius: 16.0,
                    titleColor: context.appColors.white,
                    titleText: AppString.continueWithGoogle,
                    buttonWidth: double.maxFinite,
                    prefix: SvgPicture.string(
                      AppIcons.googleLogoSvg,
                      width: 20.r,
                      height: 20.r,
                    ),
                    onTap: () {
                      // Google Sign-Up Trigger placeholder
                    },
                  ),
                  SizedBox(height: 48.h),

                  // Already have an account redirect
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CommonText(
                        "Already have an account? ",
                        color: context.appColors.textSecondary,
                      ),
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: CommonText(
                          AppString.signIn,
                          color: const Color(0xFFB67C67),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
