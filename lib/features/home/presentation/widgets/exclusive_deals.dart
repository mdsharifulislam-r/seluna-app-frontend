import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_section_empty.dart';
import 'package:travel_seluna_app/features/saved/presentation/widgets/save_button.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _DealItem {
  final String image;
  final String discount;
  final String badgeColor;
  final String title;
  final String location;

  const _DealItem({
    required this.image,
    required this.discount,
    required this.badgeColor,
    required this.title,
    required this.location,
  });
}

class ExclusiveDeals extends StatelessWidget {
  const ExclusiveDeals({super.key});

  List<_DealItem> get _deals =>
      Get.find<HomeController>().dealsData.map((m) => _DealItem(image: '${m['image']}', discount: '${m['discount']}', badgeColor: '${m['badgeColor']}', title: '${m['title']}', location: '${m['location']}')).toList();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _deals.isEmpty
          ? const HomeSectionEmpty(
              title: 'Exclusive deals',
              message: 'No exclusive deals available right now.',
              icon: Icons.local_offer_outlined,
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
                "Exclusive deals",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Exclusive deals',
                    'type': 'deals',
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

          // Horizontal deals list
          SizedBox(
            height: 220.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _deals.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _deals[index];
                return Container(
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
                        // Discount Badge (Top Left)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: item.badgeColor == 'info'
                                  ? context.appColors.info
                                  : context.appColors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: CommonText(
                              item.discount,
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        // Bookmark icon button (Top Right)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: SaveButton(type: 'deal', id: item.title, title: item.title, subtitle: item.location, image: item.image),
                        ),

                        // Title and location info (Bottom)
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
                              SizedBox(height: 4.h),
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
                                      item.location,
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
