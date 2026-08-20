import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class WhosComingScreen extends StatelessWidget {
  const WhosComingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EventModel event = Get.arguments as EventModel;

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.whosComing,
        showBack: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: CommonText(
                "GOING (${event.attendees.length} OF MAX ${event.maxAttendees ?? 0})",
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: context.appColors.textSecondary,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: event.attendees.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final attendee = event.attendees[index];
                  return _AttendeeCard(attendee: attendee);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendeeCard extends StatelessWidget {
  final AttendeeModel attendee;

  const _AttendeeCard({required this.attendee});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: CommonImage(
              src: attendee.imageUrl,
              width: 48.r,
              height: 48.r,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  attendee.name,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.appColors.white,
                ),
                CommonText(
                  attendee.location,
                  fontSize: 12,
                  color: context.appColors.textSecondary,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: context.appColors.textSecondary,
            size: 20.r,
          ),
          SizedBox(width: 12.w),
          _buildActionButton(context, Icons.chat_bubble_outline),
          SizedBox(width: 8.w),
          _buildActionButton(context, Icons.delete_outline, isDestructive: true),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, IconData icon,
      {bool isDestructive = false}) {
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        shape: BoxShape.circle,
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Icon(
        icon,
        color: isDestructive ? context.appColors.error : context.appColors.white,
        size: 18.r,
      ),
    );
  }
}
