import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EventCard extends StatelessWidget {
  final EventModel event;

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed<void>(AppRoutes.eventDetails, arguments: event),
      child: Container(
        height: 180.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.08),
          width: 1.r,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          children: [
            Positioned.fill(
              child: CommonImage(
                src: event.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.appColors.transparent,
                      context.appColors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDateBadge(context),
                      _buildBookmarkButton(context),
                    ],
                  ),
                  const Spacer(),
                  CommonText(
                    event.title,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.appColors.white,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: context.appColors.textSecondary,
                        size: 14.r,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: CommonText(
                          event.location,
                          fontSize: 13,
                          color: context.appColors.textSecondary,
                        ),
                      ),
                      _buildAttendees(context),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildDateBadge(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.1),
          width: 1.r,
        ),
      ),
      child: CommonText(
        event.date,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: context.appColors.white,
      ),
    );
  }

  Widget _buildBookmarkButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.find<EventsController>().toggleBookmark(event.id),
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: context.appColors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: Obx(() => Icon(
              Get.find<SavedController>().isSaved('event', event.id)
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: context.appColors.white,
              size: 20.r,
            )),
      ),
    );
  }

  Widget _buildAttendees(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 50.w,
          height: 24.h,
          child: Stack(
            children: List.generate(event.attendees.length, (index) {
              return Positioned(
                left: index * 14.0,
                child: Container(
                  width: 24.r,
                  height: 24.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appColors.black,
                      width: 1.5.r,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: CommonImage(
                      src: event.attendees[index].imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(width: 4.w),
        CommonText(
          "${event.attendeeCount} ${AppString.goingCountSuffix}",
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: context.appColors.white,
        ),
      ],
    );
  }
}
