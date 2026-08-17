import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/core/config/app_config.dart';
import 'package:travel_seluna_app/features/splash/presentation/controller/splash_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_images.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final _ = controller;


    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.splashBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: CommonImage(src: AppImages.appLogo, width: 120.w),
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
