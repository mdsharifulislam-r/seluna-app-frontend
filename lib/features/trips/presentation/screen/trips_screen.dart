import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/tab_bar/common_tab_bar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/trips_controller.dart';
import 'package:travel_seluna_app/features/trips/presentation/widgets/trip_hero_card.dart';
import 'package:travel_seluna_app/features/trips/presentation/widgets/trip_match_card.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class TripsScreen extends GetView<TripsController> {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      showAppBar: false,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Premium Header (Title + Subtitle + Add Button)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        'Trips',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.white,
                      ),
                      SizedBox(height: 4.h),
                      CommonText(
                        'Plan, discover, connect',
                        fontSize: 14,
                        color: context.appColors.textSecondary,
                      ),
                    ],
                  ),
                  // Add Trip Button (Gold Gradient Circle)
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.createTrip),
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            context.appColors.buttonGradientStart,
                            context.appColors.buttonGradientEnd,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: context.appColors.buttonGradientStart.withValues(alpha: 0.2),
                            blurRadius: 8.r,
                            spreadRadius: 1.r,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.add,
                        color: context.appColors.white,
                        size: 24.r,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Tab Bar Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
              child: Obx(() {
                return CommonTabBar(
                  tabs: const ['My Trips', 'Discover', 'Trip matches'],
                  selectedIndex: controller.selectedIndex.value,
                  onTabChanged: (index) => controller.changeTab(index),
                  height: 44.h,
                  borderRadius: 24.0,
                  backgroundColor: context.appColors.white.withValues(alpha: 0.02),
                  indicatorColor: context.appColors.white.withValues(alpha: 0.06),
                  activeTextColor: context.appColors.white,
                  inactiveTextColor: context.appColors.textSecondary,
                );
              }),
            ),
            SizedBox(height: 12.h),

            // 3. Tab Contents Layout
            Expanded(
              child: Obx(() {
                final index = controller.selectedIndex.value;
                if (index == 0) {
                  return _buildTripsList(context, controller.myTrips, isMyTrip: true);
                } else if (index == 1) {
                  return _buildTripsList(context, controller.discoverTrips, isMyTrip: false);
                } else {
                  return _buildTripMatchesList(context, controller.tripMatches);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- Big Hero Image Card List builder (My Trips & Discover tabs) ---
  Widget _buildTripsList(BuildContext context, List<Map<String, dynamic>> trips, {required bool isMyTrip}) {
    if (trips.isEmpty) {
      return Center(
        child: CommonText(
          'No trips planned yet.',
          color: context.appColors.textSecondary,
          fontSize: 14,
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      physics: const BouncingScrollPhysics(),
      itemCount: trips.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final trip = trips[index];
        return GestureDetector(
          onTap: () => controller.viewTripDetails(trip, isMyTrip),
          child: TripHeroCard(
            title: (trip['title'] as String?) ?? '',
            location: (trip['location'] as String?) ?? '',
            dates: (trip['dates'] as String?) ?? '',
            overlap: (trip['overlap'] as String?) ?? '',
            image: (trip['image'] as String?) ?? '',
            status: (trip['status'] as String?) ?? '',
          ),
        );
      },
    );
  }

  // --- Trip Matches card list builder (Trip matches tab) ---
  Widget _buildTripMatchesList(BuildContext context, List<Map<String, dynamic>> matches) {
    if (matches.isEmpty) {
      return Center(
        child: CommonText(
          'No matches found for this trip.',
          color: context.appColors.textSecondary,
          fontSize: 14,
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      physics: const BouncingScrollPhysics(),
      itemCount: matches.length,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final match = matches[index];
        return TripMatchCard(
          name: (match['name'] as String?) ?? '',
          location: (match['location'] as String?) ?? '',
          dates: (match['dates'] as String?) ?? '',
          image: (match['image'] as String?) ?? '',
          percentage: (match['percentage'] as int?) ?? 0,
        );
      },
    );
  }
}
