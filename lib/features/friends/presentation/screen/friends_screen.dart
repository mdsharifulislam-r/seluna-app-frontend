import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/friends/presentation/controller/friends_controller.dart';
import 'package:travel_seluna_app/features/friends/presentation/screen/friend_details_screen.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FriendsController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Friends',
        child: Obx(() {
          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            children: [
              // Connection Requests Card
              if (controller.connectionRequestCount > 0)
                _buildConnectionRequestsBanner(context, controller),

              SizedBox(height: 8.h),

              // Connected Friends
              ...List.generate(controller.friends.length, (index) {
                final friend = controller.friends[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildFriendTile(
                    context,
                    name: friend['name'] ?? '',
                    location: friend['location'] ?? '',
                    avatar: friend['avatar'] ?? '',
                    isVerified: friend['identity_verified'] == 'true',
                    onTap: () {
                      Get.toNamed(
                        AppRoutes.friendDetails,
                        arguments: {
                          'friend': friend,
                          'relationType': FriendRelationType.friend,
                        },
                      );
                    },
                  ),
                );
              }),

              SizedBox(height: 16.h),

              // Suggested for you header
              CommonText(
                'Suggested for you',
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(height: 6.h),
              CommonText(
                'Use the connect button, or tap a row to view their profile',
                color: context.appColors.textSecondary.withValues(alpha: 0.6),
                fontSize: 13,
              ),
              SizedBox(height: 16.h),

              // Suggested Friends
              ...List.generate(controller.suggestedFriends.length, (index) {
                final suggested = controller.suggestedFriends[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildSuggestedTile(
                    context,
                    name: suggested['name'] ?? '',
                    location: suggested['location'] ?? '',
                    avatar: suggested['avatar'] ?? '',
                    isVerified: suggested['identity_verified'] == 'true',
                    onConnect: () => controller.connectSuggested(index),
                    onTap: () {
                      Get.toNamed(
                        AppRoutes.friendDetails,
                        arguments: {
                          'friend': suggested,
                          'relationType': FriendRelationType.suggested,
                        },
                      );
                    },
                  ),
                );
              }),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildConnectionRequestsBanner(
    BuildContext context,
    FriendsController controller,
  ) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.connectionRequests),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.08),
            width: 1.r,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.person_add_alt_1_outlined,
                color: context.appColors.textSecondary.withValues(alpha: 0.7),
                size: 20.r,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    '${controller.connectionRequestCount} connection requests',
                    color: context.appColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    'Review and connect back',
                    color: context.appColors.textSecondary.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.appColors.textSecondary.withValues(alpha: 0.4),
              size: 22.r,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendTile(
    BuildContext context, {
    required String name,
    required String location,
    required String avatar,
    bool isVerified = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.06),
            width: 1.r,
          ),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Image.network(
                avatar,
                width: 44.r,
                height: 44.r,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 44.r,
                  height: 44.r,
                  color: context.appColors.white.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.person,
                    color: context.appColors.textSecondary,
                    size: 22.r,
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CommonText(
                          name,
                          color: context.appColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isVerified) ...[
                        SizedBox(width: 5.w),
                        const VerifiedBadge(size: 16),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    location,
                    color: context.appColors.textSecondary.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.appColors.textSecondary.withValues(alpha: 0.4),
              size: 22.r,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestedTile(
    BuildContext context, {
    required String name,
    required String location,
    required String avatar,
    bool isVerified = false,
    required VoidCallback onConnect,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.06),
            width: 1.r,
          ),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Image.network(
                avatar,
                width: 44.r,
                height: 44.r,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 44.r,
                  height: 44.r,
                  color: context.appColors.white.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.person,
                    color: context.appColors.textSecondary,
                    size: 22.r,
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CommonText(
                          name,
                          color: context.appColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isVerified) ...[
                        SizedBox(width: 5.w),
                        const VerifiedBadge(size: 16),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    location,
                    color: context.appColors.textSecondary.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onConnect,
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      context.appColors.buttonGradientStart,
                      context.appColors.buttonGradientEnd,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: context.appColors.white,
                  size: 18.r,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
