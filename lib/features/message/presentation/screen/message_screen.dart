import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/search_bar/common_search_bar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/message/presentation/controller/message_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MessageController());

    return MainBackground(
      showAppBar: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12.h,
              left: 20.w,
              right: 20.w,
              bottom: 16.h,
            ),
            child: CommonText(
              'Messages',
              color: context.appColors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),

          // Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: CommonTextField(
              hint: 'Search conversations',
              fillColor: context.appColors.white.withValues(alpha: 0.05),
              borderRadius: 16.0,
              borderColor: Colors.transparent,
              focusBorderColor: Colors.transparent,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
              prefixIcon: Icons.search_rounded,
              textStyle: TextStyle(
                color: context.appColors.white,
                fontSize: 14,
              ),
              hintStyle: TextStyle(
                color: context.appColors.textSecondary.withValues(alpha: 0.4),
                fontSize: 14,
              ),
            ),
          ),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: 24.h),
              children: [
                // Recent Matches Section (hidden when there are none)
                Obx(
                  () => controller.recentMatches.isEmpty
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: CommonText(
                                'YOUR RECENT MATCHES',
                                color: context.appColors.textSecondary
                                    .withValues(alpha: 0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                style: const TextStyle(letterSpacing: 1.1),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            SizedBox(
                              height: 100.h,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                itemCount: controller.recentMatches.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(width: 20.w),
                                itemBuilder: (context, index) {
                                  final match = controller.recentMatches[index];
                                  return _buildMatchItem(context, match);
                                },
                              ),
                            ),
                            SizedBox(height: 32.h),
                          ],
                        ),
                ),

                // Chats Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: CommonText(
                    'CHATS',
                    color: context.appColors.textSecondary.withValues(
                      alpha: 0.5,
                    ),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    style: const TextStyle(letterSpacing: 1.1),
                  ),
                ),
                Obx(
                  () => controller.chats.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(24.w),
                          child: CommonText(
                            controller.chatsFailed.value
                                ? 'Could not load chats. Please try again.'
                                : 'No conversations yet. Match with a traveler to start chatting.',
                            color: context.appColors.textSecondary,
                            fontSize: 13,
                          ),
                        )
                      : ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.chats.length,
                    separatorBuilder: (_, __) => Divider(
                      color: context.appColors.white.withValues(alpha: 0.05),
                      indent: 84.w,
                      endIndent: 20.w,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final chat = controller.chats[index];
                      return _buildChatItem(context, chat);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchItem(BuildContext context, Map<String, String> match) {
    final bool hasStory = match['hasStory'] == 'true';
    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: hasStory
                    ? Border.all(
                        color: context.appColors.buttonGradientStart.withValues(
                          alpha: 0.5,
                        ),
                        width: 2.r,
                      )
                    : null,
              ),
              child: ClipOval(
                child: Image.network(
                  match['avatar'] as String? ?? '',
                  width: 60.r,
                  height: 60.r,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (hasStory)
              Positioned(
                bottom: 2.r,
                right: 2.r,
                child: Container(
                  width: 14.r,
                  height: 14.r,
                  decoration: BoxDecoration(
                    color: context.appColors.buttonGradientStart,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appColors.primaryColor,
                      width: 2.r,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        CommonText(
          match['name']!,
          color: context.appColors.white.withValues(alpha: 0.9),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ],
    );
  }

  Widget _buildChatItem(BuildContext context, Map<String, dynamic> chat) {
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.chat, arguments: chat),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        child: Row(
          children: [
            ClipOval(
              child: Image.network(
                chat['avatar'] as String? ?? '',
                width: 56.r,
                height: 56.r,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CommonText(
                        chat['name'] as String? ?? '',
                        color: context.appColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      CommonText(
                        chat['time'] as String? ?? '',
                        color: context.appColors.textSecondary.withValues(
                          alpha: 0.5,
                        ),
                        fontSize: 12,
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CommonText(
                          chat['lastMessage'] as String? ?? '',
                          color: context.appColors.textSecondary.withValues(
                            alpha: 0.7,
                          ),
                          fontSize: 14,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if ((chat['unreadCount'] as num? ?? 0) > 0)
                        Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: context.appColors.buttonGradientStart
                                .withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                          child: CommonText(
                            chat['unreadCount'].toString(),
                            color: context.appColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
