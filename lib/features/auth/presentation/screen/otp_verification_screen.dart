import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/image/common_svg_icon.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';
import 'package:travel_seluna_app/utils/constants/app_assets.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:pinput/pinput.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  int _secondsRemaining = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() {
      _secondsRemaining = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  void _resendCode() {
    _startTimer();
    final controller = Get.find<AuthController>();
    controller.resendOtp();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Pin theme matching premium design system
    final defaultPinTheme = PinTheme(
      width: 50.w,
      height: 54.h,
      textStyle: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        color: theme.textTheme.bodyLarge?.color ?? context.appColors.white,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF), // Match background card fill
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE5DCC9)),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: const Color(0xFFB67C67), width: 1.5),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: const Color(0xFFB67C67).withValues(alpha: 0.5)),
      ),
    );

    return Scaffold(
      body: Form(
        key: controller.otpFormKey,
        child: CommonBackground(
          showAppBar: true,
          showBack: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 32.h),
                  Center(
                    child: CommonIconContainer(
                      child: CommonImage(src: AppIcons.key),
                    ),
                  ),

                  SizedBox(height: 24.h),
                  Center(
                    child: CommonText(
                      AppString.enterYourCode,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      textAlign: TextAlign.center,
                      color: context.appColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Center(
                    child: CommonText(
                      textAlign: TextAlign.center,
                      color: context.appColors.textSecondary,
                      fontSize: 14,
                      "We sent a 4-digit code to ${controller.emailController.text.trim().isNotEmpty ? controller.emailController.text.trim() : 'your email'}",
                    ),
                  ),
                  SizedBox(height: 36.h),

                  Center(
                    child: Pinput(
                      length: 4,
                      controller: controller.otpController,
                      validator: (value) =>
                          Validators.required(value, field: 'Code'),
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      showCursor: true,
                      hapticFeedbackType: HapticFeedbackType.lightImpact,
                      keyboardType: TextInputType.number,
                    ),
                  ),



                  SizedBox(height: 48.h),

                  CommonButton(
                    buttonWidth: double.maxFinite,
                    buttonRadius: 16.0,
                    titleText: AppString.verifyCode,
                    onTap: controller.verifyOtp,
                  ),

                  SizedBox(height: 36.h),

                  // Timer & Resend code Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_secondsRemaining > 0) ...[
                        Icon(
                          Icons.timer_outlined,
                          size: 16.r,
                          color: context.appColors.textSecondary,
                        ),
                        SizedBox(width: 6.w),
                        CommonText(
                          "${AppString.resendCodeIn} 0:${_secondsRemaining.toString().padLeft(2, '0')}",
                          color: context.appColors.textSecondary,
                          fontSize: 14,
                        ),
                      ] else ...[
                        CommonText(
                          "Didn't get the code ? ",
                          color: context.appColors.textSecondary,
                          fontSize: 14,
                        ),
                        GestureDetector(
                          onTap: _resendCode,
                          child: CommonText(
                            AppString.resendCode,
                            color: const Color(0xFFB67C67),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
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
