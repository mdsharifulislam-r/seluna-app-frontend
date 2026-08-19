import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/common_dropdown.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/create_trip_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';

class CreateTripScreen extends StatelessWidget {
  const CreateTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateTripController());

    return Scaffold(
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
                    onTap: () => controller.previousStep(),
                    child: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.arrow_back, color: context.appColors.white, size: 20.r),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  CommonText(
                    AppString.createTrip,
                    color: context.appColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),

            Divider(color: context.appColors.white.withValues(alpha: 0.05), height: 1),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Form(
                  key: controller.formKey,
                  child: Obx(() {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Step Indicator
                        CommonText(
                          "Step ${controller.currentStep.value} of ${controller.totalSteps}",
                          color: context.appColors.textSecondary.withValues(alpha: 0.5),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 12.h),
                        _buildProgressBar(context, controller),
                        SizedBox(height: 32.h),

                        if (controller.currentStep.value == 1) _buildStep1(context, controller),
                        if (controller.currentStep.value == 2) _buildStep2(context, controller),
                        if (controller.currentStep.value == 3) _buildStep3(context, controller),
                        if (controller.currentStep.value == 4) _buildStep4(context, controller),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(context, controller),
    );
  }

  Widget _buildProgressBar(BuildContext context, CreateTripController controller) {
    return Row(
      children: List.generate(controller.totalSteps, (index) {
        final isActive = index < controller.currentStep.value;
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index == controller.totalSteps - 1 ? 0 : 8.w),
            decoration: BoxDecoration(
              color: isActive ? context.appColors.buttonGradientStart : context.appColors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStep1(BuildContext context, CreateTripController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          AppString.whereAndWhen,
          color: context.appColors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 8.h),
        CommonText(
          "Your destination and travel dates.",
          color: context.appColors.textSecondary.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        SizedBox(height: 32.h),

        _buildLabel(AppString.cityLabel),
        CommonTextField(
          controller: controller.cityController,
          hint: "Dhaka",
          onChanged: (value) => controller.rxCity.value = value,
          fillColor: context.appColors.white.withValues(alpha: 0.05),
          borderColor: context.appColors.white.withValues(alpha: 0.1),
          validator: (value) => Validators.required(value, field: 'City'),
        ),
        SizedBox(height: 24.h),

        _buildLabel(AppString.countryLabel),
        CommonDropdown<String>(
          items: controller.countries,
          value: controller.countryController.text.isEmpty ? null : controller.countryController.text,
          onChanged: (value) => controller.setCountry(value),
          itemBuilder: (item) => DropdownMenuItem(
            value: item,
            child: CommonText(item, color: context.appColors.white, fontSize: 14),
          ),
          hint: AppString.selectCountry,
          fillColor: context.appColors.white.withValues(alpha: 0.05),
          borderColor: context.appColors.white.withValues(alpha: 0.1),
          dropdownColor: context.appColors.secondary,
          borderRadius: 16,
          validator: (value) => value == null || value.isEmpty ? 'Country is required' : null,
        ),
        SizedBox(height: 24.h),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(AppString.startDate),
                  CommonTextField(
                    controller: controller.startDateController,
                    hint: "YYYY-MM-DD",
                    readOnly: true,
                    onTap: () => controller.selectDate(context, true),
                    prefixIcon: Icons.calendar_month_rounded,
                    fillColor: context.appColors.white.withValues(alpha: 0.05),
                    borderColor: context.appColors.white.withValues(alpha: 0.1),
                    validator: (value) => Validators.required(value, field: 'Start date'),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(AppString.endDate),
                  CommonTextField(
                    controller: controller.endDateController,
                    hint: "YYYY-MM-DD",
                    readOnly: true,
                    onTap: () => controller.selectDate(context, false),
                    prefixIcon: Icons.calendar_month_rounded,
                    fillColor: context.appColors.white.withValues(alpha: 0.05),
                    borderColor: context.appColors.white.withValues(alpha: 0.1),
                    validator: (value) => Validators.required(value, field: 'End date'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }


  }

  Widget _buildStep2(BuildContext context, CreateTripController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          AppString.travelStyle,
          color: context.appColors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 8.h),
        CommonText(
          AppString.howDoYouLikeToTravel,
          color: context.appColors.textSecondary.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        SizedBox(height: 32.h),
        Obx(() {
          return Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: controller.travelStyles.map((style) {
              final isSelected = controller.selectedTravelStyles.contains(style);
              return GestureDetector(
                onTap: () => controller.toggleTravelStyle(style),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected ? context.appColors.buttonGradientStart.withValues(alpha: 0.15) : context.appColors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected ? context.appColors.buttonGradientStart : context.appColors.white.withValues(alpha: 0.1),
                      width: 1.r,
                    ),
                  ),
                  child: CommonText(
                    style.capitalizeFirst ?? style,
                    color: isSelected ? context.appColors.white : context.appColors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildStep3(BuildContext context, CreateTripController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          AppString.whatAreYouLookingFor,
          color: context.appColors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 8.h),
        CommonText(
          AppString.selectAllThatApply,
          color: context.appColors.textSecondary.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        SizedBox(height: 32.h),
        Obx(() {
          return Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: controller.lookingForOptions.map((option) {
              final isSelected = controller.selectedLookingFor.contains(option);
              return GestureDetector(
                onTap: () => controller.toggleLookingFor(option),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected ? context.appColors.buttonGradientStart.withValues(alpha: 0.15) : context.appColors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected ? context.appColors.buttonGradientStart : context.appColors.white.withValues(alpha: 0.1),
                      width: 1.r,
                    ),
                  ),
                  child: CommonText(
                    option.capitalizeFirst ?? option,
                    color: isSelected ? context.appColors.white : context.appColors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildStep4(BuildContext context, CreateTripController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          AppString.almostDone,
          color: context.appColors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: 8.h),
        CommonText(
          AppString.addNoteVisibilityHint,
          color: context.appColors.textSecondary.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        SizedBox(height: 32.h),

        _buildLabel(AppString.tripNameOptional),
        CommonTextField(
          controller: controller.tripNameController,
          hint: "Trip to Sitakundo",
          fillColor: context.appColors.white.withValues(alpha: 0.05),
          borderColor: context.appColors.white.withValues(alpha: 0.1),
        ),
        SizedBox(height: 24.h),

        _buildLabel(AppString.coverPhotoOptional),
        CommonText(
          AppString.uploadTripPhoto,
          color: context.appColors.textSecondary.withValues(alpha: 0.5),
          fontSize: 12,
        ),
        SizedBox(height: 12.h),
        GestureDetector(
          onTap: () => controller.pickCoverPhoto(),
          child: Obx(() {
            return Container(
              height: 140.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: context.appColors.white.withValues(alpha: 0.1),
                  style: BorderStyle.solid, // Use simple solid for now
                ),
              ),
              child: controller.coverPhoto.value != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15.r),
                      child: Image.file(controller.coverPhoto.value!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.upload_rounded, color: context.appColors.textSecondary.withValues(alpha: 0.5), size: 28.r),
                        SizedBox(height: 8.h),
                        CommonText(
                          AppString.uploadCoverPhoto,
                          color: context.appColors.textSecondary.withValues(alpha: 0.5),
                          fontSize: 13,
                        ),
                      ],
                    ),
            );
          }),
        ),
        SizedBox(height: 24.h),

        _buildLabel(AppString.descriptionOptional),
        CommonTextField(
          controller: controller.descriptionController,
          hint: AppString.tellOthersAboutTrip,
          maxLines: 4,
          fillColor: context.appColors.white.withValues(alpha: 0.05),
          borderColor: context.appColors.white.withValues(alpha: 0.1),
        ),
        SizedBox(height: 24.h),

        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: context.appColors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: context.appColors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      AppString.publicTrip,
                      color: context.appColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 2.h),
                    CommonText(
                      AppString.visibleToCommunity,
                      color: context.appColors.textSecondary.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ],
                ),
              ),
              Obx(() => Switch.adaptive(
                    value: controller.isPublic.value,
                    onChanged: (value) => controller.togglePublic(value),
                    activeColor: context.appColors.buttonGradientStart,
                  )),
            ],
          ),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h, left: 4.w),
      child: CommonText(
        text,
        color: Colors.white.withValues(alpha: 0.9),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, CreateTripController controller) {
    return Obx(() {
      final isValid = controller.isStepValid;
      return Container(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          bottom: 24.h + MediaQuery.of(context).padding.bottom,
          top: 20.h,
        ),
        decoration: BoxDecoration(
          color: context.appColors.secondary,
          border: Border(top: BorderSide(color: context.appColors.white.withValues(alpha: 0.05))),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => controller.previousStep(),
                child: Container(
                  height: 52.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: context.appColors.white.withValues(alpha: 0.1)),
                  ),
                  alignment: Alignment.center,
                  child: CommonText(
                    AppString.cancel,
                    color: context.appColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: GestureDetector(
                onTap: isValid ? () => controller.nextStep() : null,
                child: Opacity(
                  opacity: isValid ? 1.0 : 0.5,
                  child: Container(
                    height: 52.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      gradient: isValid
                          ? LinearGradient(
                              colors: [context.appColors.buttonGradientStart, context.appColors.buttonGradientEnd],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            )
                          : null,
                      color: isValid ? null : context.appColors.white.withValues(alpha: 0.1),
                    ),
                    alignment: Alignment.center,
                    child: CommonText(
                      AppString.next,
                      color: context.appColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

