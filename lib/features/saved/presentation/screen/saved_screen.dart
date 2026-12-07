import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  static const _labels = {
    'place': 'Place',
    'destination': 'Destination',
    'event': 'Event',
    'deal': 'Deal',
  };

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SavedController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Saved',
        showBack: true,
        child: Obx(() {
          if (controller.items.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 48.r,
                      color: context.appColors.textSecondary
                          .withValues(alpha: 0.5),
                    ),
                    SizedBox(height: 12.h),
                    CommonText(
                      'Nothing saved yet',
                      color: context.appColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 6.h),
                    CommonText(
                      'Tap the bookmark on a place, destination, event or deal to keep it here.',
                      color: context.appColors.textSecondary,
                      fontSize: 13,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            itemCount: controller.items.length,
            separatorBuilder: (_, __) => SizedBox(height: 12.h),
            itemBuilder: (context, i) {
              final item = controller.items[i];
              final image = '${item['image'] ?? ''}';
              final subtitle = '${item['subtitle'] ?? ''}';
              return Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: context.appColors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: context.appColors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: image.isEmpty
                          ? _thumbPlaceholder(context)
                          : Image.network(
                              image,
                              width: 64.r,
                              height: 64.r,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _thumbPlaceholder(context),
                            ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CommonText(
                            (_labels['${item['type']}'] ?? '').toUpperCase(),
                            color: context.appColors.buttonGradientStart,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: 2.h),
                          CommonText(
                            '${item['title']}',
                            color: context.appColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            maxLines: 1,
                          ),
                          if (subtitle.isNotEmpty)
                            CommonText(
                              subtitle,
                              color: context.appColors.textSecondary,
                              fontSize: 12,
                              maxLines: 1,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: () => controller.remove('${item['key']}'),
                      icon: Icon(
                        Icons.bookmark_rounded,
                        color: context.appColors.buttonGradientStart,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _thumbPlaceholder(BuildContext context) => Container(
        width: 64.r,
        height: 64.r,
        color: context.appColors.white.withValues(alpha: 0.08),
        child: Icon(Icons.image_outlined, color: context.appColors.textSecondary),
      );
}
