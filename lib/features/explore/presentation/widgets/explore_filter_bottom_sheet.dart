import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/features/explore/presentation/controller/explore_list_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ExploreFilterBottomSheet extends GetView<ExploreListController> {
  const ExploreFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> amenitiesList = [
      AppString.wifi,
      AppString.workSpot,
      AppString.outdoor,
      AppString.seaView,
      AppString.vegan,
      AppString.solo,
      AppString.accessible,
      AppString.petFriendly,
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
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
          // Header
          Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    AppString.filter,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.appColors.white,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CommonText(
                          AppString.narrowResultsBy,
                          fontSize: 12,
                          color: context.appColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.resetFilters(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh,
                              size: 16.r,
                              color: context.appColors.textSecondary,
                            ),
                            SizedBox(width: 4.w),
                            CommonText(
                              AppString.reset,
                              fontSize: 14,
                              color: context.appColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                right: 0,
                top: 0,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(
                    Icons.close,
                    color: context.appColors.textSecondary,
                    size: 24.r,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 32.h),

          // Amenities
          CommonText(
            AppString.amenities,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: context.appColors.textSecondary,
          ),
          SizedBox(height: 16.h),
          Obx(() => Wrap(
                spacing: 8.w,
                runSpacing: 12.h,
                children: amenitiesList.map((amenity) {
                  final isSelected =
                      controller.selectedAmenities.contains(amenity);
                  return GestureDetector(
                    onTap: () => controller.toggleAmenity(amenity),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.appColors.buttonGradientStart
                                .withValues(alpha: 0.1)
                            : context.appColors.transparent,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(
                          color: isSelected
                              ? context.appColors.buttonGradientStart
                              : context.appColors.white.withValues(alpha: 0.1),
                          width: 1.r,
                        ),
                      ),
                      child: CommonText(
                        amenity,
                        fontSize: 14,
                        color: isSelected
                            ? context.appColors.buttonGradientStart
                            : context.appColors.white,
                      ),
                    ),
                  );
                }).toList(),
              )),
          SizedBox(height: 24.h),

          // Price Dropdown
          CommonText(
            AppString.price,
            fontSize: 12,
            color: context.appColors.textSecondary,
          ),
          SizedBox(height: 12.h),
          _buildDropdown(
            context,
            label: AppString.price,
            value: controller.selectedPrice,
            options: ["Any", "€", "€€", "€€€"],
          ),
          SizedBox(height: 24.h),

          // Rating Dropdown
          CommonText(
            AppString.rating,
            fontSize: 12,
            color: context.appColors.textSecondary,
          ),
          SizedBox(height: 12.h),
          _buildDropdown(
            context,
            label: AppString.rating,
            value: controller.selectedRating,
            options: ["Any", "4.0+", "4.5+"],
          ),
          SizedBox(height: 40.h),

          // Show Results Button
          GestureDetector(
            onTap: () => controller.applyFilters(),
            child: Container(
              height: 56.h,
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
              child: CommonText(
                AppString.showResults,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.appColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String label,
    required RxString value,
    required List<String> options,
  }) {
    return GestureDetector(
      onTap: () {
        Get.bottomSheet(
          Container(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            decoration: BoxDecoration(
              color: context.appColors.primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: options
                  .map((opt) => ListTile(
                        title: CommonText(opt,
                            color: context.appColors.white,
                            textAlign: TextAlign.center),
                        onTap: () {
                          value.value = opt;
                          Get.back();
                        },
                      ))
                  .toList(),
            ),
          ),
        );
      },
      child: Container(
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.1),
          ),
          color: context.appColors.white.withValues(alpha: 0.02),
        ),
        child: Row(
          children: [
            Obx(() => RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: context.appColors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: "$label "),
                      TextSpan(
                        text: value.value,
                        style: TextStyle(
                          color: context.appColors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )),
            const Spacer(),
            Icon(
              Icons.keyboard_arrow_down,
              color: context.appColors.textSecondary,
              size: 20.r,
            ),
          ],
        ),
      ),
    );
  }
}
