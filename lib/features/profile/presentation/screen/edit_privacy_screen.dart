import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/switch/common_switch.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/edit_privacy_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EditPrivacyScreen extends StatelessWidget {
  const EditPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditPrivacyController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.editPrivacy,
        showBack: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(top: 12.h, bottom: 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Visibility Label
                      CommonText(
                        AppString.locationVisibility,
                        color: context.appColors.white.withValues(alpha: 0.8),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      SizedBox(height: 12.h),

                      // Location visibility option cards
                      Obx(() => Column(
                            children: [
                              _buildRadioCard(
                                context,
                                label: AppString.showExactCity,
                                isSelected: controller.locationVisibility.value == controller.locationExact,
                                onTap: () => controller.setLocationVisibility(controller.locationExact),
                              ),
                              SizedBox(height: 12.h),
                              _buildRadioCard(
                                context,
                                label: AppString.showApproxLocation,
                                isSelected: controller.locationVisibility.value == controller.locationApprox,
                                onTap: () => controller.setLocationVisibility(controller.locationApprox),
                              ),
                              SizedBox(height: 12.h),
                              _buildRadioCard(
                                context,
                                label: AppString.hideCurrentLocation,
                                isSelected: controller.locationVisibility.value == controller.locationHide,
                                onTap: () => controller.setLocationVisibility(controller.locationHide),
                              ),
                            ],
                          )),
                      SizedBox(height: 28.h),

                      // Switches List
                      Obx(() => Column(
                            children: [
                              _buildSwitchTile(
                                context,
                                title: AppString.showMyAge,
                                subtitle: AppString.displayAgeOnProfile,
                                value: controller.showAge.value,
                                onChanged: controller.toggleShowAge,
                              ),
                              _buildDivider(context),
                              _buildSwitchTile(
                                context,
                                title: AppString.showUpcomingTrips,
                                subtitle: AppString.letOthersSeeTrips,
                                value: controller.showTrips.value,
                                onChanged: controller.toggleShowTrips,
                              ),
                              _buildDivider(context),
                              _buildSwitchTile(
                                context,
                                title: AppString.allowMatchSuggestions,
                                subtitle: AppString.receiveSuggestedCompanions,
                                value: controller.allowSuggestions.value,
                                onChanged: controller.toggleAllowSuggestions,
                              ),
                              _buildDivider(context),
                              _buildSwitchTile(
                                context,
                                title: AppString.allowEventInvitations,
                                subtitle: AppString.otherMembersInviteEvents,
                                value: controller.allowInvitations.value,
                                onChanged: controller.toggleAllowInvitations,
                              ),
                            ],
                          )),
                    ],
                  ),
                ),
              ),

              // Save Action Button
              Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: CommonButton(
                  buttonWidth: double.maxFinite,
                  titleText: AppString.saveChanges,
                  onTap: controller.savePrivacySettings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioCard(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? context.appColors.buttonGradientStart
                : context.appColors.white.withValues(alpha: 0.08),
            width: 1.r,
          ),
        ),
        child: Row(
          children: [
            // Radio Circle
            Container(
              height: 20.r,
              width: 20.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? context.appColors.buttonGradientStart
                      : context.appColors.white.withValues(alpha: 0.3),
                  width: 2.r,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      height: 10.r,
                      width: 10.r,
                      decoration: BoxDecoration(
                        color: context.appColors.buttonGradientStart,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 14.w),
            // Text Label
            Expanded(
              child: CommonText(
                label,
                color: context.appColors.white,
                fontSize: 14.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  title,
                  color: context.appColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 3.h),
                CommonText(
                  subtitle,
                  color: context.appColors.textSecondary,
                  fontSize: 12.sp,
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          CommonSwitch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: context.appColors.buttonGradientStart,
            activeColor: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
            inactiveColor: context.appColors.white.withValues(alpha: 0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      color: context.appColors.white.withValues(alpha: 0.05),
      height: 1.h,
      thickness: 1.r,
    );
  }
}
