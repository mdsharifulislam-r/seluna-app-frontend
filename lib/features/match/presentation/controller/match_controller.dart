import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_filter_bottom_sheet.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_report_bottom_sheet.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchController extends BaseController {
  final RxList<Map<String, dynamic>> profiles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> remainingProfiles = <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> selectedProfile = <String, dynamic>{}.obs;

  // --- Filter State Variables ---
  final RxString filterLivingIn = ''.obs;
  final RxString filterTravellingTo = ''.obs;
  final RxString filterMinAge = ''.obs;
  final RxString filterMaxAge = ''.obs;
  final RxString filterDateFrom = ''.obs;
  final RxString filterDateTo = ''.obs;
  final RxList<String> selectedInterests = <String>[].obs;
  final RxList<String> selectedLanguages = <String>[].obs;

  // --- Report State Variables ---
  final RxString selectedReportReason = ''.obs;
  final RxBool alsoBlock = false.obs;
  final RxString reportContextText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProfiles();
  }

  void _loadProfiles() {
    final list = [
      {
        'name': AppString.mayaName,
        'age': 26,
        'home_city': 'London, UK',
        'dest_city': 'Bali, Indonesia',
        'bio': AppString.mayaBio,
        'image': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
        'interests': [AppString.interestHiking, AppString.interestPhotography, AppString.interestFood, 'Adventure'],
        'photos': [
          'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800',
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
        ],
        'languages': [AppString.langEnglish, AppString.langSpanish],
        'upcoming_trips': [
          {
            'location': 'Bali, Indonesia',
            'dates': '2026-08-15 – 2026-08-22',
          }
        ],
      },
      {
        'name': AppString.memberIsabellaChen,
        'age': 24,
        'home_city': 'Berlin, Germany',
        'dest_city': 'Paris, France',
        'bio': AppString.isabellaBio,
        'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=800',
        'interests': [AppString.interestCulture, AppString.interestCafes, AppString.interestMuseums, 'Yoga'],
        'photos': [
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=800',
          'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800',
        ],
        'languages': [AppString.langGerman, AppString.langEnglish],
        'upcoming_trips': [
          {
            'location': 'Paris, France',
            'dates': '2026-09-02 – 2026-09-08',
          }
        ],
      },
      {
        'name': 'Hana Lee',
        'age': 28,
        'home_city': 'Seoul, South Korea',
        'dest_city': 'Tokyo, Japan',
        'bio': AppString.hanaBio,
        'image': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
        'interests': [AppString.interestSightseeing, AppString.interestFood, AppString.interestPhotography, 'Shopping'],
        'photos': [
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800',
          'https://images.unsplash.com/photo-1503899036084-c55cdd92da26?w=800',
        ],
        'languages': [AppString.langKorean, AppString.langJapanese, AppString.langEnglish],
        'upcoming_trips': [
          {
            'location': 'Tokyo, Japan',
            'dates': '2026-10-10 – 2026-10-15',
          }
        ],
      },
    ];
    profiles.assignAll(list);
    remainingProfiles.assignAll(list.reversed);
  }

  void swipeLeft() {
    if (remainingProfiles.isNotEmpty) {
      remainingProfiles.removeLast();
    }
  }

  void swipeRight() {
    if (remainingProfiles.isNotEmpty) {
      remainingProfiles.removeLast();
    }
  }

  void viewProfileDetails(Map<String, dynamic> profile) {
    selectedProfile.value = profile;
    Get.toNamed(AppRoutes.matchDetails);
  }

  void toggleInterest(String interest) {
    if (selectedInterests.contains(interest)) {
      selectedInterests.remove(interest);
    } else {
      selectedInterests.add(interest);
    }
  }

  void toggleLanguage(String language) {
    if (selectedLanguages.contains(language)) {
      selectedLanguages.remove(language);
    } else {
      selectedLanguages.add(language);
    }
  }

  void resetFilters() {
    filterLivingIn.value = '';
    filterTravellingTo.value = '';
    filterMinAge.value = '';
    filterMaxAge.value = '';
    filterDateFrom.value = '';
    filterDateTo.value = '';
    selectedInterests.clear();
    selectedLanguages.clear();
  }

  void applyFilters() {
    Get.back();
  }

  void showFilterBottomSheet(BuildContext context) {
    Get.bottomSheet(
      const MatchFilterBottomSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: Colors.transparent,
    );
  }

  // --- Report & Block Flows ---
  void showDetailsMenu(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C1714),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 24.h,
          bottom: 24.h + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Block Option Row
            GestureDetector(
              onTap: () {
                Get.back(); // close sheets menu
                confirmBlockUser(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.block_flipped,
                      color: context.appColors.error,
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      AppString.block,
                      color: context.appColors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: context.appColors.white.withValues(alpha: 0.1)),
            // Report Option Row
            GestureDetector(
              onTap: () {
                Get.back(); // close sheets menu
                showReportBottomSheet(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: context.appColors.white,
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      AppString.report,
                      color: context.appColors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: context.appColors.transparent,
    );
  }

  void confirmBlockUser(BuildContext context) {
    final String name = (selectedProfile['name'] as String?) ?? '';
    Get.dialog(
      AlertDialog(
        backgroundColor: context.appColors.primaryColor,
        title: CommonText(
          "Block $name?",
          color: context.appColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        content: CommonText(
          "You will no longer see their profile or messages.",
          color: context.appColors.textSecondary,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: CommonText(AppString.cancel, color: context.appColors.white.withValues(alpha: 0.7)),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              // Perform block profile updates
              final targetName = selectedProfile['name'];
              remainingProfiles.removeWhere((item) => item['name'] == targetName);
              Get.back(); // Go back from details screen
              Get.snackbar(
                "Blocked",
                "$name has been blocked.",
                backgroundColor: context.appColors.black.withValues(alpha: 0.8),
                colorText: context.appColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: CommonText(AppString.block, color: context.appColors.error, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void showReportBottomSheet(BuildContext context) {
    // Reset values first
    selectedReportReason.value = '';
    alsoBlock.value = false;
    reportContextText.value = '';

    Get.bottomSheet(
      const MatchReportBottomSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: Colors.transparent,
    );
  }

  void submitReport() {
    Get.back(); // Close Report form bottom sheet
    showReportSuccessBottomSheet();
  }

  void showReportSuccessBottomSheet() {
    final context = Get.context!;
    CommonDialog.show(
      context,
      title: AppString.reportSubmitted,
      subtitle: AppString.reportSuccessMessage,
      type: DialogType.success,
      icon: Icons.check,
      iconColor: const Color(0xFF37322F),
      primaryButtonColor: const Color(0xFF37322F),
      primaryButtonText: AppString.done,
      onPrimaryTap: () => Get.back(),
    );
  }

  void refreshProfiles() {
    _loadProfiles();
  }
}
