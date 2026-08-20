import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EventsMainTabs extends GetView<EventsController> {
  const EventsMainTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = [AppString.discover, AppString.going, AppString.myEvents];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Obx(() => Row(
              children: List.generate(tabs.length, (index) {
                final isSelected = controller.selectedMainTab.value == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.changeMainTab(index),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.appColors.white.withValues(alpha: 0.06)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: CommonText(
                        tabs[index],
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? context.appColors.white
                            : context.appColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }),
            )),
      ),
    );
  }
}
