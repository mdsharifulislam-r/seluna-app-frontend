import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    controller.loadUserData();

    return Scaffold(
      body: MainBackground(
        child: Column(
          children: [
            // 1. Custom App Bar
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12.h,
                left: 16.w,
                right: 16.w,
                bottom: 16.h,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(22.r), // Circular for back button
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                          width: 1.r,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.arrow_back,
                        color: context.appColors.white,
                        size: 20.r,
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  CommonText(
                    "Profile",
                    color: context.appColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                children: [
                  // 2. Profile Info Section
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
                              width: 1.r,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(60.r),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300',
                              width: 100.r,
                              height: 100.r,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Obx(() {
                          final user = controller.rxUser.value;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CommonText(
                                "${user?.name ?? 'Clara Nielsen'} · 30",
                                color: context.appColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.verified_rounded,
                                color: context.appColors.buttonGradientStart,
                                size: 18.r,
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // 3. Membership Card
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.appColors.buttonGradientStart.withValues(alpha: 0.2),
                          context.appColors.buttonGradientStart.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: context.appColors.buttonGradientStart.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            color: context.appColors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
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
                                "Seluna Plus Member",
                                color: context.appColors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              CommonText(
                                "Exclusive deals & verified travel community",
                                color: context.appColors.textSecondary.withValues(alpha: 0.6),
                                fontSize: 11,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: context.appColors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: CommonText(
                            "ACTIVE",
                            color: context.appColors.buttonGradientStart,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // 4. PERSONAL INFO Section
                  _buildSectionTitle(context, "PERSONAL INFO"),
                  Container(
                    decoration: BoxDecoration(
                      color: context.appColors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        _buildProfileItem(
                          context,
                          icon: Icons.person_outline_rounded,
                          title: "Personal details",
                          onTap: () => Get.toNamed(AppRoutes.editProfile),
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.camera_alt_outlined,
                          title: "Photos",
                          onTap: () {},
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.auto_awesome_outlined,
                          title: "Preferences",
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // 5. SETTINGS Section
                  _buildSectionTitle(context, "SETTINGS"),
                  Container(
                    decoration: BoxDecoration(
                      color: context.appColors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        _buildProfileItem(
                          context,
                          icon: Icons.shield_outlined,
                          title: "Privacy",
                          onTap: () {},
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.notifications_none_rounded,
                          title: "Notifications",
                          onTap: () => Get.toNamed(AppRoutes.notifications),
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.block_flipped,
                          title: "Blocked members",
                          onTap: () {},
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.lock_outline_rounded,
                          title: "Change password",
                          onTap: () => Get.toNamed(AppRoutes.changePassword),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // 6. Support & Logout Section
                  Container(
                    decoration: BoxDecoration(
                      color: context.appColors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        _buildProfileItem(
                          context,
                          icon: Icons.help_outline_rounded,
                          title: "Help & Support",
                          onTap: () {},
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.logout_rounded,
                          title: "Log out",
                          onTap: () {
                            CommonDialog.showWarning(
                              context: context,
                              title: "Log-Out",
                              subtitle: "Are you sure want to logout?",
                              onPrimaryTap: () => controller.logout(),
                            );
                          },
                        ),
                        _buildDivider(context),
                        _buildProfileItem(
                          context,
                          icon: Icons.delete_outline_rounded,
                          title: "Delete account",
                          titleColor: context.appColors.error,
                          iconColor: context.appColors.error,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, left: 4.w),
      child: CommonText(
        title,
        color: context.appColors.textSecondary.withValues(alpha: 0.5),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        style: const TextStyle(letterSpacing: 1.1),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      color: context.appColors.white.withValues(alpha: 0.05),
      height: 1.h,
      indent: 16.w,
      endIndent: 16.w,
    );
  }

  Widget _buildProfileItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
        color: Colors.transparent, // Ensure full area is clickable
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? context.appColors.textSecondary.withValues(alpha: 0.7),
              size: 20.r,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: CommonText(
                title,
                color: titleColor ?? context.appColors.white.withValues(alpha: 0.9),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.appColors.textSecondary.withValues(alpha: 0.3),
              size: 20.r,
            ),
          ],
        ),
      ),
    );
  }
}
