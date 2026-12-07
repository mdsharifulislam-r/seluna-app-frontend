import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';

/// Circular bookmark button that saves / unsaves an item.
class SaveButton extends StatelessWidget {
  final String type;
  final String id;
  final String title;
  final String subtitle;
  final String image;
  final double size;

  const SaveButton({
    super.key,
    required this.type,
    required this.id,
    required this.title,
    this.subtitle = '',
    this.image = '',
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    final saved = Get.find<SavedController>();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final now = saved.toggle(
          type: type,
          id: id,
          title: title,
          subtitle: subtitle,
          image: image,
        );
        CommonSnackbar.showSuccess(
          title: now ? 'Saved' : 'Removed',
          message: now ? '$title added to Saved' : '$title removed from Saved',
        );
      },
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1.r,
          ),
        ),
        alignment: Alignment.center,
        child: Obx(() {
          final isSaved = saved.isSaved(type, id);
          return Icon(
            isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: isSaved ? const Color(0xFFAC7E5D) : Colors.white,
            size: (size / 2).r,
          );
        }),
      ),
    );
  }
}
