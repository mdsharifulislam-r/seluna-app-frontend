import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/features/message/presentation/controller/message_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MessageController>();
    final chat = Get.arguments as Map<String, dynamic>;

    return Scaffold(
      bottomNavigationBar: _buildMessageInput(context),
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
                      chat['avatar'],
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
                          chat['name'],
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
                  Icon(Icons.more_vert_rounded, color: context.appColors.white.withValues(alpha: 0.8), size: 22.r),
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
    final bool isMe = msg['isMe'];
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isMe 
                  ? context.appColors.white.withValues(alpha: 0.15) 
                  : context.appColors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
                bottomLeft: Radius.circular(isMe ? 16.r : 4.r),
                bottomRight: Radius.circular(isMe ? 4.r : 16.r),
              ),
              border: Border.all(
                color: context.appColors.white.withValues(alpha: 0.05),
                width: 1.r,
              ),
            ),
            child: CommonText(
              msg['text'],
              color: context.appColors.white.withValues(alpha: 0.9),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          SizedBox(height: 6.h),
          CommonText(
            msg['time'],
            color: context.appColors.textSecondary.withValues(alpha: 0.4),
            fontSize: 11,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
        top: 12.h,
      ),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor,
        border: Border(top: BorderSide(color: context.appColors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          Icon(Icons.add_rounded, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 24.r),
          SizedBox(width: 12.w),
          Icon(Icons.sentiment_satisfied_alt_rounded, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 22.r),
          SizedBox(width: 12.w),
          Icon(Icons.image_outlined, color: context.appColors.textSecondary.withValues(alpha: 0.6), size: 22.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Container(
              height: 44.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(22.r),
              ),
              alignment: Alignment.centerLeft,
              child: CommonText(
                'Hi',
                color: context.appColors.white.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  context.appColors.buttonGradientStart,
                  context.appColors.buttonGradientEnd,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Icon(Icons.send_rounded, color: context.appColors.white, size: 18.r),
          ),
        ],
      ),
    );
  }
}
