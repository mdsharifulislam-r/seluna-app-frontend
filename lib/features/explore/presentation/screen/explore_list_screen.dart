import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/services/location/location_service.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/features/explore/presentation/controller/explore_list_controller.dart';
import 'package:travel_seluna_app/features/explore/presentation/widgets/explore_filter_bottom_sheet.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ExploreListScreen extends StatefulWidget {
  const ExploreListScreen({super.key});

  @override
  State<ExploreListScreen> createState() => _ExploreListScreenState();
}

class _ExploreListScreenState extends State<ExploreListScreen>
    with WidgetsBindingObserver {
  final ExploreListController controller = Get.find<ExploreListController>();
  final String categoryName = Get.arguments as String? ?? 'Explore';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load on every visit, so the current position is used each time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.initCategory(categoryName);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the settings app: try again without opening a dialog.
    if (state == AppLifecycleState.resumed &&
        controller.locationIssue.value != null) {
      controller.loadPlaces(askPermission: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      showAppBar: true,
      title: categoryName,
      showBack: true,
      child: Column(
        children: [
          _buildHeader(context, categoryName),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.places.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.places.isEmpty) {
                return _buildEmptyState(context);
              }
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                itemCount: controller.places.length,
                itemBuilder: (context, index) {
                  return _PlaceCard(place: controller.places[index]);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// "Cafes" -> "cafe", "Restaurants" -> "restaurant", "Hotels" -> "hotel".
  static String _singular(String category) {
    final c = category.trim().toLowerCase();
    if (c.endsWith('ies')) return '${c.substring(0, c.length - 3)}y';
    if (c.endsWith('s')) return c.substring(0, c.length - 1);
    return c.isEmpty ? 'place' : c;
  }

  /// What to say, and offer, when there is nothing to list.
  Widget _buildEmptyState(BuildContext context) {
    final noun = _singular(categoryName);
    final plural = categoryName.toLowerCase();
    final issue = controller.locationIssue.value;

    if (issue == LocationIssue.denied || issue == LocationIssue.deniedForever) {
      return _Message(
        icon: Icons.location_off_outlined,
        title: 'Enable your location',
        body: 'Allow location access to see $plural near you.',
        action: 'Go to app settings',
        onAction: controller.openSettings,
        secondAction:
            issue == LocationIssue.denied ? 'Allow location' : null,
        onSecondAction: controller.loadPlaces,
      );
    }
    if (issue == LocationIssue.serviceOff) {
      return _Message(
        icon: Icons.location_disabled_outlined,
        title: 'Location is turned off',
        body: "Turn on your phone's location to see $plural near you.",
        action: 'Open location settings',
        onAction: controller.openSettings,
        secondAction: 'Try again',
        onSecondAction: controller.loadPlaces,
      );
    }
    if (issue == LocationIssue.unavailable) {
      return _Message(
        icon: Icons.location_searching,
        title: 'Location not found',
        body: 'We could not read your position. Please try again.',
        action: 'Try again',
        onAction: controller.loadPlaces,
      );
    }
    if (controller.identityRequired.value) {
      return _Message(
        icon: Icons.verified_user_outlined,
        title: 'Verify your identity',
        body: 'Verify your identity to see $plural near you.',
        action: 'Verify now',
        onAction: () => Get.toNamed(AppRoutes.verifyIdentity),
      );
    }
    if (controller.loadFailed.value) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load $plural',
        body: 'Please check your connection and try again.',
        action: 'Retry',
        onAction: controller.loadPlaces,
      );
    }
    return _Message(
      icon: Icons.search_off_rounded,
      title: 'No $noun available',
      body: "Let's try another location, or change the filters.",
      action: 'Retry',
      onAction: controller.loadPlaces,
    );
  }

  Widget _buildHeader(BuildContext context, String categoryName) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Obx(() => CommonText(
                "${controller.places.length} ${categoryName.toLowerCase()}",
                fontSize: 14,
                color: context.appColors.textSecondary,
              )),
          const Spacer(),
          _buildFilterChips(context),
          SizedBox(width: 8.w),
          _buildFilterIconButton(context),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return Container(
      height: 40.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Obx(() => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FilterChip(
                label: "Nearest",
                isSelected:
                    controller.currentFilter.value == ExploreFilter.nearest,
                onTap: () => controller.setFilter(ExploreFilter.nearest),
              ),
              _FilterChip(
                label: "Top rated",
                isSelected:
                    controller.currentFilter.value == ExploreFilter.topRated,
                onTap: () => controller.setFilter(ExploreFilter.topRated),
              ),
            ],
          )),
    );
  }

  Widget _buildFilterIconButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.bottomSheet(
          const ExploreFilterBottomSheet(),
          isScrollControlled: true,
        );
      },
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          shape: BoxShape.circle,
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.06),
            width: 1.r,
          ),
        ),
        child: Icon(
          Icons.tune,
          color: context.appColors.white,
          size: 20,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.secondAction,
    this.onSecondAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;
  final String? secondAction;
  final VoidCallback? onSecondAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48.r, color: context.appColors.textSubtle),
            SizedBox(height: 12.h),
            CommonText(
              title,
              color: context.appColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            SizedBox(height: 6.h),
            CommonText(
              body,
              color: context.appColors.textSecondary,
              fontSize: 13,
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            SizedBox(height: 16.h),
            CommonButton(
              buttonWidth: 240.w,
              titleText: action,
              onTap: onAction,
            ),
            if (secondAction != null) ...[
              SizedBox(height: 8.h),
              TextButton(
                onPressed: onSecondAction,
                child: Text(secondAction!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? context.appColors.buttonGradientEnd.withValues(alpha: 0.8)
              : context.appColors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: CommonText(
          label,
          fontSize: 12,
          color: isSelected ? context.appColors.onImage : context.appColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final PlaceModel place;

  const _PlaceCard({required this.place});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.exploreDetails,
        arguments: place,
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
      height: 200.h,
      child: Stack(
        children: [
          // Background Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: CommonImage(
              src: place.imageUrl,
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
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
          // Content
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Price Badge
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: context.appColors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: context.appColors.white.withValues(alpha: 0.2),
                          width: 1.r,
                        ),
                      ),
                      child: CommonText(
                        place.price,
                        color: context.appColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Bookmark Button
                    GestureDetector(
                      onTap: () => Get.find<ExploreListController>()
                          .toggleBookmark(place.id),
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: context.appColors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Obx(() => Icon(
                              Get.find<SavedController>().isSaved('place', place.id)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: context.appColors.white,
                              size: 20,
                            )),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                CommonText(
                  place.name,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.appColors.white,
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: context.appColors.textSecondary,
                      size: 14,
                    ),
                    SizedBox(width: 4.w),
                    CommonText(
                      place.location,
                      fontSize: 12,
                      color: context.appColors.textSecondary,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: context.appColors.warning,
                      size: 14,
                    ),
                    SizedBox(width: 4.w),
                    CommonText(
                      place.rating.toString(),
                      fontSize: 12,
                      color: context.appColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    )
    );
  }
}
