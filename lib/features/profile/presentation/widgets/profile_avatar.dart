import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/pickers/common_image_picker.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

/// Round profile photo with a camera button. Tapping either offers
/// "View photo" and "Upload photo".
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showOptions(context),
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: c.buttonGradientStart.withValues(alpha: 0.3),
                width: 2.r,
              ),
            ),
            child: ClipOval(
              child: SizedBox(
                width: 90.r,
                height: 90.r,
                child: Obx(() {
                  final url = controller.avatarUrl;
                  Widget placeholder() => ColoredBox(
                        color: c.surface3,
                        child: Icon(Icons.person, color: c.textSecondary, size: 40.r),
                      );
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (url == null || url.isEmpty)
                        placeholder()
                      else
                        Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => placeholder(),
                        ),
                      if (controller.isUploadingAvatar.value)
                        ColoredBox(
                          color: Colors.black45,
                          child: Center(
                            child: SizedBox(
                              width: 28.r,
                              height: 28.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: c.onImage,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 34.r,
              height: 34.r,
              decoration: BoxDecoration(
                color: c.buttonGradientStart,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 2.r),
              ),
              child: Icon(Icons.camera_alt_rounded, color: c.onImage, size: 17.r),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOptions(BuildContext context) async {
    if (controller.isUploadingAvatar.value) return;
    final c = context.appColors;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.avatarUrl != null)
                ListTile(
                  leading: Icon(Icons.visibility_outlined, color: c.primary),
                  title: CommonText('View photo', color: c.text, fontSize: 15),
                  onTap: () => Navigator.of(sheet).pop('view'),
                ),
              ListTile(
                leading: Icon(Icons.upload_rounded, color: c.primary),
                title: CommonText('Upload photo', color: c.text, fontSize: 15),
                onTap: () => Navigator.of(sheet).pop('upload'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted) return;
    if (choice == 'view') {
      _viewPhoto(context);
    } else if (choice == 'upload') {
      final file = await CommonImagePicker.show(context: context);
      if (file != null) await controller.uploadAvatar(file.path);
    }
  }

  void _viewPhoto(BuildContext context) {
    final url = controller.avatarUrl;
    if (url == null) return;
    showDialog<void>(
      context: context,
      builder: (dialog) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(dialog).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
