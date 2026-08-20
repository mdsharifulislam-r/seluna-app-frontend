import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EventsCategoryFilters extends GetView<EventsController> {
  const EventsCategoryFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      AppString.allLabel,
      AppString.coffeeLabel,
      AppString.brunchLabel,
      AppString.dinnerLabel,
      AppString.beachLabel,
      AppString.nightlifeLabel,
      AppString.wellnessLabel,
    ];
    return SizedBox(
      height: 64.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Obx(() {
            final isSelected = controller.selectedCategory.value == category;
            return GestureDetector(
              onTap: () => controller.changeCategory(category),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.appColors.buttonGradientStart.withValues(alpha: 0.4)
                      : context.appColors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected
                        ? context.appColors.buttonGradientStart.withValues(alpha: 0.5)
                        : context.appColors.white.withValues(alpha: 0.08),
                    width: 1.r,
                  ),
                ),
                child: CommonText(
                  category,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? context.appColors.white : context.appColors.textSecondary,
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
