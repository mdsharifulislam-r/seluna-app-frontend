import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_seluna_app/core/config/app_config.dart';
import 'package:travel_seluna_app/features/splash/presentation/controller/splash_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_images.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  /// Matches the paper colour of the splash illustration. The native launch
  /// screens (Android colors.xml, iOS LaunchScreen) use the same value.
  static const Color _background = Color(0xFFF8EEE7);

  @override
  Widget build(BuildContext context) {

    final _ = controller;

    // Fit the picture by width on phones, by height on wide or short screens.
    final double side = math.min(1.sw, 1.sh * 0.55);


    return Scaffold(
      backgroundColor: _background,
      body: SizedBox.expand(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Fade the picture's edges so no square outline shows.
                    ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const RadialGradient(
                        colors: [Colors.black, Colors.transparent],
                        stops: [0.93, 1.0],
                      ).createShader(rect),
                      child: Image.asset(
                        AppImages.splashIllustration,
                        width: side,
                        height: side,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Text(
                      'Seluna',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 36.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: context.appColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 150.h,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 150.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: LinearProgressIndicator(
                        minHeight: 4.h,
                        backgroundColor: context.appColors.primary.withOpacity(
                          0.2,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          context.appColors.primary,
                        ),
                      ),
                    ),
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
