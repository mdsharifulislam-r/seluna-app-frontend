import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/friends/presentation/controller/friends_controller.dart';
import 'package:travel_seluna_app/features/friends/presentation/screen/friend_details_screen.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ConnectionRequestsScreen extends StatelessWidget {
  const ConnectionRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FriendsController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Connection requests',
        child: Obx(() {
          if (controller.connectionRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline_rounded,
                    color: context.appColors.textSecondary.withValues(alpha: 0.3),
                    size: 56.r,
                  ),
                  SizedBox(height: 16.h),
                  CommonText(
                    'No pending requests',
                    color: context.appColors.textSecondary.withValues(alpha: 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            itemCount: controller.connectionRequests.length,
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final request = controller.connectionRequests[index];
              return _buildRequestCard(
                context,
                name: request['name'] ?? '',
                location: request['location'] ?? '',
                avatar: request['avatar'] ?? '',
                onConnect: () => controller.acceptRequest(index),
                onDecline: () => controller.declineRequest(index),
                onTap: () {
                  Get.toNamed(
                    AppRoutes.friendDetails,
                    arguments: {
                      'friend': request,
                      'relationType': FriendRelationType.request,
                    },
                  );
                },
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildRequestCard(
    BuildContext context, {
    required String name,
    required String location,
    required String avatar,
    required VoidCallback onConnect,
    required VoidCallback onDecline,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.06),
          width: 1.r,
        ),
      ),
      child: Column(
        children: [
          // Profile Row
          Row(
            children: [
              ClipOval(
                child: Image.network(
                  avatar,
                  width: 52.r,
                  height: 52.r,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 52.r,
                    height: 52.r,
                    color: context.appColors.white.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.person,
                      color: context.appColors.textSecondary,
                      size: 26.r,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      name,
                      color: context.appColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 3.h),
                    CommonText(
                      location,
                      color: context.appColors.textSecondary.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          // Action Buttons Row
          Row(
            children: [
              // Connect Button
              Expanded(
                child: GestureDetector(
                  onTap: onConnect,
                  child: Container(
                    height: 40.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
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
                      'Connect',
                      color: context.appColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              // Decline Button
              Expanded(
                child: GestureDetector(
                  onTap: onDecline,
                  child: Container(
                    height: 40.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      color: context.appColors.white.withValues(alpha: 0.06),
                      border: Border.all(
                        color: context.appColors.white.withValues(alpha: 0.1),
                        width: 1.r,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: CommonText(
                      'Decline',
                      color: context.appColors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
