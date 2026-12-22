import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';

class EditPhotosScreen extends StatelessWidget {
  const EditPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.editPhotos,
        showBack: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Descriptive label
                      CommonText(
                        AppString.addClearPhotosDesc,
                        color: context.appColors.textSecondary,
                        fontSize: 14,
                      ),
                      SizedBox(height: 12.h),

                      // Grid Layout of Photos & Add button inside Obx
                      Obx(
                        () => GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: controller.photos.length + 1,
                          itemBuilder: (context, index) {
                            if (index < controller.photos.length) {
                              return _buildPhotoCard(context, controller, index);
                            } else {
                              return _buildAddPhotoPlaceholder(
                                context,
                                controller,
                              );
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Guidelines Subtext
                      Obx(
                        () => CommonText(
                          '${controller.photos.length}/6 photos · minimum 2 required',
                          color: context.appColors.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Obx(
                () => CommonButton(
                  buttonWidth: double.maxFinite,
                  titleText: AppString.savePhotos,
                  isLoading: controller.isSavingPhotos.value,
                  onTap: controller.savePhotos,
                ),
              ),

              20.height,


            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoCard(
    BuildContext context,
    ProfileController controller,
    int index,
  ) {
    final String path = controller.photos[index];
    final bool isNetwork = path.startsWith('http') || path.startsWith('https');

    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: isNetwork
                ? Image.network(
                    path,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      child: Icon(
                        Icons.image_outlined,
                        color: context.appColors.textSecondary,
                        size: 24.r,
                      ),
                    ),
                  )
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      child: Icon(
                        Icons.image_outlined,
                        color: context.appColors.textSecondary,
                        size: 24.r,
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          top: 6.r,
          right: 6.r,
          child: GestureDetector(
            onTap: () => controller.removePhoto(index),
            child: Container(
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                color: context.appColors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                color: context.appColors.onImage,
                size: 14.r,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddPhotoPlaceholder(
    BuildContext context,
    ProfileController controller,
  ) {
    return GestureDetector(
      onTap: () => controller.addPhoto(context),
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: context.appColors.borderStrong,
          radius: 12.r,
          strokeWidth: 1.2.w,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: context.appColors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(12.r),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add,
                color: context.appColors.white.withValues(alpha: 0.6),
                size: 22.r,
              ),
              SizedBox(height: 6.h),
              CommonText(
                AppString.addPhotoLabel,
                color: context.appColors.textSecondary.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    final Path dashPath = Path();
    const double dashWidth = 5.0;
    const double gapWidth = 4.0;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashWidth : gapWidth;
        if (draw) {
          dashPath.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
