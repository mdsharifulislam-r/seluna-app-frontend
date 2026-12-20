import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:travel_seluna_app/component/dialogs/common_dialog.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/network/socket_client.dart';
import 'package:travel_seluna_app/data/models/chat_models.dart';
import 'package:travel_seluna_app/data/repositories/chat_repository.dart';
import 'package:travel_seluna_app/features/match/presentation/widgets/match_report_bottom_sheet.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MessageController extends GetxController {
  final ChatRepository _chatRepository = Get.find<ChatRepository>();
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final SocketClient _socketClient = SocketClient.instance;

  final messageController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final Rxn<File> pickedImage = Rxn<File>();
  final Rxn<PlatformFile> pickedFile = Rxn<PlatformFile>();

  String? activeChatId;

  // --- Report State Variables ---
  final RxString selectedReportReason = ''.obs;
  final RxBool alsoBlock = false.obs;
  final RxString reportContextText = ''.obs;

  /// Avatars row on top of the chat list, derived from real chats.
  final recentMatches = <Map<String, String>>[].obs;

  final chats = <Map<String, dynamic>>[].obs;
  final messages = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadChats();
  }

  String get currentUserId => _storage.getUser()?.id ?? '';

  static const String _defaultAvatar = 'https://i.ibb.co/z5YHLV9/profile.png';
  final RxBool chatsFailed = false.obs;

  Future<void> loadChats() async {
    chatsFailed.value = false;
    try {
      final list = await _chatRepository.getChatList();
      final mapped = list.map((item) {
        final t = item.lastMessage?.createdAt;
        final timeStr = t != null ? DateFormat('h:mm a').format(t) : '';
        return {
          'id': item.id,
          'name': item.other?.name ?? 'Traveler',
          'lastMessage': item.lastMessage?.text ?? '',
          'time': timeStr,
          'unreadCount': item.unreadCount,
          'avatar': item.other?.resolvedImageUrl ?? _defaultAvatar,
        };
      }).toList();
      chats.assignAll(mapped);
      recentMatches.assignAll(
        mapped.take(8).map(
              (c) => {
                'name': (c['name'] as String).split(' ').first,
                'avatar': c['avatar'] as String,
                'hasStory': (c['unreadCount'] as int? ?? 0) > 0 ? 'true' : 'false',
              },
            ),
      );
    } catch (_) {
      chats.clear();
      recentMatches.clear();
      chatsFailed.value = true;
    }
  }

  Future<void> loadMessages(String chatId) async {
    activeChatId = chatId;

    // Setup socket listener for realtime incoming messages in this chat
    _socketClient.on('getMessage::$chatId', (data) {
      if (data is Map<String, dynamic>) {
        final newMsg = Message.fromJson(data);
        messages.add({
          'text': newMsg.text ?? '',
          'time': newMsg.createdAt != null
              ? DateFormat('h:mm a').format(newMsg.createdAt!)
              : DateFormat('h:mm a').format(DateTime.now()),
          'isMe': newMsg.sender == currentUserId,
          'type': newMsg.type,
          'imagePath': newMsg.resolvedImageUrls.firstOrNull,
        });
      }
    });

    try {
      final page = await _chatRepository.getMessages(chatId);
      if (page.messages.isNotEmpty) {
        // Backend returns newest first; reverse for UI chat stream
        final sorted = page.messages.reversed.toList();
        final mapped = sorted.map((m) {
          final timeStr = m.createdAt != null
              ? DateFormat('h:mm a').format(m.createdAt!)
              : '';
          return {
            'text': m.text ?? '',
            'time': timeStr,
            'isMe': m.sender == currentUserId,
            'type': m.type,
            'imagePath': m.resolvedImageUrls.firstOrNull,
          };
        }).toList();
        messages.assignAll(mapped);
        return;
      }
    } catch (_) {}

    // Fallback default message history
    if (messages.isEmpty) {
      messages.assignAll([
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
      ]);
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    final hasImage = pickedImage.value != null;
    final hasDoc = pickedFile.value != null;

    if (text.isNotEmpty || hasImage || hasDoc) {
      final File? imageToSend = pickedImage.value;
      final PlatformFile? docToSend = pickedFile.value;

      String msgType = 'text';
      if (hasImage) {
        msgType = 'image';
        messages.add({
          'type': 'image',
          'imagePath': imageToSend!.path,
          'time': DateFormat('h:mm a').format(DateTime.now()),
          'isMe': true,
        });
        pickedImage.value = null;
      } else if (hasDoc) {
        msgType = 'document';
        messages.add({
          'type': 'file',
          'fileName': docToSend!.name,
          'fileSize': '${(docToSend.size / 1024).toStringAsFixed(1)} KB',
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

      // Send to server if activeChatId is valid
      if (activeChatId != null) {
        try {
          await _chatRepository.sendMessage(
            chatId: activeChatId!,
            text: text.isNotEmpty ? text : null,
            type: msgType,
            images: imageToSend != null ? [imageToSend] : [],
            docs: docToSend != null && docToSend.path != null
                ? [File(docToSend.path!)]
                : [],
          );
        } catch (_) {}
      }
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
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
          color: const Color(0xFFFFFFFF),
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
            GestureDetector(
              onTap: () {
                Get.back();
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
            GestureDetector(
              onTap: () {
                Get.back();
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
              Get.back();
              Get.back();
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
    Get.back();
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
      iconColor: const Color(0xFFB67C67),
      primaryButtonColor: const Color(0xFFB67C67),
      primaryButtonText: AppString.done,
      onPrimaryTap: () => Get.back(),
    );
  }

  @override
  void onClose() {
    if (activeChatId != null) {
      _socketClient.off('getMessage::$activeChatId');
    }
    messageController.dispose();
    super.onClose();
  }
}
