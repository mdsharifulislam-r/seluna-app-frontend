import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/delete_account_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

import 'package:travel_seluna_app/utils/helper/validators.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DeleteAccountController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.deleteAccount,
        showBack: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warning Header Row
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: const Color(0xFFE08D8D),
                      size: 20.r,
                    ),
                    SizedBox(width: 8.w),
                    CommonText(
                      AppString.cannotBeUndone,
                      color: const Color(0xFFE08D8D),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Warning description paragraphs
                CommonText(
                  AppString.deleteAccountDesc1,
                  color: context.appColors.textSecondary.withValues(alpha: 0.7),
                  fontSize: 13.sp,
                  height: 1.4,
                ),
                SizedBox(height: 16.h),
                CommonText(
                  AppString.deleteAccountDesc2,
                  color: context.appColors.textSecondary.withValues(alpha: 0.7),
                  fontSize: 13.sp,
                  height: 1.4,
                ),
                SizedBox(height: 28.h),

                // Password input field
                CommonText(
                  "Password",
                  color: context.appColors.white.withValues(alpha: 0.9),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 10.h),
                CommonTextField(
                  hint: AppString.enterPasswordConfirm,
                  controller: controller.passwordController,
                  obscureText: true,
                  validator: Validators.password,
                ),
                SizedBox(height: 36.h),

                // Actions buttons row
                Obx(() {
                  final loading = controller.isLoading.value;

                  if (loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFBC7979)),
                      ),
                    );
                  }

                  return Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        flex: 4,
                        child: GestureDetector(
                          onTap: () => Get.back<void>(),
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: context.appColors.white.withValues(alpha: 0.03),
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: context.appColors.white.withValues(alpha: 0.1),
                                width: 1.r,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: CommonText(
                              "Cancel",
                              color: context.appColors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 14.w),

                      // Delete my account Button
                      Expanded(
                        flex: 6,
                        child: GestureDetector(
                          onTap: controller.deleteAccount,
                          child: Container(
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFBC7979),
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: context.appColors.white,
                                  size: 16.r,
                                ),
                                SizedBox(width: 6.w),
                                CommonText(
                                  AppString.deleteMyAccount,
                                  color: context.appColors.white,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
