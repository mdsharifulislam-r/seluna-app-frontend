import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Profile',
        showBack: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: 20.h),

              // Compact Identity Verification Card (for unverified users)
              Obx(() {
                final p = controller.rxProfile.value;
                final isVerified = p != null && p.identityVerified && p.ageVerified;
                if (p == null || isVerified) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h),
                  child: _buildVerificationCard(context, p.verificationStatus),
                );
              }),

              // Large Circular Avatar with Checkmark
              Center(
                child: Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.appColors.buttonGradientStart
                              .withValues(alpha: 0.3),
                          width: 2.r,
                        ),
                      ),
                      child: ClipOval(
                        child: Obx(() {
                          final url = controller.avatarUrl;
                          Widget placeholder() => Container(
                                width: 90.r,
                                height: 90.r,
                                color: context.appColors.white.withValues(
                                  alpha: 0.1,
                                ),
                                child: Icon(
                                  Icons.person,
                                  color: context.appColors.textSecondary,
                                  size: 40.r,
                                ),
                              );
                          if (url == null || url.isEmpty) return placeholder();
                          return Image.network(
                            url,
                            width: 90.r,
                            height: 90.r,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => placeholder(),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Profile Name & Age Row
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CommonText(
                      controller.rxProfile.value?.age != null
                          ? '${controller.displayName} · ${controller.rxProfile.value!.age}'
                          : controller.displayName,
                      color: context.appColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    if (controller.rxProfile.value?.identityVerified == true &&
                        controller.rxProfile.value?.ageVerified == true) ...[
                      SizedBox(width: 6.w),
                      const VerifiedBadge(size: 18),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // Compact Identity Verification Card (for unverified users)
              Obx(() {
                final p = controller.rxProfile.value;
                final isVerified = p != null && p.identityVerified && p.ageVerified;
                if (p == null || isVerified) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h),
                  child: _buildVerificationCard(context, p.verificationStatus),
                );
              }),

              // Seluna Plus Member Banner Card (paid, active subscriptions only)
              Obx(() => !controller.isPlus
                  ? const SizedBox.shrink()
                  : Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF3F2F26),
                        const Color(0xFF1E1713),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: context.appColors.buttonGradientStart.withValues(
                        alpha: 0.15,
                      ),
                      width: 1.r,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appColors.white.withValues(
                            alpha: 0.05,
                          ),
                        ),
                        child: Icon(
                          Icons.workspace_premium_rounded,
                          color: context.appColors.buttonGradientStart,
                          size: 20.r,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonText(
                              'Seluna Plus Member',
                              color: context.appColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: 2.h),
                            CommonText(
                              'Exclusive deals & verified travel community',
                              color: context.appColors.textSecondary.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 11,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.buttonGradientStart
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: context.appColors.buttonGradientStart
                                .withValues(alpha: 0.3),
                            width: 0.5.r,
                          ),
                        ),
                        child: CommonText(
                          'ACTIVE',
                          color: context.appColors.buttonGradientStart,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
              SizedBox(height: 24.h),

              // PERSONAL INFO SECTION
              _buildSectionHeader(context, 'PERSONAL INFO'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appColors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      width: 1.r,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        context,
                        icon: Icons.person_outline_rounded,
                        title: 'Personal details',
                        onTap: () => Get.toNamed(AppRoutes.editProfile),
                      ),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.camera_alt_outlined,
                        title: 'Photos',
                        onTap: () => Get.toNamed(AppRoutes.editPhotos),
                      ),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.auto_awesome_outlined,
                        title: 'Preferences',
                        onTap: () => Get.toNamed(AppRoutes.editPreferences),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Compact Identity Verification Card (for unverified users)
              Obx(() {
                final p = controller.rxProfile.value;
                final isVerified = p != null && p.identityVerified && p.ageVerified;
                if (p == null || isVerified) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h),
                  child: _buildVerificationCard(context, p.verificationStatus),
                );
              }),

              // SETTINGS SECTION
              _buildSectionHeader(context, 'SETTINGS'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appColors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      width: 1.r,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        context,
                        icon: Icons.lock_outline_rounded,
                        title: 'Privacy',
                        onTap: () => Get.toNamed(AppRoutes.editPrivacy),
                      ),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.notifications_none_rounded,
                        title: 'Notification Settings',
                        onTap: () =>
                            Get.toNamed(AppRoutes.notificationSettings),
                      ),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.block_flipped,
                        title: 'Blocked members',
                        onTap: () => Get.toNamed(AppRoutes.blockedMembers),
                      ),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.key_outlined,
                        title: 'Change password',
                        onTap: () => Get.toNamed(AppRoutes.changePassword),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Compact Identity Verification Card (for unverified users)
              Obx(() {
                final p = controller.rxProfile.value;
                final isVerified = p != null && p.identityVerified && p.ageVerified;
                if (p == null || isVerified) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h),
                  child: _buildVerificationCard(context, p.verificationStatus),
                );
              }),

              // Help & Support, Log out, Delete Account list
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appColors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      width: 1.r,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        context,
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        onTap: () => Get.toNamed(AppRoutes.helpSupport),
                      ),
                      _buildDivider(context),
                      _buildDivider(context),
                      _buildListTile(
                        context,
                        icon: Icons.delete_outline_rounded,
                        title: 'Delete account',
                        isDanger: true,
                        onTap: () => Get.toNamed(AppRoutes.deleteAccount),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationCard(BuildContext context, String status) {
    const colors = ThemeColor.dark;
    final isPending = status == 'pending' ||
        status == 'review' ||
        status == 'manual_review_requested';
    final statusColor = isPending ? colors.warning : colors.primary;
    final subtitle = isPending
        ? 'Verification in progress. Tap to check status.'
        : 'Confirm you are 18+ and female with Veriff.';

    return GestureDetector(
      onTap: () => Get.toNamed<dynamic>(AppRoutes.verifyIdentity),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.surface3,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.borderStrong, width: 1),
              ),
              child: Icon(
                Icons.shield_outlined,
                color: statusColor,
                size: 20,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    'Verify your identity',
                    color: colors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    subtitle,
                    color: colors.textMuted,
                    fontSize: 12,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: colors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 10.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: CommonText(
          title,
          color: context.appColors.textSecondary.withValues(alpha: 0.4),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          style: const TextStyle(letterSpacing: 0.8),
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    final Color color = isDanger
        ? context.appColors.error
        : context.appColors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        color: context.appColors.transparent,
        child: Row(
          children: [
            Icon(
              icon,
              color: isDanger
                  ? context.appColors.error
                  : context.appColors.white.withValues(alpha: 0.6),
              size: 20.r,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: CommonText(
                title,
                color: color,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDanger
                  ? context.appColors.error.withValues(alpha: 0.5)
                  : context.appColors.textSecondary.withValues(alpha: 0.3),
              size: 20.r,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      color: context.appColors.white.withValues(alpha: 0.05),
      height: 1.h,
      thickness: 1.r,
      indent: 16.w,
      endIndent: 16.w,
    );
  }
}
