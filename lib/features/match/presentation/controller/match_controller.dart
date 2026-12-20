import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/match_repository.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_filter_bottom_sheet.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_report_bottom_sheet.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchController extends BaseController {
  final MatchRepository _matchRepository = Get.find<MatchRepository>();

  final RxList<Map<String, dynamic>> profiles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> remainingProfiles = <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> selectedProfile = <String, dynamic>{}.obs;
  final RxBool loadFailed = false.obs;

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

  Map<String, dynamic> _cardToMap(MatchCard card) {
    final cityStr = card.city ?? '';
    final countryStr = card.country ?? '';
    final homeLoc = cityStr.isNotEmpty && countryStr.isNotEmpty
        ? '$cityStr, $countryStr'
        : (cityStr.isNotEmpty ? cityStr : countryStr);

    final tCity = card.travelingCity ?? '';
    final tCountry = card.travelingCountry ?? '';
    final destLoc = tCity.isNotEmpty && tCountry.isNotEmpty
        ? '$tCity, $tCountry'
        : (tCity.isNotEmpty ? tCity : tCountry);

    final img = card.resolvedImageUrl ??
        'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=800';

    return {
      'id': card.id,
      'name': card.name ?? 'Traveler',
      'age': card.age ?? 25,
      'home_city': homeLoc.isNotEmpty ? homeLoc : 'Worldwide',
      'dest_city': destLoc.isNotEmpty ? destLoc : 'Exploring',
      'bio': card.bio ?? 'Passionate solo traveler looking for adventure!',
      'image': img,
      'interests': card.interests,
      'photos': [img],
      'languages': card.languages.isNotEmpty ? card.languages : ['English'],
      'identity_verified': card.identityVerified,
      'upcoming_trips': [
        {
          'location': destLoc.isNotEmpty ? destLoc : 'Upcoming Journey',
          'dates': 'Flexible travel dates',
        }
      ],
    };
  }

  Future<void> _loadProfiles() async {
    loadFailed.value = false;
    try {
      await runWithLoading(() async {
        final cards = await _matchRepository.getMatchDeck(
          minAge: int.tryParse(filterMinAge.value),
          maxAge: int.tryParse(filterMaxAge.value),
          startDate: filterDateFrom.value.isNotEmpty ? filterDateFrom.value : null,
          endDate: filterDateTo.value.isNotEmpty ? filterDateTo.value : null,
          travelingAddress: filterTravellingTo.value.isNotEmpty ? filterTravellingTo.value : null,
          livingAddress: filterLivingIn.value.isNotEmpty ? filterLivingIn.value : null,
          interests: selectedInterests.isNotEmpty ? selectedInterests.toList() : null,
          languages: selectedLanguages.isNotEmpty ? selectedLanguages.toList() : null,
        );

        if (cards.isNotEmpty) {
          final mapped = cards.map(_cardToMap).toList();
          profiles.assignAll(mapped);
          remainingProfiles.assignAll(mapped.reversed);
          return;
        }
      });
    } catch (_) {
      profiles.clear();
      remainingProfiles.clear();
      loadFailed.value = true;
    }

    // No fake fallback: an empty deck is shown as an empty state in the UI.
  }

  Future<void> swipeLeft() async {
    if (remainingProfiles.isNotEmpty) {
      final card = remainingProfiles.removeLast();
      final id = card['id']?.toString();
      if (id != null) {
        try {
          await _matchRepository.act(id, connect: false);
        } catch (_) {}
      }
    }
  }

  Future<void> swipeRight() async {
    if (remainingProfiles.isNotEmpty) {
      final card = remainingProfiles.removeLast();
      final id = card['id']?.toString();
      if (id != null) {
        try {
          final res = await _matchRepository.act(id, connect: true);
          if (res.isMatch) {
            _showMatchCelebration(res, card);
          }
        } catch (_) {}
      }
    }
  }

  void _showMatchCelebration(
    MatchActionResult res,
    Map<String, dynamic> card,
  ) {
    final context = Get.context;
    if (context == null) return;

    final targetName =
        (res.matchedUser?.name ?? card['name'] ?? 'Traveler').toString();
    final targetImage =
        (res.matchedUser?.resolvedImageUrl ?? card['image'] ?? '').toString();

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(
              color: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
              width: 1.5.r,
            ),
            boxShadow: [
              BoxShadow(
                color: context.appColors.buttonGradientStart.withValues(alpha: 0.15),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Heart badge
              Container(
                width: 64.r,
                height: 64.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.appColors.buttonGradientStart,
                      context.appColors.buttonGradientEnd,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  color: context.appColors.white,
                  size: 34.r,
                ),
              ),
              SizedBox(height: 18.h),
              CommonText(
                "It's a Match!",
                color: context.appColors.white,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 8.h),
              CommonText(
                "You and $targetName have connected with each other.",
                color: context.appColors.textSecondary,
                fontSize: 14.sp,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20.h),
              // Matched user avatar
              ClipRRect(
                borderRadius: BorderRadius.circular(50.r),
                child: Image.network(
                  targetImage,
                  width: 90.r,
                  height: 90.r,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 90.r,
                    height: 90.r,
                    color: context.appColors.surface,
                    child: Icon(Icons.person, color: context.appColors.white, size: 40.r),
                  ),
                ),
              ),
              SizedBox(height: 28.h),
              // Chat Now Button
              GestureDetector(
                onTap: () {
                  Get.back();
                  Get.toNamed(
                    AppRoutes.chat,
                    arguments: <String, dynamic>{
                      'id': res.chatId ?? '',
                      'name': targetName,
                      'avatar': targetImage,
                    },
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.appColors.buttonGradientStart,
                        context.appColors.buttonGradientEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  alignment: Alignment.center,
                  child: CommonText(
                    "Send Message",
                    color: context.appColors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              // Keep Swiping Button
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: double.infinity,
                  height: 44.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: context.appColors.border,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: CommonText(
                    "Keep Swiping",
                    color: context.appColors.white.withValues(alpha: 0.8),
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    _loadProfiles();
  }

  void applyFilters() {
    Get.back();
    _loadProfiles();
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
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
          border: Border.all(
            color: context.appColors.border,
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
            GestureDetector(
              onTap: () {
                Get.back();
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
            GestureDetector(
              onTap: () {
                Get.back();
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
              Get.back();
              final targetName = selectedProfile['name'];
              remainingProfiles.removeWhere((item) => item['name'] == targetName);
              Get.back();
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
    Get.back();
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
      iconColor: const Color(0xFFB67C67),
      primaryButtonColor: const Color(0xFFB67C67),
      primaryButtonText: AppString.done,
      onPrimaryTap: () => Get.back(),
    );
  }

  Future<void> refreshProfiles() async {
    // Show the spinner right away and keep it long enough to read as feedback.
    setLoading(true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await _loadProfiles();
  }
}
