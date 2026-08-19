import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _CategoryItem {
  final IconData icon;
  final String label;

  const _CategoryItem({
    required this.icon,
    required this.label,
  });
}

class ExploreCategories extends StatelessWidget {
  const ExploreCategories({super.key});

  static const List<_CategoryItem> _items = [
    _CategoryItem(
      icon: Icons.local_cafe_outlined,
      label: 'Cafes',
    ),
    _CategoryItem(
      icon: Icons.restaurant_outlined,
      label: 'Restaurants',
    ),
    _CategoryItem(
      icon: Icons.apartment_outlined,
      label: 'Hotels',
    ),
    _CategoryItem(
      icon: Icons.explore_outlined,
      label: 'Destinations',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title
          CommonText(
            "Explore",
            color: context.appColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 12.h),

          // Horizontal Categories List
          SizedBox(
            height: 90.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _items.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _items[index];
                return GestureDetector(
                  onTap: () => Get.toNamed(
                    AppRoutes.exploreList,
                    arguments: item.label,
                  ),
                  child: Container(
                    width: 96.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                        width: 1.r,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          color: context.appColors
                              .buttonGradientStart, // Gold/Brown accent
                          size: 26.r,
                        ),
                        SizedBox(height: 8.h),
                        CommonText(
                          item.label,
                          color: context.appColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
