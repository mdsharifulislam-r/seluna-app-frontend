import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/card/common_card.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/features/settings/presentation/controller/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Settings',
        showBack: true,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          children: [
            CommonCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.person_outline, size: 24.r),
                    title: CommonText(
                      'Profile Details',
                      fontWeight: FontWeight.w500,
                    ),
                    trailing: Icon(Icons.chevron_right, size: 24.r),
                    onTap: () => Get.back(),
                  ),
                  const Divider(),
                  SizedBox(height: 12.h),
                  Obx(
                    () => SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: CommonText('System', fontSize: 11),
                          icon: Icon(Icons.brightness_auto, size: 16.r),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: CommonText('Light', fontSize: 11),
                          icon: Icon(Icons.light_mode, size: 16.r),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: CommonText('Dark', fontSize: 11),
                          icon: Icon(Icons.dark_mode, size: 16.r),
                        ),
                      ],
                      selected: {controller.themeMode.value},
                      onSelectionChanged: (value) =>
                          controller.setThemeMode(value.first),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg.h),
            const CommonText(
              'Keep app-level settings here. Feature-specific settings should live with their feature module.',
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
