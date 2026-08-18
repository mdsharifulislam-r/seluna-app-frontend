import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_report_bottom_sheet.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MessageController extends GetxController {
  final messageController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  final Rxn<File> pickedImage = Rxn<File>();
  final Rxn<PlatformFile> pickedFile = Rxn<PlatformFile>();

  // --- Report State Variables ---
  final RxString selectedReportReason = ''.obs;
  final RxBool alsoBlock = false.obs;
  final RxString reportContextText = ''.obs;

  final recentMatches = <Map<String, String>>[
    {
      'name': 'Maya',
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
      'hasStory': 'true',
    },
    {
      'name': 'Ava',
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      'hasStory': 'false',
    },
    {
      'name': 'Isabella',
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
      'hasStory': 'false',
    },
    {
      'name': 'Emma',
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
      'hasStory': 'false',
    },
  ].obs;

  final chats = <Map<String, dynamic>>[
    {
      'name': 'Maya R.',
      'lastMessage': 'Hey! Are you still planning for Bali?',
      'time': '1h',
      'unreadCount': 2,
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
    },
    {
      'name': 'Ava L.',
      'lastMessage': 'Sure! Let\'s discuss the itinerary.',
      'time': 'Sun',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    },
    {
      'name': 'Isabella K.',
      'lastMessage': 'That sounds great!',
      'time': 'Thu',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    },
    {
      'name': 'Emma T.',
      'lastMessage': 'Let me know the details.',
      'time': 'Wed',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
    },
    {
      'name': 'Maya R.',
      'lastMessage': 'Hey! Are you still planning for Bali?',
      'time': '1h',
      'unreadCount': 2,
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
    },
    {
      'name': 'Ava L.',
      'lastMessage': 'Sure! Let\'s discuss the itinerary.',
      'time': 'Sun',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    },
    {
      'name': 'Isabella K.',
      'lastMessage': 'That sounds great!',
      'time': 'Thu',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    },
    {
      'name': 'Emma T.',
      'lastMessage': 'Let me know the details.',
      'time': 'Wed',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
    },
  ].obs;

  final messages = <Map<String, dynamic>>[
    {
      'text': 'Hi! I saw you are planning a trip to Bali soon?',
      'time': '2:52 PM',
      'isMe': false,
    },
    {
      'text': 'Yes, I will be in Ubud from Aug 15!',
      'time': '3:22 PM',
      'isMe': true,
    },
    {
      'text': 'Hey! Are you still planning for Bali?',
      'time': '3:52 PM',
      'isMe': false,
    },
  ].obs;

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isNotEmpty || pickedImage.value != null || pickedFile.value != null) {
      if (pickedImage.value != null) {
        messages.add({
          'type': 'image',
          'imagePath': pickedImage.value!.path,
          'time': DateFormat('h:mm a').format(DateTime.now()),
          'isMe': true,
        });
        pickedImage.value = null;
      } else if (pickedFile.value != null) {
        messages.add({
          'type': 'file',
          'fileName': pickedFile.value!.name,
          'fileSize': (pickedFile.value!.size / 1024).toStringAsFixed(1) + ' KB',
          'time': DateFormat('h:mm a').format(DateTime.now()),
          'isMe': true,
        });
        pickedFile.value = null;
      }

      if (text.isNotEmpty) {
        messages.add({
          'type': 'text',
          'text': text,
          'time': DateFormat('h:mm a').format(DateTime.now()),
          'isMe': true,
        });
        messageController.clear();
      }
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      pickedImage.value = File(image.path);
      pickedFile.value = null;
    }
  }

  Future<void> pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      pickedFile.value = result.files.first;
      pickedImage.value = null;
    }
  }

  void clearAttachment() {
    pickedImage.value = null;
    pickedFile.value = null;
  }

  // --- Report & Block Flows ---
  void showDetailsMenu(BuildContext context, String name) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C1714),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 24.h,
          bottom: 24.h + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Block Option Row
            GestureDetector(
              onTap: () {
                Get.back(); // close sheets menu
                confirmBlockUser(context, name);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.block_flipped,
                      color: context.appColors.error,
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      AppString.block,
                      color: context.appColors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: context.appColors.white.withValues(alpha: 0.1)),
            // Report Option Row
            GestureDetector(
              onTap: () {
                Get.back(); // close sheets menu
                showReportBottomSheet(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                color: context.appColors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: context.appColors.white,
                      size: 20.r,
                    ),
                    SizedBox(width: 12.w),
                    CommonText(
                      AppString.report,
                      color: context.appColors.white.withValues(alpha: 0.9),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: context.appColors.transparent,
    );
  }

  void confirmBlockUser(BuildContext context, String name) {
    Get.dialog(
      AlertDialog(
        backgroundColor: context.appColors.primaryColor,
        title: CommonText(
          "Block $name?",
          color: context.appColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        content: CommonText(
          "You will no longer see their profile or messages.",
          color: context.appColors.textSecondary,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: CommonText(AppString.cancel, color: context.appColors.white.withValues(alpha: 0.7)),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Go back from details screen
              Get.snackbar(
                "Blocked",
                "$name has been blocked.",
                backgroundColor: context.appColors.black.withValues(alpha: 0.8),
                colorText: context.appColors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: CommonText(AppString.block, color: context.appColors.error, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void showReportBottomSheet(BuildContext context) {
    // Reset values first
    selectedReportReason.value = '';
    alsoBlock.value = false;
    reportContextText.value = '';

    Get.bottomSheet(
      const MatchReportBottomSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: Colors.transparent,
    );
  }

  void submitReport() {
    Get.back(); // Close Report form bottom sheet
    showReportSuccessBottomSheet();
  }

  void showReportSuccessBottomSheet() {
    final context = Get.context!;
    CommonDialog.show(
      context,
      title: AppString.reportSubmitted,
      subtitle: AppString.reportSuccessMessage,
      type: DialogType.success,
      icon: Icons.check,
      iconColor: const Color(0xFF37322F),
      primaryButtonColor: const Color(0xFF37322F),
      primaryButtonText: AppString.done,
      onPrimaryTap: () => Get.back(),
    );
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}
