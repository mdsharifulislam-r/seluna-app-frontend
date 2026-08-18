import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _WomanItem {
  final String image;
  final String name;
  final String route;

  const _WomanItem({
    required this.image,
    required this.name,
    required this.route,
  });
}

class WomenTravellingSoon extends StatelessWidget {
  const WomenTravellingSoon({super.key});

  static const List<_WomanItem> _women = [
    _WomanItem(
      image: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300',
      name: 'Isabella',
      route: 'Berlin \u2192 Paris', // Renders "Berlin → Paris"
    ),
    _WomanItem(
      image: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=300',
      name: 'Maya',
      route: 'London \u2192 Bali', // Renders "London → Bali"
    ),
    _WomanItem(
      image: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=300',
      name: 'Hana',
      route: 'Seoul \u2192 Tokyo', // Renders "Seoul → Tokyo"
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
                "Women travelling soon",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Women travelling soon',
                    'type': 'women',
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

          // Horizontal profiles list
          SizedBox(
            height: 160.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _women.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _women[index];
                return Container(
                  width: 110.w,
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
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                    padding: EdgeInsets.all(10.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CommonText(
                          item.name,
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: Colors.white.withValues(alpha: 0.6),
                              size: 11.r,
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: CommonText(
                                item.route,
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 10,
                                maxLines: 1,
                              ),
                            ),
                          ],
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
