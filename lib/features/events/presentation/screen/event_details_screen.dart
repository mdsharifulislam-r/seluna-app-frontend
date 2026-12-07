import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EventModel event = Get.arguments as EventModel;

    return Scaffold(
      body: MainBackground(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroImage(context, event),
                        Padding(
                          padding: EdgeInsets.all(20.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonText(
                                event.title,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: context.appColors.white,
                              ),
                              SizedBox(height: 16.h),
                              CommonText(
                                event.description,
                                fontSize: 14,
                                color: context.appColors.textSecondary,
                                height: 1.5,
                              ),
                              SizedBox(height: 24.h),
                              _buildInfoRow(context, Icons.calendar_today_outlined,
                                  "${event.date}${event.timeRange != null ? ' \u00B7 ${event.timeRange}' : ''}"),
                              _buildInfoRow(context, Icons.location_on_outlined,
                                  event.fullAddress ?? event.location),
                              _buildInfoRow(context, Icons.people_outline,
                                  "${event.attendeeCount} ${AppString.goingCountSuffix}${event.maxAttendees != null ? ' \u00B7 ${AppString.maxPrefix} ${event.maxAttendees}' : ''}"),
                              _buildInfoRow(context, Icons.language_outlined,
                                  "${AppString.languagesPrefix} \u00B7 ${event.languages.join(', ')}"),
                              SizedBox(height: 8.h),
                              CommonText(
                                AppString.openToJoin,
                                fontSize: 14,
                                color: context.appColors.textSecondary,
                              ),
                              SizedBox(height: 24.h),
                              if (event.isMyEvent)
                                _buildWhosComing(context, event)
                              else
                                _buildHostedBy(context, event),
                              SizedBox(height: 24.h),
                              _buildMapPlaceholder(context),
                              SizedBox(height: 140.h),
                            ],
                          ),
                        ),


                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Header
            _buildCustomTopBar(context, event),
            // Bottom Action Bar
            Positioned(
              bottom: 24.h,
              left: 20.w,
              right: 20.w,
              child: _buildBottomActions(context, event),
            ),




          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage(BuildContext context, EventModel event) {
    return Stack(
      children: [
        CommonImage(
          src: event.imageUrl,
          height: 320.h,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
        Positioned(
          bottom: 20.h,
          left: 20.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: context.appColors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: context.appColors.white.withValues(alpha: 0.1),
                width: 1.r,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6.r,
                  height: 6.r,
                  decoration: BoxDecoration(
                    color: context.appColors.buttonGradientStart,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                CommonText(
                  event.category,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomTopBar(BuildContext context, EventModel event) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10.h,
      left: 16.w,
      right: 16.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildCircleButton(
            context,
            icon: Icons.arrow_back,
            onTap: () => Get.back<void>(),
          ),
          CommonText(
            AppString.eventDetails,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: context.appColors.white,
          ),
          if (event.isMyEvent)
            _buildMoreMenu(context, event)
          else
            Obx(() => _buildCircleButton(
                  context,
                  icon: Get.find<SavedController>().isSaved('event', event.id)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  onTap: () {
                    Get.find<EventsController>().toggleBookmark(event.id);
                  },
                )),
        ],
      ),
    );
  }

  Widget _buildCircleButton(BuildContext context,
      {required IconData icon, VoidCallback? onTap}) {
    final widget = Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: context.appColors.black.withValues(alpha: 0.3),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: context.appColors.white, size: 20.r),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: widget,
      );
    }
    return widget;
  }

  Widget _buildMoreMenu(BuildContext context, EventModel event) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 45),
      color: context.appColors.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, color: context.appColors.white, size: 18.r),
              SizedBox(width: 12.w),
              CommonText(AppString.editEvent, color: context.appColors.white, fontSize: 14),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: context.appColors.error, size: 18.r),
              SizedBox(width: 12.w),
              CommonText(AppString.deleteEvent, color: context.appColors.error, fontSize: 14),
            ],
          ),
        ),
      ],
      onSelected: (val) {
        if (val == 'delete') {
          Get.find<EventsController>().deleteEvent(event.id);
          Get.back<void>();
        } else if (val == 'edit') {
          Get.toNamed<void>(AppRoutes.createEvent, arguments: event);
        }
      },
      child: _buildCircleButton(context, icon: Icons.more_vert),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Icon(icon, color: context.appColors.textSecondary, size: 18.r),
          SizedBox(width: 12.w),
          Expanded(
            child: CommonText(
              text,
              fontSize: 14,
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHostedBy(BuildContext context, EventModel event) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(25.r),
            child: CommonImage(
              src: (event.hostImageUrl != null && event.hostImageUrl!.isNotEmpty)
                  ? event.hostImageUrl!
                  : 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100', // Global placeholder
              width: 50.r,
              height: 50.r,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  AppString.hostedBy,
                  fontSize: 13,
                  color: context.appColors.textSecondary,
                ),
                CommonText(
                  event.hostName ?? '',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.white,
                ),
              ],
            ),
          ),
          _buildCircleButton(context, icon: Icons.chat_bubble_outline, onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildWhosComing(BuildContext context, EventModel event) {
    return GestureDetector(
      onTap: () => Get.toNamed<void>(AppRoutes.whosComing, arguments: event),
      child: Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonText(
              AppString.whosComing,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: context.appColors.white,
            ),
            SizedBox(height: 4.h),
            CommonText(
              "${event.attendeeCount} ${AppString.goingCountSuffix} \u00B7 ${AppString.maxPrefix} ${event.maxAttendees}",
              fontSize: 12,
              color: context.appColors.textSecondary,
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                _buildAttendeeStack(context, event.attendees.map((e) => e.imageUrl).toList()),
                SizedBox(width: 12.w),
                Expanded(
                  child: CommonText(
                    "${event.attendees.take(2).map((e) => e.name).join(', ')} +${event.attendees.length - 2}",
                    fontSize: 13,
                    color: context.appColors.textSecondary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),


          ],
        ),
      ),
    );
  }

  Widget _buildAttendeeStack(BuildContext context, List<String> photos) {
    return SizedBox(
      width: 70.w,
      height: 28.h,
      child: Stack(
        children: List.generate(photos.length, (index) {
          return Positioned(
            left: index * 18.0,
            child: Container(
              width: 28.r,
              height: 28.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.appColors.black, width: 1.5.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: CommonImage(src: photos[index], fit: BoxFit.cover),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMapPlaceholder(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: CommonImage(
        src: 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800', // Using a placeholder travel/map-like image
        height: 180.h,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, EventModel event) {
    final controller = Get.find<EventsController>();

    if (event.isMyEvent) {
      return _buildGradientButton(
        context,
        icon: Icons.near_me_outlined,
        text: AppString.directions,
      );
    }

    if (event.isJoined == true) {
      return Row(
        children: [
          Expanded(
            child: _buildBorderedButton(
              context,
              icon: Icons.near_me_outlined,
              text: AppString.directions,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildBorderedButton(
              context,
              icon: Icons.exit_to_app,
              text: "Leave Event",
              onTap: () {
                controller.leaveEvent(event.id);
                Get.back();
              },
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildBorderedButton(
            context,
            icon: Icons.near_me_outlined,
            text: AppString.directions,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildGradientButton(
            context,
            text: AppString.joinEvent,
            onTap: () {
              controller.joinEvent(event.id);
              Get.back();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGradientButton(
    BuildContext context, {
    IconData? icon,
    required String text,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.r),
          gradient: LinearGradient(
            colors: [
              context.appColors.buttonGradientStart,
              context.appColors.buttonGradientEnd,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: context.appColors.white, size: 20.r),
              SizedBox(width: 8.w),
            ],
            CommonText(
              text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: context.appColors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBorderedButton(
    BuildContext context, {
    required IconData icon,
    required String text,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.1),
            width: 1.r,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: context.appColors.white, size: 20.r),
            SizedBox(width: 8.w),
            CommonText(
              text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: context.appColors.white,
            ),
          ],
        ),
      ),
    );
  }
}
