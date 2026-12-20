import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_section_empty.dart';
import 'package:travel_seluna_app/features/saved/presentation/widgets/save_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _TrendingItem {
  final String image;
  final String title;
  final String country;
  final int travellingSoon;

  const _TrendingItem({
    required this.image,
    required this.title,
    required this.country,
    required this.travellingSoon,
  });
}

class TrendingDestinations extends StatelessWidget {
  const TrendingDestinations({super.key});

  List<_TrendingItem> get _items =>
      Get.find<HomeController>().trendingData.map((m) => _TrendingItem(image: '${m['image']}', title: '${m['title']}', country: '${m['country']}', travellingSoon: (m['count'] as num?)?.toInt() ?? 0)).toList();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _items.isEmpty
          ? const HomeSectionEmpty(
              title: 'Trending destinations',
              message: 'No trending destinations available right now.',
              icon: Icons.trending_up_rounded,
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
                "Trending destinations",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Trending destinations',
                    'type': 'trending',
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

          // Horizontal trending cards list
          SizedBox(
            height: 220.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _items.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _items[index];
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
                          child: SaveButton(type: 'destination', id: item.title, title: item.title, subtitle: item.country, image: item.image),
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
