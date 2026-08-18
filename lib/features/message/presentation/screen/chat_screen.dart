import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/message/presentation/controller/message_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MessageController>();
    final chat = Get.arguments as Map<String, dynamic>;

    return Scaffold(
      bottomNavigationBar: _buildMessageInput(context, controller),
      body: MainBackground(
        showAppBar: false,
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12.h,
                left: 16.w,
                right: 16.w,
                bottom: 12.h,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: context.appColors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.arrow_back, color: context.appColors.white, size: 20.r),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  ClipOval(
                    child: Image.network(
                      "${chat['avatar']}",
                      width: 40.r,
                      height: 40.r,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonText(
                          "${chat['name']}",
                          color: context.appColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        CommonText(
                          'Tap to view profile',
                          color: context.appColors.textSecondary.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => controller.showDetailsMenu(context, "${chat['name']}"),
                    child: Icon(Icons.more_vert_rounded, color: context.appColors.white.withValues(alpha: 0.8), size: 22.r),
                  ),
                ],
              ),
            ),

            Divider(color: context.appColors.white.withValues(alpha: 0.05), height: 1),

            // Messages List
            Expanded(
              child: Obx(() => ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                    physics: const BouncingScrollPhysics(),
                    itemCount: controller.messages.length,
                    itemBuilder: (context, index) {
                      final msg = controller.messages[index];
                      return _buildMessageBubble(context, msg);
                    },
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, Map<String, dynamic> msg) {
    final bool isMe = msg["isMe"] as bool? ?? false;
    final String type = msg["type"] as String? ?? 'text';

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (type == 'text')
            _buildTextBubble(context, msg, isMe)
          else if (type == 'image')
            _buildImageBubble(context, msg, isMe)
          else if (type == 'file')
            _buildFileBubble(context, msg, isMe),
          SizedBox(height: 6.h),
          CommonText(
            "${msg['time']}",
            color: context.appColors.textSecondary.withValues(alpha: 0.4),
            fontSize: 11,
          ),
        ],
      ),
    );
  }

  Widget _buildTextBubble(BuildContext context, Map<String, dynamic> msg, bool isMe) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isMe ? context.appColors.white.withValues(alpha: 0.15) : context.appColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
          bottomLeft: Radius.circular(isMe ? 16.r : 4.r),
          bottomRight: Radius.circular(isMe ? 4.r : 16.r),
        ),
        border: Border.all(color: context.appColors.white.withValues(alpha: 0.05), width: 1.r),
      ),
      child: CommonText(
        "${msg['text']}",
        color: context.appColors.white.withValues(alpha: 0.9),
        fontSize: 14,
        height: 1.4,
      ),
    );
  }

  Widget _buildImageBubble(BuildContext context, Map<String, dynamic> msg, bool isMe) {
    final String? path = msg['imagePath'] as String?;
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: context.appColors.white.withValues(alpha: 0.1), width: 1.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: path != null && path.startsWith('http')
            ? Image.network(path, fit: BoxFit.cover)
            : Image.file(File(path ?? ''), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildFileBubble(BuildContext context, Map<String, dynamic> msg, bool isMe) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.6,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: context.appColors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(color: context.appColors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8.r)),
            child: Icon(Icons.description_rounded, color: context.appColors.buttonGradientStart, size: 24.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText("${msg['fileName']}", color: context.appColors.white, fontSize: 13, fontWeight: FontWeight.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                CommonText("${msg['fileSize']}", color: context.appColors.textSecondary.withValues(alpha: 0.6), fontSize: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context, MessageController controller) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAttachmentPreview(context, controller),
        Container(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: MediaQuery.of(context).padding.bottom + 16.h,
            top: 12.h,
          ),
          decoration: BoxDecoration(
            color: context.appColors.secondary,
            border: Border(top: BorderSide(color: context.appColors.white.withValues(alpha: 0.05))),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _showPickerOptions(context, controller),
                child: Icon(Icons.add_rounded, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 24.r),
              ),
              SizedBox(width: 12.w),
              Icon(Icons.sentiment_satisfied_alt_rounded, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 22.r),
              SizedBox(width: 12.w),
              GestureDetector(
                onTap: () => controller.pickImage(ImageSource.gallery),
                child: Icon(Icons.image_outlined, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 22.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CommonTextField(
                  controller: controller.messageController,
                  hint: 'Type a message...',
                  borderRadius: 22.0,
                  fillColor: context.appColors.white.withValues(alpha: 0.05),
                  borderColor: Colors.transparent,
                  focusBorderColor: Colors.transparent,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  textStyle: const TextStyle(color: Colors.white, fontSize: 14),
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
                  onSubmitted: (_) => controller.sendMessage(),
                ),
              ),
              SizedBox(width: 12.w),
              GestureDetector(
                onTap: () => controller.sendMessage(),
                child: Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [context.appColors.buttonGradientStart, context.appColors.buttonGradientEnd],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Icon(Icons.send_rounded, color: context.appColors.white, size: 18.r),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentPreview(BuildContext context, MessageController controller) {
    return Obx(() {
      if (controller.pickedImage.value == null && controller.pickedFile.value == null) return const SizedBox.shrink();
      return Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: context.appColors.secondary,
          border: Border(top: BorderSide(color: context.appColors.white.withValues(alpha: 0.05))),
        ),
        child: Row(
          children: [
            if (controller.pickedImage.value != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.file(controller.pickedImage.value!, width: 60.r, height: 60.r, fit: BoxFit.cover),
              )
            else if (controller.pickedFile.value != null)
              Container(
                width: 60.r, height: 60.r,
                decoration: BoxDecoration(color: context.appColors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8.r)),
                child: Icon(Icons.description_rounded, color: context.appColors.buttonGradientStart),
              ),
            SizedBox(width: 12.w),
            Expanded(
              child: CommonText(
                controller.pickedImage.value != null ? "Image selected" : controller.pickedFile.value!.name,
                color: context.appColors.white, fontSize: 13, maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(onPressed: () => controller.clearAttachment(), icon: Icon(Icons.close_rounded, color: context.appColors.white, size: 20.r)),
          ],
        ),
      );
    });
  }

  void _showPickerOptions(BuildContext context, MessageController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.appColors.secondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPickerItem(context, Icons.camera_alt_rounded, "Camera", () { Get.back(); controller.pickImage(ImageSource.camera); }),
              _buildPickerItem(context, Icons.image_rounded, "Gallery", () { Get.back(); controller.pickImage(ImageSource.gallery); }),
              _buildPickerItem(context, Icons.description_rounded, "Document", () { Get.back(); controller.pickDocument(); }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickerItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: context.appColors.buttonGradientStart),
      title: CommonText(label, color: context.appColors.white, fontSize: 16),
      onTap: onTap,
    );
  }
}
