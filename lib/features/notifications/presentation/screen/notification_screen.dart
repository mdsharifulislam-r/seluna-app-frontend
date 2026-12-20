import 'package:flutter/material.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/states/empty_state_widget.dart';
import 'package:travel_seluna_app/data/models/notification_model.dart';
import 'package:travel_seluna_app/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class NotificationScreen extends GetView<NotificationsController> {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.notifications,
        showBack: true,
        actions: [
          GestureDetector(
            onTap: () => controller.markAllAsRead(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check,
                  color: Color(0xFF7A7268),
                  size: 16,
                ),
                SizedBox(width: 4.w),
                const CommonText(
                  AppString.markAllRead,
                  fontSize: 12,
                  color: Color(0xFF7A7268),
                ),
              ],
            ),
          ),
        ],
        child: Obx(() {
          if (controller.isLoading.value && controller.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFB67C67)),
            );
          }
          if (controller.notifications.isEmpty) {
            final failed = controller.errorMessage.value.isNotEmpty;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: EmptyStateWidget(
                title: failed ? 'Something went wrong' : 'No notifications',
                message: failed
                    ? controller.errorMessage.value
                    : 'You are all caught up. New matches, events and messages will show up here.',
                actionLabel: failed ? 'Try again' : null,
                onAction: failed ? controller.loadNotifications : null,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadNotifications,
            child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            itemCount: controller.notifications.length,
            separatorBuilder: (context, index) => Divider(
              color: context.appColors.surface, // 0.05 * 255 = 12.75
              height: 32.h,
            ),
            itemBuilder: (context, index) {
              final notification = controller.notifications[index];
              return InkWell(
                onTap: () => controller.markAsRead(notification.id),
                child: _NotificationItem(notification: notification),
              );
            },
          ),
          );
        }),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationItem({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          width: 48.r,
          height: 48.r,
          decoration: const BoxDecoration(
            color: Color(0xFFFFFFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getIcon(notification.type),
            color: const Color(0xFF7A7268),
            size: 20,
          ),
        ),
        SizedBox(width: 12.w),
        // Text Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CommonText(
                      notification.title,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.white,
                    ),
                  ),
                  if (!notification.isRead)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h, left: 8.w),
                      child: Container(
                        width: 8.r,
                        height: 8.r,
                        decoration: const BoxDecoration(
                          color: Color(0xFFB67C67),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4.h),
              CommonText(
                notification.message,
                fontSize: 12,
                color: const Color(0xFF7A7268),
                height: 1.4,
              ),
              SizedBox(height: 8.h),
              CommonText(
                _getTimeAgo(notification.timestamp),
                fontSize: 11,
                color: const Color(0xFFA69D91),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'match':
        return Icons.auto_awesome;
      case 'event':
        return Icons.notifications_none;
      case 'message':
        return Icons.chat_bubble_outline;
      case 'trip':
        return Icons.map_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  String _getTimeAgo(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} minutes ago';
    if (difference.inHours < 24) return '${difference.inHours} hours ago';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    return 'long ago';
  }
}
