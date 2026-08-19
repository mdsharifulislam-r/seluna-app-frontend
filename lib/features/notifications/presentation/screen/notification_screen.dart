import 'package:flutter/material.dart';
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
                  color: Color(0xFFAFA49D),
                  size: 16,
                ),
                SizedBox(width: 4.w),
                const CommonText(
                  AppString.markAllRead,
                  fontSize: 12,
                  color: Color(0xFFAFA49D),
                ),
              ],
            ),
          ),
        ],
        child: Obx(() {
          if (controller.notifications.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: EmptyStateWidget(
                title: 'No notifications',
                message:
                    'Push and in-app notifications can be connected through NotificationService.',
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            itemCount: controller.notifications.length,
            separatorBuilder: (context, index) => Divider(
              color: Colors.white.withAlpha(13), // 0.05 * 255 = 12.75
              height: 32.h,
            ),
            itemBuilder: (context, index) {
              final notification = controller.notifications[index];
              return _NotificationItem(notification: notification);
            },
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
            color: Color(0xFF1C1917),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getIcon(notification.type),
            color: const Color(0xFFAFA49D),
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
                      color: Colors.white,
                    ),
                  ),
                  if (!notification.isRead)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h, left: 8.w),
                      child: Container(
                        width: 8.r,
                        height: 8.r,
                        decoration: const BoxDecoration(
                          color: Color(0xFFAC7E5D),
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
                color: const Color(0xFFAFA49D),
                height: 1.4,
              ),
              SizedBox(height: 8.h),
              CommonText(
                _getTimeAgo(notification.timestamp),
                fontSize: 11,
                color: const Color(0xFF57534E),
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
