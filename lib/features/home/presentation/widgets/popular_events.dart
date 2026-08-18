import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class _EventItem {
  final String image;
  final String date;
  final String title;
  final String location;
  final int goingCount;

  const _EventItem({
    required this.image,
    required this.date,
    required this.title,
    required this.location,
    required this.goingCount,
  });
}

class PopularEvents extends StatelessWidget {
  const PopularEvents({super.key});

  static const List<_EventItem> _events = [
    _EventItem(
      image: 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=500',
      date: 'Aug 10',
      title: 'Sunset Yoga',
      location: 'Santorini',
      goingCount: 8,
    ),
    _EventItem(
      image: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=500',
      date: 'Aug 10',
      title: 'Wine & Paint',
      location: 'Paris',
      goingCount: 8,
    ),
  ];

  Widget _buildAttendeeAvatars(int count) {
    final avatarUrls = [
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100',
      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100',
    ];
    final shownCount = avatarUrls.length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 44.w,
          height: 20.h,
          child: Stack(
            children: List.generate(shownCount, (index) {
              return Positioned(
                left: index * 10.w,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1.r),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      avatarUrls[index],
                      width: 18.r,
                      height: 18.r,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 18.r,
                        height: 18.r,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(width: 4.w),
        CommonText(
          "$count going",
          color: Colors.white.withValues(alpha: 0.8),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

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
                "Popular events",
                color: context.appColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              GestureDetector(
                onTap: () => Get.toNamed(
                  AppRoutes.seeAll,
                  arguments: {
                    'title': 'Popular events',
                    'type': 'events',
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

          // Horizontal events cards list
          SizedBox(
            height: 170.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _events.length,
              separatorBuilder: (context, index) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final item = _events[index];
                return Container(
                  width: 250.w,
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
                        // Date Badge (Top Left)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: CommonText(
                              item.date,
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

                        // Event info and avatars row (Bottom)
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        color: Colors.white.withValues(alpha: 0.6),
                                        size: 12.r,
                                      ),
                                      SizedBox(width: 4.w),
                                      CommonText(
                                        item.location,
                                        color: Colors.white.withValues(alpha: 0.6),
                                        fontSize: 11,
                                      ),
                                    ],
                                  ),
                                  _buildAttendeeAvatars(item.goingCount),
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
