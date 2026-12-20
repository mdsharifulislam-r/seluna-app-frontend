import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_section_empty.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class RecentlyReviewedPlaces extends StatelessWidget {
  const RecentlyReviewedPlaces({super.key});

  List<Map<String, dynamic>> get _places =>
      Get.find<HomeController>().reviewsData;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _places.isEmpty
          ? const HomeSectionEmpty(
              title: 'Recently reviewed places',
              message: 'No recently reviewed places yet.',
              icon: Icons.rate_review_outlined,
            )
          : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonText(
                "Recently reviewed places",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Recently reviewed places',
                    'type': 'reviews',
                  },
                ),
                child: CommonText(
                  "See all",
                  color: context.appColors.buttonGradientStart, // Gold/Brown accent
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Vertical stack list of reviewed cards
          Column(
            children: List.generate(_places.length, (index) {
              final item = _places[index];
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: context.appColors.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: context.appColors.border,
                    width: 1.r,
                  ),
                ),
                child: Row(
                  children: [
                    // Place Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.network(
                        '${item['image'] ?? ''}',
                        width: 56.r,
                        height: 56.r,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 56.r,
                          height: 56.r,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // Reviewed Place info column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CommonText(
                                '${item['title'] ?? ''}',
                                color: context.appColors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.star_rounded,
                                color: context.appColors.warning, // Gold rating star
                                size: 14.r,
                              ),
                              SizedBox(width: 2.w),
                              CommonText(
                                '${item['rating'] ?? ''}',
                                color: context.appColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          CommonText(
                            "${item['category'] ?? ''} \u00b7 ${item['city'] ?? ''}", // Renders "Category · City"
                            color: context.appColors.textSecondary.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                          SizedBox(height: 2.h),
                          CommonText(
                            '"${item['review'] ?? ''}"',
                            color: context.appColors.textSecondary.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),

                    // Navigation Chevron
                    Icon(
                      Icons.chevron_right_rounded,
                      color: context.appColors.textSubtle,
                      size: 20.r,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
