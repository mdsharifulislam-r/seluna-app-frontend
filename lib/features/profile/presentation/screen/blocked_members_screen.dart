import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/blocked_members_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class BlockedMembersScreen extends StatelessWidget {
  const BlockedMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BlockedMembersController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.blockedMembers,
        showBack: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),
              // Description label
              CommonText(
                AppString.blockMembersDesc,
                color: context.appColors.textSecondary.withValues(alpha: 0.7),
                fontSize: 13.sp,
                height: 1.4,
              ),
              SizedBox(height: 20.h),

              // Scrollable list of members
              Expanded(
                child: Obx(() {
                  if (controller.blockedMembersList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.block_flipped,
                            color: context.appColors.textSecondary.withValues(alpha: 0.3),
                            size: 48.r,
                          ),
                          SizedBox(height: 12.h),
                          CommonText(
                            "No blocked members",
                            color: context.appColors.textSecondary.withValues(alpha: 0.5),
                            fontSize: 14.sp,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: controller.blockedMembersList.length,
                    itemBuilder: (context, index) {
                      final member = controller.blockedMembersList[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _buildMemberCard(context, controller, member, index),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(
    BuildContext context,
    BlockedMembersController controller,
    BlockedMemberItem member,
    int index,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.06),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          // Avatar Image
          ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: Image.network(
              member.avatar,
              width: 44.r,
              height: 44.r,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 44.r,
                height: 44.r,
                color: context.appColors.white.withValues(alpha: 0.05),
                child: Icon(
                  Icons.person,
                  color: context.appColors.textSecondary,
                  size: 20.r,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // Name and Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: CommonText(
                        member.name,
                        color: context.appColors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (member.identityVerified) ...[
                      SizedBox(width: 5.w),
                      const VerifiedBadge(size: 16),
                    ],
                  ],
                ),
                SizedBox(height: 3.h),
                CommonText(
                  member.location,
                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                  fontSize: 12.sp,
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),

          // Unblock Button
          GestureDetector(
            onTap: () => controller.unblockMember(index),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: context.appColors.white.withValues(alpha: 0.15),
                  width: 1.r,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    color: context.appColors.textSecondary,
                    size: 14.r,
                  ),
                  SizedBox(width: 4.w),
                  CommonText(
                    AppString.unblock,
                    color: context.appColors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
