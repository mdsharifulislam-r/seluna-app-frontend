import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

/// A reusable legal/policy content screen with numbered section cards.
class LegalContentScreen extends StatelessWidget {
  final String appBarTitle;
  final IconData headerIcon;
  final String headerTitle;
  final String headerDescription;
  final List<LegalSection> sections;

  const LegalContentScreen({
    super.key,
    required this.appBarTitle,
    required this.headerIcon,
    required this.headerTitle,
    required this.headerDescription,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: appBarTitle,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            children: [
              // Header Icon
              SizedBox(height: 8.h),
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.white.withValues(alpha: 0.04),
                  border: Border.all(
                    color: context.appColors.white.withValues(alpha: 0.08),
                    width: 1.r,
                  ),
                ),
                child: Icon(
                  headerIcon,
                  color: context.appColors.buttonGradientStart,
                  size: 26.r,
                ),
              ),
              SizedBox(height: 20.h),

              // Header Title
              CommonText(
                headerTitle,
                color: context.appColors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),

              // Header Description
              CommonText(
                headerDescription,
                color: context.appColors.textSecondary.withValues(alpha: 0.6),
                fontSize: 14,
                textAlign: TextAlign.center,
                height: 1.5,
              ),
              SizedBox(height: 28.h),

              // Section Cards
              ...List.generate(sections.length, (index) {
                final section = sections[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildSectionCard(context, index + 1, section),
                );
              }),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    int number,
    LegalSection section,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: context.appColors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.appColors.white.withValues(alpha: 0.06),
          width: 1.r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number + Title row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonText(
                '$number',
                color: context.appColors.buttonGradientStart,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: CommonText(
                  section.title,
                  color: context.appColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // Body text
          Padding(
            padding: EdgeInsets.only(left: 24.w),
            child: CommonText(
              section.body,
              color: context.appColors.textSecondary.withValues(alpha: 0.6),
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class LegalSection {
  final String title;
  final String body;

  const LegalSection({required this.title, required this.body});
}
