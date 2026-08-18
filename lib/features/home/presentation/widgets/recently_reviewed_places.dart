import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _ReviewedPlace {
  final String image;
  final String title;
  final double rating;
  final String category;
  final String city;
  final String review;

  const _ReviewedPlace({
    required this.image,
    required this.title,
    required this.rating,
    required this.category,
    required this.city,
    required this.review,
  });
}

class RecentlyReviewedPlaces extends StatelessWidget {
  const RecentlyReviewedPlaces({super.key});

  static const List<_ReviewedPlace> _places = [
    _ReviewedPlace(
      image: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=150',
      title: 'Caf\u00e9 Norden', // Renders "Café Norden"
      rating: 4.9,
      category: 'Caf\u00e9',
      city: 'Copenhagen',
      review: 'Perfect morning latte spot',
    ),
    _ReviewedPlace(
      image: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=150',
      title: 'Maison du Parc',
      rating: 4.8,
      category: 'Hotel',
      city: 'Paris',
      review: 'Quiet garden views',
    ),
    _ReviewedPlace(
      image: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=150',
      title: 'Bambu Indah',
      rating: 4.9,
      category: 'Hotel',
      city: 'Bali',
      review: 'Magical jungle stay',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                    width: 1.r,
                  ),
                ),
                child: Row(
                  children: [
                    // Place Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.network(
                        item.image,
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
                                item.title,
                                color: Colors.white,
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
                                item.rating.toString(),
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          CommonText(
                            "${item.category} \u00b7 ${item.city}", // Renders "Category · City"
                            color: context.appColors.textSecondary.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                          SizedBox(height: 2.h),
                          CommonText(
                            '"${item.review}"',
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
                      color: Colors.white.withValues(alpha: 0.3),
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
