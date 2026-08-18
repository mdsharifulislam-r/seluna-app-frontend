import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchFilterBottomSheet extends GetView<MatchController> {
  const MatchFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    // Interest options list
    final List<String> interestsList = [
      AppString.interestBeach,
      AppString.interestCafes,
      AppString.interestRestaurants,
      AppString.interestNightlife,
      AppString.interestShopping,
      AppString.interestHiking,
      AppString.interestYoga,
      AppString.interestWellness,
    ];

    // Language options list
    final List<String> languagesList = [
      AppString.langEnglish,
      'Danish',
      'Swedish',
      'Norwegian',
      AppString.langGerman,
      'Dutch',
      AppString.langSpanish,
      AppString.langFrench,
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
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
            // Header Row (Title + Subtitle + Close Icon Button)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      AppString.filterMembers,
                      color: context.appColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 2.h),
                    CommonText(
                      AppString.narrowDownMatches,
                      color: context.appColors.textSecondary,
                      fontSize: 13,
                    ),
                  ],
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
            SizedBox(height: 24.h),
            Divider(color: context.appColors.white.withValues(alpha: 0.12), height: 1),
            SizedBox(height: 20.h),

            // 1. Location & Destination Section
            _buildSectionTitle(
              context,
              icon: Icons.location_on_outlined,
              title: "LOCATION & DESTINATION",
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: AppString.livingIn,
                    hintText: AppString.cityOrCountry,
                    onChanged: (val) => controller.filterLivingIn.value = val,
                    initialValue: controller.filterLivingIn.value,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: AppString.travellingTo,
                    hintText: AppString.targetDestination,
                    onChanged: (val) => controller.filterTravellingTo.value = val,
                    initialValue: controller.filterTravellingTo.value,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // 2. Age Range Section
            _buildSectionTitle(
              context,
              icon: Icons.accessibility_new_rounded,
              title: AppString.ageRange.toUpperCase(),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: "Min",
                    hintText: "Min",
                    keyboardType: TextInputType.number,
                    onChanged: (val) => controller.filterMinAge.value = val,
                    initialValue: controller.filterMinAge.value,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: CommonText(
                    "-",
                    color: context.appColors.white.withValues(alpha: 0.5),
                    fontSize: 20,
                  ),
                ),
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: "Max",
                    hintText: "Max",
                    keyboardType: TextInputType.number,
                    onChanged: (val) => controller.filterMaxAge.value = val,
                    initialValue: controller.filterMaxAge.value,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // 3. Travel Dates Section
            _buildSectionTitle(
              context,
              icon: Icons.calendar_month_outlined,
              title: AppString.travelDates.toUpperCase(),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: AppString.from,
                    hintText: "From",
                    onChanged: (val) => controller.filterDateFrom.value = val,
                    initialValue: controller.filterDateFrom.value,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildInputField(
                    context,
                    labelText: AppString.to,
                    hintText: "To",
                    onChanged: (val) => controller.filterDateTo.value = val,
                    initialValue: controller.filterDateTo.value,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // 4. Interests Section
            _buildSectionTitle(
              context,
              icon: Icons.star_outline_rounded,
              title: AppString.interests.toUpperCase(),
            ),
            SizedBox(height: 12.h),
            Obx(() {
              return Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: interestsList.map((tag) {
                  final isSelected = controller.selectedInterests.contains(tag);
                  return GestureDetector(
                    onTap: () => controller.toggleInterest(tag),
                    child: _buildFilterChip(context, text: tag, isSelected: isSelected),
                  );
                }).toList(),
              );
            }),
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: CommonText(
                "Show 7 more v",
                color: context.appColors.textSecondary.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
            SizedBox(height: 24.h),

            // 5. Languages Section
            _buildSectionTitle(
              context,
              icon: Icons.language_rounded,
              title: AppString.languages.toUpperCase(),
            ),
            SizedBox(height: 12.h),
            Obx(() {
              return Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: languagesList.map((tag) {
                  final isSelected = controller.selectedLanguages.contains(tag);
                  return GestureDetector(
                    onTap: () => controller.toggleLanguage(tag),
                    child: _buildFilterChip(context, text: tag, isSelected: isSelected),
                  );
                }).toList(),
              );
            }),
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: CommonText(
                "Show 12 more v",
                color: context.appColors.textSecondary.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
            SizedBox(height: 36.h),

            // Reset & Show Results Row
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => controller.resetFilters(),
                    child: Container(
                      height: 48.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: context.appColors.white.withValues(alpha: 0.08),
                          width: 1.r,
                        ),
                        color: context.appColors.white.withValues(alpha: 0.02),
                      ),
                      alignment: Alignment.center,
                      child: CommonText(
                        AppString.reset,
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
                    onTap: () => controller.applyFilters(),
                    child: Container(
                      height: 48.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        gradient: LinearGradient(
                          colors: [
                            context.appColors.buttonGradientStart,
                            context.appColors.buttonGradientEnd,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: CommonText(
                        AppString.showResult,
                        color: context.appColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, {required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(
          icon,
          color: context.appColors.buttonGradientStart,
          size: 14.r,
        ),
        SizedBox(width: 6.w),
        CommonText(
          title,
          color: context.appColors.buttonGradientStart,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ],
    );
  }

  Widget _buildInputField(
    BuildContext context, {
    required String labelText,
    required String hintText,
    required ValueChanged<String> onChanged,
    required String initialValue,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return CommonTextField(
      label: labelText,
      hint: hintText,
      initialValue: initialValue,
      keyboardType: keyboardType,
      onChanged: onChanged,
      borderRadius: 12.0,
      fillColor: context.appColors.white.withValues(alpha: 0.03),
      borderColor: context.appColors.white.withValues(alpha: 0.06),
      focusBorderColor: context.appColors.buttonGradientStart,
      textStyle: TextStyle(color: context.appColors.white, fontSize: 13),
      labelStyle: TextStyle(
        color: context.appColors.textSecondary.withValues(alpha: 0.7),
        fontSize: 12,
      ),
      hintStyle: TextStyle(
        color: context.appColors.textSecondary.withValues(alpha: 0.35),
        fontSize: 13,
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, {required String text, required bool isSelected}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isSelected
            ? context.appColors.buttonGradientStart.withValues(alpha: 0.15)
            : context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isSelected
              ? context.appColors.buttonGradientStart
              : context.appColors.white.withValues(alpha: 0.06),
          width: 1.r,
        ),
      ),
      child: CommonText(
        text,
        color: isSelected ? context.appColors.white : context.appColors.white.withValues(alpha: 0.75),
        fontSize: 12,
      ),
    );
  }
}
