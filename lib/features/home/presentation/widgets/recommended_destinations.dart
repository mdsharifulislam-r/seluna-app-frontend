import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_section_empty.dart';
import 'package:travel_seluna_app/features/saved/presentation/widgets/save_button.dart';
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

  List<_DestinationItem> get _destinations =>
      Get.find<HomeController>().recommendedData.map((m) => _DestinationItem(image: '${m['image']}', title: '${m['title']}', country: '${m['country']}', travellingSoon: (m['count'] as num?)?.toInt() ?? 0)).toList();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _destinations.isEmpty
          ? const HomeSectionEmpty(
              title: 'Recommended for you',
              message: 'No recommended destinations available right now. Check back soon.',
              icon: Icons.explore_outlined,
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
