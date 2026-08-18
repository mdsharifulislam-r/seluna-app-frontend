import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class TripMatchCard extends StatelessWidget {
  const TripMatchCard({
    super.key,
    required this.name,
    required this.location,
    required this.dates,
    required this.image,
    required this.percentage,
  });

  final String name;
  final String location;
  final String dates;
  final String image;
  final int percentage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          // Avatar photo on the left
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.network(
              image,
              width: 60.r,
              height: 60.r,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 60.r,
                height: 60.r,
                color: context.appColors.surfaceSecondary,
              ),
            ),
          ),
          SizedBox(width: 14.w),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  name,
                  color: context.appColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: context.appColors.textSecondary,
                      size: 13.r,
                    ),
                    SizedBox(width: 4.w),
                    CommonText(
                      location,
                      color: context.appColors.textSecondary,
                      fontSize: 12,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: context.appColors.textSecondary,
                      size: 13.r,
                    ),
                    SizedBox(width: 4.w),
                    CommonText(
                      dates,
                      color: context.appColors.textSecondary,
                      fontSize: 11,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Match Percentage Badge & Chevron Arrow on the right
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: context.appColors.buttonGradientStart.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: context.appColors.buttonGradientStart.withValues(alpha: 0.4),
                    width: 1.r,
                  ),
                ),
                child: CommonText(
                  '$percentage%',
                  color: context.appColors.buttonGradientStart,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textSecondary.withValues(alpha: 0.6),
                size: 18.r,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
