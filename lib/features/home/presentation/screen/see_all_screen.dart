import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class SeeAllScreen extends GetView<HomeController> {
  const SeeAllScreen({super.key});

  // Type-safe helper methods for dynamic Map lookups
  String _getString(Map<String, dynamic> item, String key, {String defaultValue = ''}) {
    return (item[key] as String?) ?? defaultValue;
  }

  int _getInt(Map<String, dynamic> item, String key, {int defaultValue = 0}) {
    return (item[key] as int?) ?? defaultValue;
  }

  double _getDouble(Map<String, dynamic> item, String key, {double defaultValue = 0.0}) {
    return (item[key] as double?) ?? defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    final String title = (Get.arguments?['title'] as String?) ?? 'See All';
    final String type = (Get.arguments?['type'] as String?) ?? '';

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: title,
        showBack: true,
        child: Obx(() => _buildBody(context, type)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, String type) {
    switch (type) {
      case 'recommended':
      case 'trending':
        return _buildDestinationsGrid(context, type);
      case 'events':
        return _buildEventsList(context);
      case 'women':
        return _buildWomenGrid(context);
      case 'deals':
        return _buildDealsGrid(context);
      case 'reviews':
        return _buildReviewsList(context);
      default:
        return const Center(child: CommonText('No items found.'));
    }
  }

  // --- 1. Destinations Grid (Recommended & Trending) ---
  Widget _buildDestinationsGrid(BuildContext context, String type) {
    final list = controller.getDataByType(type);
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.7,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return GestureDetector(
          onTap: () {
            controller.loadDestinationDetails(_getString(item, 'title'));
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              image: DecorationImage(
                image: NetworkImage(_getString(item, 'image')),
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
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        _getString(item, 'title'),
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
                            size: 12.r,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: CommonText(
                              _getString(item, 'country'),
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      CommonText(
                        "${_getInt(item, 'count')} travelling soon",
                        color: context.appColors.buttonGradientStart,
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
    );
  }

  // --- 2. Events List ---
  Widget _buildEventsList(BuildContext context) {
    final list = controller.getDataByType('events');
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: list.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final item = list[index];
        return Container(
          height: 180.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            image: DecorationImage(
              image: NetworkImage(_getString(item, 'image')),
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
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: CommonText(
                      _getString(item, 'date'),
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        _getString(item, 'title'),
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
                                _getString(item, 'location'),
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Icon(Icons.people_alt_outlined, color: Colors.white70, size: 14.r),
                              SizedBox(width: 4.w),
                              CommonText(
                                "${_getInt(item, 'count')} going",
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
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
    );
  }

  // --- 3. Women Travelling Soon Grid ---
  Widget _buildWomenGrid(BuildContext context) {
    final list = controller.getDataByType('women');
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.72,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            image: DecorationImage(
              image: NetworkImage(_getString(item, 'image')),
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
                  _getString(item, 'name'),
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
                        _getString(item, 'route'),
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
    );
  }

  // --- 4. Exclusive Deals Grid ---
  Widget _buildDealsGrid(BuildContext context) {
    final list = controller.getDataByType('deals');
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.7,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            image: DecorationImage(
              image: NetworkImage(_getString(item, 'image')),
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
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: _getString(item, 'badgeColor') == 'info'
                          ? context.appColors.info
                          : context.appColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: CommonText(
                      _getString(item, 'discount'),
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        _getString(item, 'title'),
                        color: Colors.white,
                        fontSize: 15,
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
                              _getString(item, 'location'),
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
    );
  }

  // --- 5. Recently Reviewed Places List ---
  Widget _buildReviewsList(BuildContext context) {
    final list = controller.getDataByType('reviews');
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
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
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  _getString(item, 'image'),
                  width: 56.r,
                  height: 56.r,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CommonText(
                          _getString(item, 'title'),
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(width: 6.w),
                        Icon(Icons.star_rounded, color: context.appColors.warning, size: 14.r),
                        SizedBox(width: 2.w),
                        CommonText(
                          _getDouble(item, 'rating').toString(),
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CommonText(
                      "${_getString(item, 'category')} \u00b7 ${_getString(item, 'city')}",
                      color: context.appColors.textSecondary.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                    SizedBox(height: 2.h),
                    CommonText(
                      '"${_getString(item, 'review')}"',
                      color: context.appColors.textSecondary.withValues(alpha: 0.8),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.3),
                size: 20.r,
              ),
            ],
          ),
        );
      },
    );
  }
}
