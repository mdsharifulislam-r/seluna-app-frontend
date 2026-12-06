import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_controller.dart';
import 'package:travel_seluna_app/component/search_bar/common_search_bar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final String userName =
        (Get.find<SharedPreferencesService>().getUser()?.name?.trim().isNotEmpty ??
                false)
            ? Get.find<SharedPreferencesService>().getUser()!.name!.trim()
            : 'Traveler';

    return Container(
      height: 210.h,
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: MediaQuery.of(context).padding.top + 12.h,
        bottom: 16.h,
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row (Drawer, Profile, Greetings, Notifications)
            Row(
              children: [
                // Hamburger Toggle Button
                GestureDetector(
                  onTap: () => Get.find<MainBottomNavController>().openDrawer(),
                  child: Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                        width: 1.r,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.menu_rounded,
                      color: context.appColors.white,
                      size: 24.r,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                // Profile Image Avatar
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.profile),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.network(
                      ApiConstants.resolveMediaUrl(
                            Get.find<SharedPreferencesService>()
                                .getUser()
                                ?.profileImage,
                          ) ??
                          'https://i.ibb.co/z5YHLV9/profile.png',
                      width: 40.r,
                      height: 40.r,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 40.r,
                        height: 40.r,
                        color: Colors.grey,
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                // Greetings
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CommonText(
                        "Hello $userName 👋",
                        color: context.appColors.textSecondary.withValues(alpha: 0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(height: 2.h),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontFamily: 'Outfit',
                          ),
                          children: [
                            const TextSpan(
                              text: "Where are you going ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: "next?",
                              style: TextStyle(
                                color: context.appColors.buttonGradientStart,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),

                // Notification Bell icon
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    InkWell(
                      onTap: (){
                        Get.toNamed(AppRoutes.notifications);
                      },
                      child: Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1.r,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: context.appColors.white,
                          size: 24.r,
                        ),
                      ),
                    ),
                    // Red dot notification badge
                    Positioned(
                      top: 12.h,
                      right: 12.w,
                      child: Container(
                        width: 8.r,
                        height: 8.r,
                        decoration: BoxDecoration(
                          color: context.appColors.error, // Red badge color
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
      20.height,

            CommonSearchBar(
              hintText: "Search destinations, events, members...",
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              borderRadius: 16.0,
              height: 52.0,
              leading: Icon(
                Icons.search_rounded,
                color: context.appColors.textSecondary.withValues(alpha: 0.5),
                size: 22.r,
              ),
              hintStyle: TextStyle(
                color: context.appColors.textSecondary.withValues(alpha: 0.4),
                fontSize: 14.sp,
              ),
              textStyle: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      );
  }
}
