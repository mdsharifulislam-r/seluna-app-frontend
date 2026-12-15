import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

enum FriendRelationType {
  request,
  suggested,
  friend
}

class FriendDetailsScreen extends StatelessWidget {
  const FriendDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Arguments should contain friend data and relation type
    final Map<String, dynamic> data = Get.arguments as Map<String, dynamic>? ?? {};
    final FriendRelationType relationType = data['relationType'] as FriendRelationType? ?? FriendRelationType.suggested;
    final Map<String, String> friend = (data['friend'] as Map?)?.cast<String, String>() ?? {};

    final String name = friend['name'] ?? 'Maya Rivera';
    final String location = friend['location'] ?? 'Bali, Indonesia';
    final String avatar = friend['avatar'] ?? 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=800';

    // Mock data for details (as requested in the image)
    final String age = "26";
    final String homeCountry = "UK";
    final String about = "Love exploring local cafes, hiking, and capturing sunsets! Traveling to Bali soon and looking for someone to explore temples and beach clubs with. 🌴✨";
    final List<String> photos = [
      avatar,
      'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=400',
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
    ];
    final List<String> interests = ["Hiking", "Photography", "Food", "Adventure"];
    final List<String> languages = ["English", "Spanish"];
    final String tripLocation = "Bali, Indonesia";
    final String tripDates = "2026-08-15 - 2026-08-22";

    return Scaffold(
      bottomNavigationBar: _buildBottomActions(context, relationType, name, avatar),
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
                    avatar,
                    height: 420.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 420.h,
                      color: context.appColors.surfaceSecondary,
                      child: Icon(Icons.person, size: 100.r, color: context.appColors.textSecondary),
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

                  // Top Actions
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 12.h,
                    left: 16.w,
                    right: 16.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCircleAction(context, Icons.arrow_back, onTap: () => Get.back()),
                        _buildCircleAction(context, Icons.more_vert, onTap: () {}),
                      ],
                    ),
                  ),

                  // Bottom Info Overlay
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
                            if (friend['identity_verified'] == true ||
                                friend['identity_verified'] == 'true') ...[
                              SizedBox(width: 6.w),
                              const VerifiedBadge(size: 18),
                            ],
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            _buildInfoChip(context, Icons.location_on_outlined, homeCountry),
                            SizedBox(width: 8.w),
                            _buildInfoChip(context, Icons.airplanemode_active_rounded, location, isPrimary: true),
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
                    // Photos
                    _buildSectionLabel("PHOTOS"),
                    SizedBox(height: 10.h),
                    SizedBox(
                      height: 120.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: photos.length,
                        separatorBuilder: (_, __) => SizedBox(width: 10.w),
                        itemBuilder: (context, index) => ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: Image.network(
                            photos[index],
                            width: 100.w,
                            height: 120.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // About
                    _buildSectionLabel("ABOUT"),
                    SizedBox(height: 10.h),
                    _buildContainer(
                      child: CommonText(
                        about,
                        color: context.appColors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Interests
                    _buildSectionLabel("INTERESTS"),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: interests.map((interest) => Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: context.appColors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: context.appColors.white.withValues(alpha: 0.08)),
                        ),
                        child: CommonText(interest, color: context.appColors.white.withValues(alpha: 0.8), fontSize: 13),
                      )).toList(),
                    ),

                    SizedBox(height: 24.h),

                    // Languages
                    _buildSectionLabel("LANGUAGES", icon: Icons.language_rounded),
                    SizedBox(height: 10.h),
                    _buildContainer(
                      child: Wrap(
                        spacing: 8.w,
                        children: languages.map((lang) => Container(
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: context.appColors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: context.appColors.white.withValues(alpha: 0.08)),
                          ),
                          child: CommonText(lang, color: context.appColors.white.withValues(alpha: 0.8), fontSize: 13),
                        )).toList(),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Upcoming Trips
                    _buildSectionLabel("UPCOMING TRIPS", icon: Icons.airplanemode_active_rounded),
                    SizedBox(height: 10.h),
                    _buildContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CommonText(tripLocation, color: context.appColors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          SizedBox(height: 4.h),
                          CommonText(tripDates, color: context.appColors.textSecondary.withValues(alpha: 0.6), fontSize: 13),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleAction(BuildContext context, IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: context.appColors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: context.appColors.white, size: 20),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String text, {bool isPrimary = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: isPrimary 
            ? context.appColors.buttonGradientStart.withValues(alpha: 0.25)
            : context.appColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isPrimary 
              ? context.appColors.buttonGradientStart.withValues(alpha: 0.4)
              : context.appColors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: context.appColors.white.withValues(alpha: 0.8), size: 14.r),
          SizedBox(width: 6.w),
          CommonText(text, color: context.appColors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text, {IconData? icon}) {
    return Builder(builder: (context) {
      return Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 14.r),
            SizedBox(width: 6.w),
          ],
          CommonText(
            text,
            color: context.appColors.textSecondary.withValues(alpha: 0.6),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ],
      );
    });
  }

  Widget _buildContainer({required Widget child}) {
    return Builder(builder: (context) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: context.appColors.white.withValues(alpha: 0.05)),
        ),
        child: child,
      );
    });
  }

  Widget _buildBottomActions(BuildContext context, FriendRelationType relationType, String name, String avatar) {
    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: 24.h + MediaQuery.of(context).padding.bottom,
        top: 10.h,
      ),
      color: context.appColors.secondary,
      child: relationType == FriendRelationType.request
          ? Row(
              children: [
                Expanded(child: _buildActionButton(context, "Connect", Icons.person_add_alt_1_rounded, isPrimary: true, onTap: () {})),
                SizedBox(width: 12.w),
                Expanded(child: _buildActionButton(context, "Decline", Icons.close_rounded, isPrimary: false, onTap: () {})),
              ],
            )
          : relationType == FriendRelationType.suggested
              ? _buildActionButton(context, "Connect", Icons.person_add_alt_1_rounded, isPrimary: true, onTap: () {})
              : _buildActionButton(
                  context,
                  "Send message",
                  Icons.chat_bubble_outline_rounded,
                  isPrimary: true,
                  onTap: () {
                    Get.toNamed(AppRoutes.chat, arguments: {
                      'name': name,
                      'avatar': avatar,
                    });
                  },
                ),
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, {required bool isPrimary, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26.r),
          gradient: isPrimary
              ? LinearGradient(
                  colors: [context.appColors.buttonGradientStart, context.appColors.buttonGradientEnd],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: isPrimary ? null : context.appColors.white.withValues(alpha: 0.1),
          border: isPrimary ? null : Border.all(color: context.appColors.white.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: context.appColors.white, size: 20.r),
            SizedBox(width: 8.w),
            CommonText(label, color: context.appColors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ],
        ),
      ),
    );
  }
}
