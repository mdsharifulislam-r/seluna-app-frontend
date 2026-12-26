import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';
import 'package:travel_seluna_app/features/friends/presentation/controller/friends_controller.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/drawer_location.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class CommonDrawer extends StatefulWidget {
  const CommonDrawer({super.key});

  @override
  State<CommonDrawer> createState() => _CommonDrawerState();
}

class _CommonDrawerState extends State<CommonDrawer> {
  final storage = Get.find<SharedPreferencesService>();

  Future<void> logOut() async {
    await storage.clearUser();
    if (Get.isRegistered<TokenManager>()) {
      await Get.find<TokenManager>().clear();
    }
    Get.offAllNamed(AppRoutes.authWelcome);
  }

  void _showLogoutDialog(BuildContext context) {
    Get.back(); // close drawer

    CommonDialog.showWarning(

        context: context,
        title: "Are you sure?",
        subtitle: "Do you want to log out",
        primaryButtonText: "Yes",
        secondaryButtonText: "No",
        onPrimaryTap: logOut,

        onSecondaryTap: ()=>Get.back()

    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.appColors.primaryColor,
      elevation: 0,
      width: MediaQuery.of(context).size.width * 0.82,
      child: Column(
        children: [
          // 1. Drawer Header Row (MENU + Close button)
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16.h,
              left: 20.w,
              right: 16.w,
              bottom: 12.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonText(
                  'MENU',
                  color: context.appColors.buttonGradientStart,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  style: const TextStyle(letterSpacing: 1.2),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(
                    Icons.close_rounded,
                    color: context.appColors.white.withValues(alpha: 0.6),
                    size: 20.r,
                  ),
                ),
              ],
            ),
          ),

          // 2. Profile Row Area
          GestureDetector(
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.profile);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              color: context.appColors.transparent,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image.network(
                      ApiConstants.resolveMediaUrl(storage.getUser()?.profileImage) ??
                          'https://i.ibb.co/z5YHLV9/profile.png',
                      width: 48.r,
                      height: 48.r,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 48.r,
                        height: 48.r,
                        color: context.appColors.surfaceSecondary,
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
                    child: CommonText(
                      (storage.getUser()?.name?.trim().isNotEmpty ?? false)
                          ? storage.getUser()!.name!.trim()
                          : 'Traveler',
                      color: context.appColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: context.appColors.textSecondary.withValues(alpha: 0.6),
                    size: 20.r,
                  ),
                ],
              ),
            ),
          ),
          Divider(
            color: context.appColors.white.withValues(alpha: 0.05),
            height: 16.h,
            thickness: 1.r,
          ),

          // 3. Scrollable List Body
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              children: [
                // CURRENT LOCATION
                const DrawerLocation(),

                // SOCIAL SECTION
                _buildSectionHeader('SOCIAL'),
                Obx(() {
                  final pending =
                      Get.find<FriendsController>().connectionRequests.length;
                  return _buildDrawerItem(
                    context,
                    icon: Icons.people_alt_outlined,
                    label: 'Friends',
                    badge: pending > 0 ? '$pending' : null,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.friends);
                    },
                  );
                }),
                SizedBox(height: 16.h),

                // YOUR LIBRARY SECTION
                _buildSectionHeader('YOUR LIBRARY'),
                _buildDrawerItem(
                  context,
                  icon: Icons.bookmark_border_rounded,
                  label: 'Saved',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.saved);
                  },
                ),
                SizedBox(height: 16.h),

                // SUPPORT SECTION
                _buildSectionHeader('SUPPORT'),
                _buildDrawerItem(
                  context,
                  icon: Icons.favorite_border_rounded,
                  label: 'Community guidelines',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.communityGuidelines);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.description_outlined,
                  label: 'Terms & conditions',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.termsConditions);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.shield_outlined,
                  label: 'Privacy policy',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.privacyPolicy);
                  },
                ),
              ],
            ),
          ),

          // 4. Log out Bottom Footer item
          Divider(
            color: context.appColors.white.withValues(alpha: 0.05),
            height: 1.h,
            thickness: 1.r,
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: _buildDrawerItem(
                context,
                icon: Icons.logout_rounded,
                label: 'Log out',
                onTap: () => _showLogoutDialog(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, top: 8.h),
      child: CommonText(
        text,
        color: context.appColors.textSecondary.withValues(alpha: 0.5),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        style: const TextStyle(letterSpacing: 0.8),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        color: context.appColors.transparent,
        child: Row(
          children: [
            // Dark icon container box
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: context.appColors.textSecondary.withValues(alpha: 0.8),
                size: 18.r,
              ),
            ),
            SizedBox(width: 14.w),

            // Item Name
            Expanded(
              child: CommonText(
                label,
                color: context.appColors.white.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),

            // Optional circular orange/brown badge
            if (badge != null) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: context.appColors.buttonGradientStart,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: CommonText(
                  badge,
                  color: context.appColors.onImage,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 10.w),
            ],

            // Right Chevron
            Icon(
              Icons.chevron_right_rounded,
              color: context.appColors.textSecondary.withValues(alpha: 0.4),
              size: 18.r,
            ),
          ],
        ),
      ),
    );
  }
}
