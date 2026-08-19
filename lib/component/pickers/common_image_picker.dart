import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/services/pickers/image_picker_helper.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class CommonImagePicker {
  /// Shows a beautiful premium bottom sheet to choose between Camera and Gallery,
  /// then picks and returns the selected [XFile].
  static Future<XFile?> show({
    required BuildContext context,
    String title = 'Select Image Source',
    String cameraLabel = 'Camera',
    String galleryLabel = 'Gallery',
  }) async {
    final theme = Theme.of(context);

    final ImageSource? selectedSource = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: context.appColors.transparent,
      barrierColor: context.appColors.black.withValues(alpha: 0.55),
      builder: (BuildContext builderContext) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: context.appColors.primaryColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
            border: Border.all(
              color: context.appColors.white.withValues(alpha: 0.05),
              width: 1.r,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  height: 4.h,
                  width: 36.w,
                  decoration: BoxDecoration(
                    color: context.appColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Title
              CommonText(
                title,
                color: context.appColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(height: 20.h),

              // Camera and Gallery Option Row
              Row(
                children: [
                  // Camera Option
                  Expanded(
                    child: _buildSourceCard(
                      context,
                      icon: Icons.camera_alt_rounded,
                      label: cameraLabel,
                      onTap: () => Navigator.of(builderContext).pop(ImageSource.camera),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  // Gallery Option
                  Expanded(
                    child: _buildSourceCard(
                      context,
                      icon: Icons.image_rounded,
                      label: galleryLabel,
                      onTap: () => Navigator.of(builderContext).pop(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
          ),
        );
      },
    );

    if (selectedSource != null) {
      return await ImagePickerHelper.pickImage(source: selectedSource);
    }
    return null;
  }

  static Widget _buildSourceCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.06),
            width: 1.r,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: context.appColors.buttonGradientStart,
              size: 28.r,
            ),
            SizedBox(height: 10.h),
            CommonText(
              label,
              color: context.appColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
