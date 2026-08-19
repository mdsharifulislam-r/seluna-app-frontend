import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/help_support_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HelpSupportController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: AppString.helpSupport,
        showBack: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            children: [
              // Top circular translucent icon
              Container(
                height: 48.r,
                width: 48.r,
                decoration: BoxDecoration(
                  color: context.appColors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.help_outline_rounded,
                  color: context.appColors.buttonGradientStart,
                  size: 24.r,
                ),
              ),
              SizedBox(height: 16.h),

              // Title & Subtitle
              CommonText(
                AppString.howCanWeHelp,
                color: context.appColors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(height: 6.h),
              CommonText(
                AppString.faqMemberSupport,
                color: context.appColors.textSecondary.withValues(alpha: 0.6),
                fontSize: 12.sp,
              ),
              SizedBox(height: 24.h),

              // Two Support Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSupportCard(
                      context,
                      icon: Icons.email_outlined,
                      title: AppString.emailSupport,
                      subtitle: AppString.weReplyWithin24,
                      onTap: controller.contactSupport,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: _buildSupportCard(
                      context,
                      icon: Icons.shield_outlined,
                      title: AppString.safety,
                      subtitle: AppString.communityGuidelinesLabel,
                      onTap: () => Get.toNamed<dynamic>(AppRoutes.communityGuidelines),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),

              // FAQ Section Title
              Align(
                alignment: Alignment.centerLeft,
                child: CommonText(
                  AppString.frequentlyAskedQuestions,
                  color: context.appColors.white.withValues(alpha: 0.9),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 14.h),

              // Expandable FAQ list
              Obx(() => Column(
                    children: List.generate(controller.faqList.length, (index) {
                      final item = controller.faqList[index];
                      return _buildFAQCard(context, controller, item, index);
                    }),
                  )),
              SizedBox(height: 24.h),

              // Bottom Assist Box
              _buildBottomAssistBox(context, controller),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: context.appColors.buttonGradientStart,
              size: 20.r,
            ),
            SizedBox(height: 12.h),
            CommonText(
              title,
              color: context.appColors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: 4.h),
            CommonText(
              subtitle,
              color: context.appColors.textSecondary.withValues(alpha: 0.5),
              fontSize: 11.sp,
              height: 1.3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQCard(
    BuildContext context,
    HelpSupportController controller,
    FaqItem item,
    int index,
  ) {
    return Obx(() {
      final isExpanded = item.isExpanded.value;

      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: context.appColors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: context.appColors.white.withValues(alpha: 0.05),
            width: 1.r,
          ),
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => controller.toggleFAQ(index),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    Expanded(
                      child: CommonText(
                        item.question,
                        color: context.appColors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: context.appColors.textSecondary,
                      size: 20.r,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded) ...[
              Padding(
                padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
                child: CommonText(
                  item.answer,
                  color: context.appColors.textSecondary.withValues(alpha: 0.7),
                  fontSize: 12.sp,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildBottomAssistBox(BuildContext context, HelpSupportController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.05),
          width: 1.r,
        ),
      ),
      child: Column(
        children: [
          CommonText(
            AppString.stillNeedAssistance,
            color: context.appColors.buttonGradientStart,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 6.h),
          CommonText(
            AppString.supportTeamResponds,
            color: context.appColors.textSecondary.withValues(alpha: 0.5),
            fontSize: 11.sp,
          ),
          SizedBox(height: 16.h),
         CommonButton(

           buttonWidth: double.maxFinite,
           titleText: AppString.contactSupport, onTap: controller.contactSupport,)
        ],
      ),
    );
  }
}
