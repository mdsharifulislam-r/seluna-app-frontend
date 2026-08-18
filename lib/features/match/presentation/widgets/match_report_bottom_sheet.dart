import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchReportBottomSheet extends GetView<MatchController> {
  const MatchReportBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = controller.selectedProfile;
    final name = (profile['name'] as String?) ?? '';

    final List<String> reasons = [
      AppString.reportFake,
      AppString.reportHarassment,
      AppString.reportInappropriate,
      AppString.reportSpam,
      AppString.reportSafety,
      AppString.reportOther,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row (Title + Close Icon)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CommonText(
                    AppString.reportProfile,
                    color: context.appColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: context.appColors.white.withValues(alpha: 0.03),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.appColors.white.withValues(alpha: 0.06),
                          width: 1.r,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: context.appColors.white.withValues(alpha: 0.8),
                        size: 20.r,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              // Subtitle
              CommonText(
                "“$name” ${AppString.helpKeepSafe.replaceAll('Help us keep Seluna safe.', 'Help us keep Seluna safe.')}",
                color: context.appColors.textSecondary,
                fontSize: 13,
              ),
              SizedBox(height: 24.h),

              // Selectable Report Reasons
              Column(
                children: reasons.map((reason) {
                  return Obx(() {
                    final isSelected = controller.selectedReportReason.value == reason;
                    return GestureDetector(
                      onTap: () {
                        controller.selectedReportReason.value = reason;
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? context.appColors.buttonGradientStart.withValues(alpha: 0.08)
                              : context.appColors.white.withValues(alpha: 0.02),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isSelected
                                ? context.appColors.buttonGradientStart
                                : context.appColors.white.withValues(alpha: 0.08),
                            width: 1.r,
                          ),
                        ),
                        child: CommonText(
                          reason,
                          color: context.appColors.white.withValues(alpha: isSelected ? 1.0 : 0.8),
                          fontSize: 14,
                        ),
                      ),
                    );
                  });
                }).toList(),
              ),
              SizedBox(height: 16.h),

              // Optional context field
              CommonTextField(
                hint: AppString.addContextOptional,
                maxLines: 3,
                borderRadius: 12.0,
                fillColor: context.appColors.white.withValues(alpha: 0.02),
                borderColor: context.appColors.white.withValues(alpha: 0.08),
                focusBorderColor: context.appColors.buttonGradientStart,
                onChanged: (val) => controller.reportContextText.value = val,
                textStyle: TextStyle(color: context.appColors.white, fontSize: 13),
                hintStyle: TextStyle(
                  color: context.appColors.textSecondary.withValues(alpha: 0.35),
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 20.h),

              // Checkbox: Also block this member
              Obx(() {
                return GestureDetector(
                  onTap: () {
                    controller.alsoBlock.value = !controller.alsoBlock.value;
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 20.r,
                        height: 20.r,
                        decoration: BoxDecoration(
                          color: controller.alsoBlock.value
                              ? context.appColors.buttonGradientStart
                              : context.appColors.white.withValues(alpha: 0.02),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: controller.alsoBlock.value
                                ? context.appColors.buttonGradientStart
                                : context.appColors.white.withValues(alpha: 0.15),
                            width: 1.5.r,
                          ),
                        ),
                        child: controller.alsoBlock.value
                            ? Icon(
                                Icons.check,
                                color: context.appColors.white,
                                size: 14,
                              )
                            : null,
                      ),
                      SizedBox(width: 10.w),
                      Icon(
                        Icons.block_flipped,
                        color: context.appColors.white.withValues(alpha: 0.6),
                        size: 16.r,
                      ),
                      SizedBox(width: 8.w),
                      CommonText(
                        AppString.alsoBlockMember,
                        color: context.appColors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 32.h),

              // Cancel & Submit actions
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: context.appColors.white.withValues(alpha: 0.08),
                            width: 1.r,
                          ),
                          color: context.appColors.white.withValues(alpha: 0.02),
                        ),
                        alignment: Alignment.center,
                        child: CommonText(
                          AppString.cancel,
                          color: context.appColors.white.withValues(alpha: 0.8),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.submitReport(),
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          gradient: LinearGradient(
                            colors: [
                              context.appColors.buttonGradientStart,
                              context.appColors.buttonGradientEnd,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: context.appColors.white,
                              size: 16.r,
                            ),
                            SizedBox(width: 6.w),
                            CommonText(
                              AppString.submit,
                              color: context.appColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }
}
