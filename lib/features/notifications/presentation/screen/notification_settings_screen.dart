import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/switch/common_switch.dart';
import 'package:travel_seluna_app/features/notifications/presentation/controller/notification_settings_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationSettingsController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.notificationSettings,
        showBack: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Obx(() => ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
                children: [
                  _buildSwitchTile(
                    context,
                    title: AppString.allNotifications,
                    subtitle: AppString.turnOffExceptSafety,
                    value: controller.allNotifications.value,
                    onChanged: controller.toggleAllNotifications,
                  ),
                  _buildDivider(context),
                  _buildSwitchTile(
                    context,
                    title: AppString.matchesLabel,
                    subtitle: AppString.newConnectionsLabel,
                    value: controller.matches.value,
                    onChanged: controller.toggleMatches,
                  ),
                  _buildDivider(context),
                  _buildSwitchTile(
                    context,
                    title: AppString.messagesLabel,
                    subtitle: AppString.newChatMessages,
                    value: controller.messages.value,
                    onChanged: controller.toggleMessages,
                  ),
                  _buildDivider(context),
                  _buildSwitchTile(
                    context,
                    title: AppString.eventsLabel,
                    subtitle: AppString.invitesAndReminders,
                    value: controller.events.value,
                    onChanged: controller.toggleEvents,
                  ),
                  _buildDivider(context),
                  _buildSwitchTile(
                    context,
                    title: AppString.offersUpdates,
                    subtitle: AppString.dealsSavedPlaceTips,
                    value: controller.offersUpdates.value,
                    onChanged: controller.toggleOffersUpdates,
                  ),
                  _buildDivider(context),
                  _buildSwitchTile(
                    context,
                    title: "Email Notifications",
                    subtitle: "Receive alerts, updates, and digests via email",
                    value: controller.emailNotifications.value,
                    onChanged: controller.toggleEmailNotifications,
                  ),
                ],
              )),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  title,
                  color: context.appColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 4.h),
                CommonText(
                  subtitle,
                  color: context.appColors.textSecondary,
                  fontSize: 12.sp,
                  height: 1.3,
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          CommonSwitch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: context.appColors.buttonGradientStart,
            activeColor: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
            inactiveColor: context.appColors.white.withValues(alpha: 0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      color: context.appColors.white.withValues(alpha: 0.05),
      height: 1.h,
      thickness: 1.r,
    );
  }
}
