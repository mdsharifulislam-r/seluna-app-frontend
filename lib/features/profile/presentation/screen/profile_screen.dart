import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/card/common_card.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    controller.loadUserData();
    return CommonScaffold(
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        children: [
          CircleAvatar(
            radius: 44.r,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.person_outline,
              size: 44.r,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          Obx(() {
            final user = controller.rxUser.value;
            return CommonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    user?.name ?? 'Guest User',
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CommonText(user?.email ?? 'No email associated'),
                ],
              ),
            );
          }),
          SizedBox(height: AppSpacing.lg.h),
          CommonButton(
            titleText: "Edit Profile",
            onTap: () => Get.toNamed(AppRoutes.editProfile),
          ),

          10.height,
          CommonButton(
            titleText: "Change Password",
            onTap: () => Get.toNamed(AppRoutes.changePassword),
          ),
        ],
      ),
    );
  }
}
