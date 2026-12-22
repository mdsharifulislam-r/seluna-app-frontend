import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final controller = Get.find<ProfileController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadUserData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Edit Personal details',
        showBack: true,
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: controller.formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile name
                      _buildLabel(context, 'Profile name'),
                      SizedBox(height: 8.h),
                      CommonTextField(
                        hint: 'Enter profile name',
                        controller: controller.nameController,
                        borderRadius: 12.0,
                        fillColor: context.appColors.white.withValues(alpha: 0.04),
                        borderColor: context.appColors.white.withValues(alpha: 0.08),
                        focusBorderColor: context.appColors.buttonGradientStart,
                        textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                      ),
                      SizedBox(height: 20.h),

                      // Date of birth
                      _buildLabel(context, 'Date of birth'),
                      SizedBox(height: 8.h),
                      Obx(() {
                        final locked = controller.isDobLocked;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: locked
                                  ? null
                                  : () => controller.pickDate(context),
                              child: AbsorbPointer(
                                child: CommonTextField(
                                  hint: 'Select date of birth',
                                  controller: controller.dobController,
                                  readOnly: true,
                                  suffixIcon:
                                      locked ? Icons.lock_outline_rounded : null,
                                  borderRadius: 12.0,
                                  fillColor: locked
                                      ? context.appColors.surface3
                                      : context.appColors.white.withValues(alpha: 0.04),
                                  borderColor: context.appColors.white.withValues(alpha: 0.08),
                                  focusBorderColor: context.appColors.buttonGradientStart,
                                  textStyle: TextStyle(
                                    color: locked
                                        ? context.appColors.textSecondary
                                        : context.appColors.white,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            ),
                            if (locked) ...[
                              SizedBox(height: 6.h),
                              CommonText(
                                'Set by your identity verification and cannot be changed.',
                                color: context.appColors.textSecondary,
                                fontSize: 12,
                                textAlign: TextAlign.start,
                                maxLines: 2,
                              ),
                            ],
                          ],
                        );
                      }),
                      SizedBox(height: 20.h),

                      // Current city
                      _buildLabel(context, 'Current city'),
                      SizedBox(height: 8.h),
                      CommonTextField(
                        hint: 'Enter current city',
                        controller: controller.cityController,
                        borderRadius: 12.0,
                        fillColor: context.appColors.white.withValues(alpha: 0.04),
                        borderColor: context.appColors.white.withValues(alpha: 0.08),
                        focusBorderColor: context.appColors.buttonGradientStart,
                        textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                      ),
                      SizedBox(height: 20.h),

                      // Country
                      _buildLabel(context, 'Country'),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: () => controller.selectCountry(context),
                        child: Container(
                          height: 48.h,
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          decoration: BoxDecoration(
                            color: context.appColors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: context.appColors.white.withValues(alpha: 0.08),
                              width: 1.r,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Obx(() => CommonText(
                                    controller.country.value.isNotEmpty
                                        ? controller.country.value
                                        : 'Select country',
                                    color: controller.country.value.isNotEmpty
                                        ? context.appColors.white
                                        : context.appColors.textSecondary.withValues(alpha: 0.4),
                                    fontSize: 14,
                                  )),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: context.appColors.textSecondary.withValues(alpha: 0.5),
                                size: 20.r,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // About
                      _buildLabel(context, 'About'),
                      SizedBox(height: 8.h),
                      CommonTextField(
                        hint: 'Tell the community a little about yourself...',
                        controller: controller.aboutController,
                        maxLines: 4,
                        borderRadius: 12.0,
                        fillColor: context.appColors.white.withValues(alpha: 0.04),
                        borderColor: context.appColors.white.withValues(alpha: 0.08),
                        focusBorderColor: context.appColors.buttonGradientStart,
                        textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),

          
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CommonButton(
                buttonWidth: double.maxFinite,
                titleText: AppString.saveDetails,onTap: controller.saveProfile,),
            ),


            30.height,
            
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return CommonText(
      text,
      color: context.appColors.white.withValues(alpha: 0.8),
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
  }
}
