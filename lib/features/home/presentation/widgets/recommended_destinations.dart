import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _DestinationItem {
  final String image;
  final String title;
  final String country;
  final int travellingSoon;

  const _DestinationItem({
    required this.image,
    required this.title,
    required this.country,
    required this.travellingSoon,
  });
}

class RecommendedDestinations extends StatelessWidget {
  const RecommendedDestinations({super.key});

  static const List<_DestinationItem> _destinations = [
    _DestinationItem(
      image: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500',
      title: 'Paris',
      country: 'France',
      travellingSoon: 13,
    ),
    _DestinationItem(
      image: 'https://images.unsplash.com/photo-1527668752968-14dc70a27c95?w=500',
      title: 'Lucerne',
      country: 'Switzerland',
      travellingSoon: 13,
    ),
    _DestinationItem(
      image: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=500',
      title: 'Lisbon',
      country: 'Portugal',
      travellingSoon: 13,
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
                "Recommended for you",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Recommended for you',
                    'type': 'recommended',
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

          // Horizontal destinations cards list
          SizedBox(
            height: 220.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _destinations.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _destinations[index];
                return GestureDetector(
                  onTap: () {
                    Get.find<HomeController>().loadDestinationDetails(item.title);
                  },
                  child: Container(
                    width: 154.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      image: DecorationImage(
                        image: NetworkImage(item.image),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Stack(
                      children: [
                        // Bookmark icon button (Top Right)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 32.r,
                            height: 32.r,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.4),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                                width: 1.r,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.bookmark_border_rounded,
                              color: Colors.white,
                              size: 16.r,
                            ),
                          ),
                        ),

                        // Title, location, and traveling count details (Bottom)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonText(
                                item.title,
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              SizedBox(height: 2.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.white.withValues(alpha: 0.6),
                                    size: 12.r,
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: CommonText(
                                      item.country,
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              CommonText(
                                "${item.travellingSoon} travelling soon",
                                color: context.appColors.buttonGradientStart, // Gold highlight count
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
