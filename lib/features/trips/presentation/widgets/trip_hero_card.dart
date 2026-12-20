import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class TripHeroCard extends StatelessWidget {
  const TripHeroCard({
    super.key,
    required this.title,
    required this.location,
    required this.dates,
    required this.overlap,
    required this.image,
    required this.status,
  });

  final String title;
  final String location;
  final String dates;
  final String overlap;
  final String image;
  final String status;

  @override
  Widget build(BuildContext context) {
    final isActive = status == 'Active Now';

    return Container(
      height: 220.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: context.appColors.black.withValues(alpha: 0.15),
            blurRadius: 10.r,
            spreadRadius: 1.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            // 1. Cover Image (with errorBuilder to prevent 404 crashes)
            Positioned.fill(
              child: Builder(
                builder: (context) {
                  final bool isNetwork = image.startsWith('http');
                  if (isNetwork) {
                    return Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildErrorState(context),
                    );
                  } else {
                    return Image.file(
                      File(image),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildErrorState(context),
                    );
                  }
                },
              ),
            ),

            // 2. Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.appColors.black.withValues(alpha: 0.2),
                      context.appColors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.4, 0.95],
                  ),
                ),
              ),
            ),

            // 3. Foreground details stack
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(20.r),
                child: Stack(
                  children: [
                    // Status Badge (Top Left)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF0F3D30).withValues(alpha: 0.8) // Dark green translucent background
                              : context.appColors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isActive
                                ? const Color(0xFF6E9E77).withValues(alpha: 0.3)
                                : context.appColors.white.withValues(alpha: 0.1),
                            width: 1.r,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isActive) ...[
                              Icon(
                                Icons.circle,
                                color: const Color(0xFF6E9E77), // Green active dot
                                size: 8.r,
                              ),
                              SizedBox(width: 6.w),
                            ],
                            CommonText(
                              status,
                              color: isActive ? const Color(0xFF6E9E77) : context.appColors.white.withValues(alpha: 0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Details (Bottom Left)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CommonText(
                            title,
                            color: context.appColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: 6.h),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: context.appColors.white.withValues(alpha: 0.7),
                                size: 13.r,
                              ),
                              SizedBox(width: 4.w),
                              CommonText(
                                location,
                                color: context.appColors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          CommonText(
                            '$dates · $overlap',
                            color: context.appColors.textSecondary.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      color: context.appColors.surfaceSecondary,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: context.appColors.textSecondary.withValues(alpha: 0.4),
        size: 40.r,
      ),
    );
  }
}
