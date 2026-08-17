import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _BottomNavItem {
  final String svgIcon;
  final String svgActiveIcon;
  final String label;

  const _BottomNavItem({
    required this.svgIcon,
    required this.svgActiveIcon,
    required this.label,
  });
}

class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({super.key});

  static const List<_BottomNavItem> _navItems = [
    _BottomNavItem(
      svgIcon: AppIcons.unselectedHome,
      svgActiveIcon: AppIcons.selectedHome,
      label: 'Home',
    ),
    _BottomNavItem(
      svgIcon: AppIcons.unselectedMatch,
      svgActiveIcon: AppIcons.selectedMatch,
      label: 'Match',
    ),
    _BottomNavItem(
      svgIcon: AppIcons.unselectedTrips,
      svgActiveIcon: AppIcons.selectedTrips,
      label: 'Trips',
    ),
    _BottomNavItem(
      svgIcon: AppIcons.unselectedEvents,
      svgActiveIcon: AppIcons.selectedEvents,
      label: 'Events',
    ),
    _BottomNavItem(
      svgIcon: AppIcons.unselectedMessages,
      svgActiveIcon: AppIcons.selectedMessages,
      label: 'Messages',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<MainBottomNavController>();
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        top: 8.h,
        bottom: bottomPadding > 0 ? bottomPadding : 12.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0C0B), // Premium dark background matching mockup
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1.r,
          ),
        ),
      ),
      child: Obx(() {
        final selectedIndex = controller.currentIndex.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_navItems.length, (index) {
            final item = _navItems[index];
            final isSelected = index == selectedIndex;

            return Expanded(
              child: GestureDetector(
                onTap: () => controller.changeTab(index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Circular highlight background around the active icon
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? const Color(0xFFAC7E5D).withValues(alpha: 0.15)
                            : Colors.transparent,
                      ),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(
                        isSelected ? item.svgActiveIcon : item.svgIcon,
                        width: 24.r,
                        height: 24.r,
                        colorFilter: ColorFilter.mode(
                          isSelected
                              ? const Color(0xFFAC7E5D)
                              : context.appColors.textSecondary.withValues(alpha: 0.6),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Label below the icon
                    CommonText(
                      item.label,
                      color: isSelected
                          ? const Color(0xFFAC7E5D)
                          : context.appColors.textSecondary.withValues(alpha: 0.6),
                      fontSize: 11.sp,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}
