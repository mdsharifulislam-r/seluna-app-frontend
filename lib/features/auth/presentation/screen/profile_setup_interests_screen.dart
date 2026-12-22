import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_background.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';

class ProfileSetupInterestsScreen extends StatefulWidget {
  const ProfileSetupInterestsScreen({super.key});

  @override
  State<ProfileSetupInterestsScreen> createState() => _ProfileSetupInterestsScreenState();
}

class _ProfileSetupInterestsScreenState extends State<ProfileSetupInterestsScreen> {
  final List<String> _selectedTravelStyles = [];
  final List<String> _selectedInterests = [];

  // Reusable dynamic labels mapped to localized AppString keys
  final Map<String, String> _travelStyleLabels = {
    AppString.styleLuxury: "Luxury",
    AppString.styleBudget: "Budget",
    AppString.styleBackpacking: "Backpacking",
    AppString.styleCityBreak: "City Breaks",
    AppString.styleBeachHolidays: "Beach Holidays",
    AppString.styleWellness: "Wellness",
    AppString.styleAdventure: "Adventure",
    AppString.styleDigitalNomad: "Digital Nomad",
  };

  final Map<String, String> _interestLabels = {
    AppString.interestBeach: "Beach",
    AppString.interestCafes: "Cafes",
    AppString.interestRestaurants: "Restaurants",
    AppString.interestNightlife: "Nightlife",
    AppString.interestShopping: "Shopping",
    AppString.interestHiking: "Hiking",
    AppString.interestYoga: "Yoga",
    AppString.interestWellness: "Wellness",
    AppString.interestCoworking: "Coworking",
    AppString.interestCulture: "Culture",
    AppString.interestFood: "Food",
    AppString.interestAdventure: "Adventure",
    AppString.interestPhotography: "Photography",
    AppString.interestWine: "Wine",
    AppString.interestRelaxation: "Relaxation",
  };

  void _toggleTravelStyle(String styleKey) {
    setState(() {
      if (_selectedTravelStyles.contains(styleKey)) {
        _selectedTravelStyles.remove(styleKey);
      } else {
        _selectedTravelStyles.add(styleKey);
      }
    });
  }

  void _toggleInterest(String interestKey) {
    setState(() {
      if (_selectedInterests.contains(interestKey)) {
        _selectedInterests.remove(interestKey);
      } else {
        _selectedInterests.add(interestKey);
      }
    });
  }

  void _onContinue() {
    final styles = _selectedTravelStyles
        .map((k) => _travelStyleLabels[k] ?? k)
        .toList();
    final interests = _selectedInterests
        .map((k) => _interestLabels[k] ?? k)
        .toList();
    // Finalize registration step and redirect user to main screen
    Get.find<AuthController>().submitOnboarding(
      travelStyles: styles,
      interests: interests,
    );
  }

  Widget _buildCategoryTitle(String text) {
    return CommonText(
      text,
      color: context.appColors.white,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB67C67) : context.appColors.surface,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFB67C67)
                : context.appColors.border,
            width: 1.r,
          ),
        ),
        child: CommonText(
          label,
          color: isSelected ? context.appColors.onImage : context.appColors.white,
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommonBackground(
        showAppBar: true,
        showBack: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 24.h,
            bottom: 16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 16.h),

              // Step Indicator text
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  "3 / 3",
                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12.h),

              // Title
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  AppString.whatAreYouInto,
                  color: context.appColors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),

              // Subtitle
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  AppString.interestsHint,
                  color: context.appColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 24.h),

              // Progress Dashed Indicators
              Row(
                children: [
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: context.appColors.border,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: context.appColors.border,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 32.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB67C67),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              // 1. Travel style category
              _buildCategoryTitle(AppString.travelStyle),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 10.h,
                children: _travelStyleLabels.entries.map((entry) {
                  final key = entry.key;
                  final label = entry.value;
                  final isSelected = _selectedTravelStyles.contains(key);
                  return _buildChip(
                    label: label,
                    isSelected: isSelected,
                    onTap: () => _toggleTravelStyle(key),
                  );
                }).toList(),
              ),
              SizedBox(height: 32.h),

              // 2. Interests category
              _buildCategoryTitle(AppString.interests),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 10.h,
                children: _interestLabels.entries.map((entry) {
                  final key = entry.key;
                  final label = entry.value;
                  final isSelected = _selectedInterests.contains(key);
                  return _buildChip(
                    label: label,
                    isSelected: isSelected,
                    onTap: () => _toggleInterest(key),
                  );
                }).toList(),
              ),
              SizedBox(height: 48.h),

              // Continue Button
              Obx(
                () => CommonButton(
                  buttonWidth: double.maxFinite,
                  buttonRadius: 16.0,
                  titleText: AppString.continueLabel,
                  isLoading: Get.find<AuthController>().isLoading.value,
                  onTap: _onContinue,
                ),
              ),
              SizedBox(height: 24.h),

              // Skip Link
              GestureDetector(
                onTap: _onContinue, // Skip also submits setup
                child: Center(
                  child: CommonText(
                    AppString.skipForNow,
                    color: context.appColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
