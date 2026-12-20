import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/match/presentation/controller/match_controller.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/trips_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class TripDetailsScreen extends GetView<TripsController> {
  const TripDetailsScreen({super.key});

  // Type-safe helper methods for dynamic Map lookups
  String _getString(
    Map<String, dynamic> item,
    String key, {
    String defaultValue = '',
  }) {
    return (item[key] as String?) ?? defaultValue;
  }

  int _getInt(Map<String, dynamic> item, String key, {int defaultValue = 0}) {
    return (item[key] as int?) ?? defaultValue;
  }

  double _getDouble(
    Map<String, dynamic> item,
    String key, {
    double defaultValue = 0.0,
  }) {
    return (item[key] as double?) ?? defaultValue;
  }

  List<String> _getStringList(Map<String, dynamic> item, String key) {
    final list = item[key] as List<dynamic>?;
    if (list == null) return [];
    return list.map((e) => e.toString()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final trip = controller.selectedTrip;
      if (trip.isEmpty) {
        return Scaffold(
          body: MainBackground(
            showAppBar: true,
            title: AppString.tripDetails,
            showBack: true,
            child: const Center(child: CommonText('No trip selected.')),
          ),
        );
      }

      final String title = _getString(trip, 'title');
      final String location = _getString(trip, 'location');
      final String dates = _getString(trip, 'dates');
      final String image = _getString(trip, 'image');
      final String status = _getString(trip, 'status');
      final String description = _getString(trip, 'description');
      final String travelStyle = _getString(trip, 'travelStyle');
      final String privacy = _getString(trip, 'privacy');
      final List<String> lookingFor = _getStringList(trip, 'lookingFor');
      final int durationDays = _getInt(trip, 'durationDays');
      final double lat = _getDouble(trip, 'latitude');
      final double lng = _getDouble(trip, 'longitude');
      final bool isMyTrip = trip['isMyTrip'] == true;
      final String ownerName = _getString(trip, 'ownerName');
      final String ownerAvatar = _getString(trip, 'ownerAvatar');
      final String ownerRelation = _getString(trip, 'ownerRelation');

      final isActive = status == 'Active Now';

      return Scaffold(
        bottomNavigationBar: _buildBottomActions(
          context,
          lat,
          lng,
          isMyTrip,
          title,
          description,
          dates,
        ),
        body: MainBackground(
          showAppBar: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Hero Photo Header Stack
                Stack(
                  children: [
                    Builder(
                      builder: (context) {
                        final bool isNetwork = image.startsWith('http');
                        return isNetwork
                            ? Image.network(
                                image,
                                height: 280.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildErrorImage(),
                              )
                            : Image.file(
                                File(image),
                                height: 280.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildErrorImage(),
                              );
                      },
                    ),
                    // Dark Gradient Bottom Overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              context.appColors.transparent,
                              context.appColors.black.withValues(alpha: 0.85),
                            ],
                            stops: const [0.6, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Back & More Options Header Bar
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 12.h,
                      left: 16.w,
                      right: 16.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: context.appColors.black.withValues(
                                  alpha: 0.4,
                                ),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.arrow_back,
                                color: context.appColors.white,
                                size: 20.r,
                              ),
                            ),
                          ),
                          // Show menu dropdown only if it is my trip
                          if (isMyTrip)
                            GestureDetector(
                              onTap: () => _showTripMenu(
                                context,
                                title,
                                description,
                                dates,
                              ),
                              child: Container(
                                width: 40.r,
                                height: 40.r,
                                decoration: BoxDecoration(
                                  color: context.appColors.black.withValues(
                                    alpha: 0.4,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.more_vert,
                                  color: context.appColors.white,
                                  size: 20.r,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Active/Upcoming Status Badge
                    Positioned(
                      bottom: 20.h,
                      right: 20.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF0F3D30).withValues(alpha: 0.8)
                              : context.appColors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isActive
                                ? const Color(0xFF6E9E77).withValues(alpha: 0.3)
                                : context.appColors.white.withValues(
                                    alpha: 0.1,
                                  ),
                            width: 1.r,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isActive) ...[
                              Icon(
                                Icons.circle,
                                color: const Color(0xFF6E9E77),
                                size: 8.r,
                              ),
                              SizedBox(width: 6.w),
                            ],
                            CommonText(
                              status,
                              color: isActive
                                  ? const Color(0xFF6E9E77)
                                  : context.appColors.white.withValues(
                                      alpha: 0.9,
                                    ),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Info details panel
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 20.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Trip Title
                      CommonText(
                        title,
                        color: context.appColors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                      SizedBox(height: 12.h),

                      // Location detail
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: context.appColors.textSecondary,
                            size: 16.r,
                          ),
                          SizedBox(width: 8.w),
                          CommonText(
                            location,
                            color: context.appColors.textSecondary,
                            fontSize: 14,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),

                      // Dates detail
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: context.appColors.textSecondary,
                            size: 16.r,
                          ),
                          SizedBox(width: 8.w),
                          CommonText(
                            '$dates · $durationDays days',
                            color: context.appColors.textSecondary,
                            fontSize: 14,
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),

                      // Badge Capsules
                      Row(
                        children: [
                          if (travelStyle.isNotEmpty) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.white.withValues(
                                  alpha: 0.05,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: context.appColors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  width: 1.r,
                                ),
                              ),
                              child: CommonText(
                                travelStyle,
                                color: context.appColors.buttonGradientStart,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 8.w),
                          ],
                          if (privacy.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.white.withValues(
                                  alpha: 0.05,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: context.appColors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  width: 1.r,
                                ),
                              ),
                              child: CommonText(
                                privacy,
                                color: context.appColors.buttonGradientStart,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Description Bio Paragraph
                      CommonText(
                        description,
                        color: context.appColors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        height: 1.5,
                      ),
                      SizedBox(height: 24.h),

                      // Looking For Section
                      if (lookingFor.isNotEmpty) ...[
                        CommonText(
                          'LOOKING FOR',
                          color: context.appColors.textSecondary.withValues(
                            alpha: 0.6,
                          ),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(height: 10.h),
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: lookingFor.map((tag) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.white.withValues(
                                  alpha: 0.03,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: context.appColors.white.withValues(
                                    alpha: 0.06,
                                  ),
                                  width: 1.r,
                                ),
                              ),
                              child: CommonText(
                                tag,
                                color: context.appColors.white.withValues(
                                  alpha: 0.85,
                                ),
                                fontSize: 12,
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // Planned By section (only for other people's trips)
                      if (!isMyTrip && ownerName.isNotEmpty) ...[
                        _buildPlannedBySection(
                          context,
                          ownerName: ownerName,
                          ownerAvatar: ownerAvatar,
                          ownerRelation: ownerRelation,
                        ),
                        SizedBox(height: 24.h),
                      ],

                      // Destination Interactive Map Section
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: context.appColors.buttonGradientStart,
                            size: 18.r,
                          ),
                          SizedBox(width: 6.w),
                          CommonText(
                            'Destination map',
                            color: context.appColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      // Google Maps Box
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          height: 180.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.appColors.white.withValues(
                                alpha: 0.08,
                              ),
                              width: 1.r,
                            ),
                          ),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(lat, lng),
                              zoom: 12,
                            ),
                            markers: {
                              Marker(
                                markerId: const MarkerId('destination'),
                                position: LatLng(lat, lng),
                                infoWindow: InfoWindow(title: title),
                              ),
                            },
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: context.appColors.textSecondary.withValues(
                              alpha: 0.6,
                            ),
                            size: 13.r,
                          ),
                          SizedBox(width: 4.w),
                          CommonText(
                            location,
                            color: context.appColors.textSecondary.withValues(
                              alpha: 0.7,
                            ),
                            fontSize: 12,
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildErrorImage() {
    return Builder(
      builder: (context) {
        return Container(
          height: 280.h,
          color: context.appColors.surfaceSecondary,
          child: Icon(
            Icons.image_not_supported_outlined,
            color: context.appColors.textSecondary.withValues(alpha: 0.4),
            size: 48.r,
          ),
        );
      },
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    double lat,
    double lng,
    bool isMyTrip,
    String title,
    String desc,
    String dates,
  ) {
    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: 24.h + MediaQuery.of(context).padding.bottom,
        top: 14.h,
      ),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor,
        border: Border(
          top: BorderSide(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
      ),
      child: Row(
        children: [
          // Directions Button
          Expanded(
            child: CommonButton(
              titleText: AppString.directions,
              onTap: () => _launchDirections(lat, lng),
            ),
          ),
          if (isMyTrip) ...[
            SizedBox(width: 12.w),
            // Edit Button (shown only for my trips)
            Expanded(
              child: GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.editTrip),
                child: Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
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
                  child: CommonText(
                    'Edit trip',
                    color: context.appColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlannedBySection(
    BuildContext context, {
    required String ownerName,
    required String ownerAvatar,
    required String ownerRelation,
  }) {
    return GestureDetector(
      onTap: () {
        // Navigate to match details screen with owner profile
        final matchController = Get.find<MatchController>();
        matchController.viewProfileDetails({
          'name': ownerName,
          'image': ownerAvatar,
          'age': 28,
          'location': 'Traveler',
          'matchPercentage': 85,
          'bio': 'Fellow traveler who loves exploring new destinations.',
          'interests': ['Travel', 'Culture', 'Adventure'],
          'trips': [
            {'location': 'Multiple destinations', 'dates': 'Various dates'},
          ],
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.06),
            width: 1.r,
          ),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Image.network(
                ownerAvatar,
                width: 48.r,
                height: 48.r,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 48.r,
                  height: 48.r,
                  color: context.appColors.white.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.person,
                    color: context.appColors.textSecondary,
                    size: 24.r,
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    'Planned by',
                    color: context.appColors.textSecondary.withValues(
                      alpha: 0.5,
                    ),
                    fontSize: 12,
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    ownerName,
                    color: context.appColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 2.h),
                  CommonText(
                    ownerRelation,
                    color: context.appColors.buttonGradientStart,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.person_outline_rounded,
              color: context.appColors.textSecondary.withValues(alpha: 0.4),
              size: 22.r,
            ),
          ],
        ),
      ),
    );
  }

  void _launchDirections(double lat, double lng) async {
    final googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl));
    }
  }

  void _showTripMenu(
    BuildContext context,
    String title,
    String desc,
    String dates,
  ) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () {
                Get.back(); // close sheets menu
                Get.toNamed(AppRoutes.editTrip);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: context.appColors.white,
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      'Edit Trip Details',
                      color: context.appColors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: context.appColors.white.withValues(alpha: 0.1)),
            GestureDetector(
              onTap: () {
                Get.back(); // close sheet
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.close_rounded,
                      color: context.appColors.white.withValues(alpha: 0.6),
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      AppString.cancel,
                      color: context.appColors.textSecondary,
                      fontSize: 15,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBottomSheet(
    BuildContext context,
    String title,
    String desc,
    String dates,
  ) {
    final titleController = TextEditingController(text: title);
    final descController = TextEditingController(text: desc);
    final datesController = TextEditingController(text: dates);

    Get.bottomSheet(
      Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: context.appColors.primaryColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonText(
                      'Edit Trip Details',
                      color: context.appColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: context.appColors.white),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // Edit Title
                CommonTextField(
                  label: 'Trip Title',
                  hint: 'Enter trip title',
                  controller: titleController,
                  borderRadius: 12.0,
                  fillColor: context.appColors.white.withValues(alpha: 0.03),
                  borderColor: context.appColors.white.withValues(alpha: 0.06),
                  focusBorderColor: context.appColors.buttonGradientStart,
                  textStyle: TextStyle(
                    color: context.appColors.white,
                    fontSize: 13,
                  ),
                  labelStyle: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 16.h),

                // Edit Dates
                CommonTextField(
                  label: 'Travel Dates',
                  hint: 'Enter dates (e.g. Aug 10 – 17, 2026)',
                  controller: datesController,
                  borderRadius: 12.0,
                  fillColor: context.appColors.white.withValues(alpha: 0.03),
                  borderColor: context.appColors.white.withValues(alpha: 0.06),
                  focusBorderColor: context.appColors.buttonGradientStart,
                  textStyle: TextStyle(
                    color: context.appColors.white,
                    fontSize: 13,
                  ),
                  labelStyle: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 16.h),

                // Edit Description
                CommonTextField(
                  label: 'Description',
                  hint: 'Enter trip description...',
                  controller: descController,
                  maxLines: 4,
                  borderRadius: 12.0,
                  fillColor: context.appColors.white.withValues(alpha: 0.03),
                  borderColor: context.appColors.white.withValues(alpha: 0.06),
                  focusBorderColor: context.appColors.buttonGradientStart,
                  textStyle: TextStyle(
                    color: context.appColors.white,
                    fontSize: 13,
                  ),
                  labelStyle: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 24.h),

                // Save button
                GestureDetector(
                  onTap: () {
                    final newTitle = titleController.text.trim();
                    final newDesc = descController.text.trim();
                    final newDates = datesController.text.trim();

                    if (newTitle.isNotEmpty) {
                      controller.updateTrip(title, newTitle, newDesc, newDates);
                      Get.back(); // close sheets form
                      Get.snackbar(
                        'Success',
                        'Trip details updated successfully.',
                        backgroundColor: context.appColors.black.withValues(
                          alpha: 0.8,
                        ),
                        colorText: context.appColors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                  child: Container(
                    height: 48.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.r),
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
                    child: CommonText(
                      'Save Changes',
                      color: context.appColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
