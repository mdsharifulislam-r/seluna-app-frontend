import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchDetailsScreen extends GetView<MatchController> {
  const MatchDetailsScreen({super.key});

  // Type-safe helper methods for dynamic Map lookups
  String _getString(Map<String, dynamic> item, String key, {String defaultValue = ''}) {
    return (item[key] as String?) ?? defaultValue;
  }

  int _getInt(Map<String, dynamic> item, String key, {int defaultValue = 0}) {
    return (item[key] as int?) ?? defaultValue;
  }

  List<String> _getStringList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => e.toString()).toList();
  }

  List<Map<String, String>> _getMapList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) {
      final map = e as Map<dynamic, dynamic>;
      return {
        'location': (map['location'] as String?) ?? '',
        'dates': (map['dates'] as String?) ?? '',
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.selectedProfile;
      if (profile.isEmpty) {
        return Scaffold(
          body: MainBackground(
            showAppBar: true,
            title: AppString.tripDetails,
            showBack: true,
            child: const Center(
              child: CommonText('No profile selected.'),
            ),
          ),
        );
      }

      final String name = _getString(profile, 'name');
      final int age = _getInt(profile, 'age');
      final String homeCity = _getString(profile, 'home_city');
      final String destCity = _getString(profile, 'dest_city');
      final String bio = _getString(profile, 'bio');
      final String mainImage = _getString(profile, 'image');
      final List<String> interests = _getStringList(profile, 'interests');
      final List<String> photos = _getStringList(profile, 'photos');
      final List<String> languages = _getStringList(profile, 'languages');
      final List<Map<String, String>> upcomingTrips = _getMapList(profile, 'upcoming_trips');

      return Scaffold(
        bottomNavigationBar: _buildBottomConnectButton(context),
        body: MainBackground(
          showAppBar: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Hero Profile Photo Stack
                Stack(
                  children: [
                    Image.network(
                      mainImage,
                      height: 420.h,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 420.h,
                        color: context.appColors.surfaceSecondary,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              context.appColors.transparent,
                              context.appColors.black.withValues(alpha: 0.85),
                            ],
                            stops: const [0.6, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Back & More Circle Actions (Top Overlay)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12.h,
                      left: 16.w,
                      right: 16.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: context.appColors.black.withValues(alpha: 0.4),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.arrow_back,
                                color: context.appColors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => controller.showDetailsMenu(context),
                            child: Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: context.appColors.black.withValues(alpha: 0.4),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.more_vert,
                                color: context.appColors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Name, Age and Badges (Bottom Overlay)
                    Positioned(
                      bottom: 20.h,
                      left: 20.w,
                      right: 20.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CommonText(
                                "$name, $age",
                                color: context.appColors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.verified_rounded,
                                color: context.appColors.buttonGradientStart,
                                size: 20.r,
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              // Living Home Pin
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: context.appColors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: context.appColors.white.withValues(alpha: 0.15),
                                    width: 1.r,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: context.appColors.white.withValues(alpha: 0.7),
                                      size: 13.r,
                                    ),
                                    SizedBox(width: 4.w),
                                    CommonText(
                                      homeCity,
                                      color: context.appColors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),

                              // Destination City
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: context.appColors.buttonGradientStart.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: context.appColors.buttonGradientStart.withValues(alpha: 0.4),
                                    width: 1.r,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.airplanemode_active_rounded,
                                      color: context.appColors.white.withValues(alpha: 0.9),
                                      size: 13.r,
                                    ),
                                    SizedBox(width: 4.w),
                                    CommonText(
                                      destCity,
                                      color: context.appColors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2. Photos Section
                      if (photos.isNotEmpty) ...[
                        _buildSectionLabel(AppString.photos.toUpperCase()),
                        SizedBox(height: 10.h),
                        SizedBox(
                          height: 110.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: photos.length,
                            separatorBuilder: (context, index) => SizedBox(width: 10.w),
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: Image.network(
                                  photos[index],
                                  width: 100.w,
                                  height: 110.h,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 100.w,
                                    color: context.appColors.surfaceSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // 3. About Section
                      _buildSectionLabel(AppString.about.toUpperCase()),
                      SizedBox(height: 10.h),
                      _buildTranslucentContainer(
                        child: CommonText(
                          bio,
                          color: context.appColors.white.withValues(alpha: 0.95),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // 4. Interests Section
                      if (interests.isNotEmpty) ...[
                        _buildSectionLabel(AppString.interests.toUpperCase()),
                        SizedBox(height: 10.h),
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: interests.map((tag) {
                            return Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: context.appColors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: context.appColors.white.withValues(alpha: 0.08),
                                  width: 1.r,
                                ),
                              ),
                              child: CommonText(
                                tag,
                                color: context.appColors.white.withValues(alpha: 0.9),
                                fontSize: 12,
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // 5. Languages Section
                      if (languages.isNotEmpty) ...[
                        _buildSectionLabelWithIcon(
                          icon: Icons.language_rounded,
                          title: AppString.languages.toUpperCase(),
                        ),
                        SizedBox(height: 10.h),
                        _buildTranslucentContainer(
                          child: Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: languages.map((lang) {
                              return Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: context.appColors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: context.appColors.white.withValues(alpha: 0.08),
                                    width: 1.r,
                                  ),
                                ),
                                child: CommonText(
                                  lang,
                                  color: context.appColors.white.withValues(alpha: 0.95),
                                  fontSize: 12,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // 6. Upcoming Trips Section
                      if (upcomingTrips.isNotEmpty) ...[
                        _buildSectionLabelWithIcon(
                          icon: Icons.airplanemode_active_rounded,
                          title: AppString.upcomingTripsLabel.toUpperCase(),
                        ),
                        SizedBox(height: 10.h),
                        ...upcomingTrips.map((trip) {
                          return _buildTranslucentContainer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CommonText(
                                  trip['location']!,
                                  color: context.appColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                SizedBox(height: 4.h),
                                CommonText(
                                  trip['dates']!,
                                  color: context.appColors.textSecondary.withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ],
                            ),
                          );
                        }),
                        SizedBox(height: 12.h),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSectionLabel(String text) {
    return Builder(builder: (context) {
      return CommonText(
        text,
        color: context.appColors.textSecondary.withValues(alpha: 0.6),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.normal,
      );
    });
  }

  Widget _buildSectionLabelWithIcon({required IconData icon, required String title}) {
    return Builder(builder: (context) {
      return Row(
        children: [
          Icon(
            icon,
            color: context.appColors.textSecondary.withValues(alpha: 0.6),
            size: 14.r,
          ),
          SizedBox(width: 6.w),
          CommonText(
            title,
            color: context.appColors.textSecondary.withValues(alpha: 0.6),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ],
      );
    });
  }

  Widget _buildTranslucentContainer({required Widget child}) {
    return Builder(builder: (context) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        child: child,
      );
    });
  }

  Widget _buildBottomConnectButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: 24.h + MediaQuery.of(context).padding.bottom,
        top: 10.h,
      ),
      color: context.appColors.transparent,
      child: GestureDetector(
        onTap: () {
          // Connect trigger
        },
        child: Container(
          height: 52.h,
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
            boxShadow: [
              BoxShadow(
                color: context.appColors.buttonGradientStart.withValues(alpha: 0.2),
                blurRadius: 8.r,
                spreadRadius: 1.r,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_add_alt_1_rounded,
                color: context.appColors.white,
                size: 20.r,
              ),
              SizedBox(width: 8.w),
              CommonText(
                AppString.connect,
                color: context.appColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
