import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/edite_preferences_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EditPreferencesScreen extends StatelessWidget {
  const EditPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditePreferencesController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.preferences,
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
                      // Languages Section
                      _buildSectionHeader(context, AppString.languages),
                      SizedBox(height: 12.h),
                      Obx(() => Wrap(
                            spacing: 8.w,
                            runSpacing: 10.h,
                            children: controller.languages.map((lang) {
                              final isSelected = controller.selectedLanguages.contains(lang);
                              return _buildChip(
                                context,
                                label: lang,
                                isSelected: isSelected,
                                onTap: () => controller.toggleLanguage(lang),
                              );
                            }).toList(),
                          )),
                      SizedBox(height: 24.h),

                      // Travel Style Section
                      _buildSectionHeader(context, AppString.travelStyleLabel),
                      SizedBox(height: 12.h),
                      Obx(() => Wrap(
                            spacing: 8.w,
                            runSpacing: 10.h,
                            children: controller.travelStyles.map((style) {
                              final isSelected = controller.selectedTravelStyles.contains(style);
                              return _buildChip(
                                context,
                                label: style,
                                isSelected: isSelected,
                                onTap: () => controller.toggleTravelStyle(style),
                              );
                            }).toList(),
                          )),
                      SizedBox(height: 24.h),

                      // Interests Section
                      _buildSectionHeader(context, AppString.interestsLabel),
                      SizedBox(height: 12.h),
                      Obx(() => Wrap(
                            spacing: 8.w,
                            runSpacing: 10.h,
                            children: controller.interests.map((interest) {
                              final isSelected = controller.selectedInterests.contains(interest);
                              return _buildChip(
                                context,
                                label: interest,
                                isSelected: isSelected,
                                onTap: () => controller.toggleInterest(interest),
                              );
                            }).toList(),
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
                  titleText: AppString.savePreferences,
                  onTap: controller.savePreferences,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return CommonText(
      title,
      color: context.appColors.white.withValues(alpha: 0.9),
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? context.appColors.white.withValues(alpha: 0.12)
              : context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? context.appColors.buttonGradientStart
                : context.appColors.white.withValues(alpha: 0.08),
            width: 1.r,
          ),
        ),
        child: CommonText(
          label,
          color: isSelected
              ? context.appColors.white
              : context.appColors.textSecondary.withValues(alpha: 0.6),
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
