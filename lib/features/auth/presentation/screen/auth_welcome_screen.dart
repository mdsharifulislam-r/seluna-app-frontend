import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_svg_icon.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/component/layout/common_icon_container.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/utils/constants/app_assets.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class AuthWelcomeScreen extends StatelessWidget {
  const AuthWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommonBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          300.height,
          Center(
            child: CommonIconContainer(
              child: CommonSvgIcon(
                asset: AppIcons.appLogo,
                size: 40.r,
                color: context.appColors.white,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          Align(
            alignment: Alignment.center,
            child: CommonText(
              color: context.appColors.white,
              fontSize: 20,
                fontWeight: FontWeight.w800,
                AppString.welcomeBack),
          ),

          20.height,

          CommonText(
            color: context.appColors.white,
            fontSize: 15,
            textAlign: TextAlign.center,
            'Use this neutral authentication entry point as the starting surface for your app.',
          ),

          60.height,

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                //login button=====================
                Expanded(
                  child: CommonButton(

                    border: true,
                    titleText: "Login",
                    onTap: () => Get.toNamed(AppRoutes.login),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                //sign-up button===================
                Expanded(
                  child: CommonButton(
                    buttonColor: context.appColors.white,
                    border: true,

                    titleText: 'Sign-Up',
                    titleColor: Colors.black,
                    onTap: () => Get.toNamed(AppRoutes.register),
                  ),
                ),

                120.height,
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}
