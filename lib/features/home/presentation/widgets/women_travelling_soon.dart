import 'package:flutter/material.dart';
import 'package:travel_seluna_app/features/home/presentation/widgets/home_section_empty.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/badge/verified_badge.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _WomanItem {
  final String image;
  final String name;
  final String route;
  final bool identityVerified;

  const _WomanItem({
    required this.image,
    required this.name,
    required this.route,
    this.identityVerified = false,
  });
}

class WomenTravellingSoon extends StatelessWidget {
  const WomenTravellingSoon({super.key});

  List<_WomanItem> get _women =>
      Get.find<HomeController>().womenData.map((m) => _WomanItem(image: '${m['image']}', name: '${m['name']}', route: '${m['route']}', identityVerified: m['identity_verified'] == true)).toList();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _women.isEmpty
          ? const HomeSectionEmpty(
              title: 'Women travelling soon',
              message: 'No travellers are heading out soon.',
              icon: Icons.flight_takeoff_rounded,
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
                        Row(
                          children: [
                            Flexible(
                              child: CommonText(
                                item.name,
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.identityVerified) ...[
                              SizedBox(width: 4.w),
                              const VerifiedBadge(size: 16),
                            ],
                          ],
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
