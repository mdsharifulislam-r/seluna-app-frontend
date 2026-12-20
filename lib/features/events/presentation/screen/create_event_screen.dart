import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/image/common_image.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/switch/common_switch.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/pickers/common_date_picker.dart';
import 'package:travel_seluna_app/component/pickers/common_time_picker.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/create_event_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/helper/date_formatter.dart';

class CreateEventScreen extends GetView<CreateEventController> {
  const CreateEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EventModel? event = Get.arguments as EventModel?;
    controller.init(event);

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: controller.isEditMode.value ? AppString.editEvent : AppString.addEvent,
        showBack: true,
        child: Column(
          children: [
            _buildStepIndicator(context),
            Expanded(
              child: Obx(() {
                switch (controller.currentStep.value) {
                  case 1:
                    return _buildStep1(context);
                  case 2:
                    return _buildStep2(context);
                  case 3:
                    return _buildStep3(context);
                  default:
                    return const SizedBox.shrink();
                }
              }),
            ),
            _buildBottomButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Obx(() {
        final current = controller.currentStep.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonText(
              AppString.stepOf
                  .replaceFirst('%d', '$current')
                  .replaceFirst('%d', '3'),
              fontSize: 12,
              color: context.appColors.textSecondary,
            ),
            SizedBox(height: 8.h),
            Row(
              children: List.generate(3, (index) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: index == 2 ? 0 : 8.w),
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: index < current
                          ? context.appColors.buttonGradientStart
                          : context.appColors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStep1(BuildContext context) {
    final categories = ['Coffee', 'Brunch', 'Dinner', 'Beach', 'Nightlife', 'Coworking', 'Sightseeing', 'Hiking', 'Shopping', 'Yoga', 'Wellness', 'Wine', 'Networking'];
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonTextField(
            controller: controller.titleController,
            label: AppString.titleLabel,
            hint: 'Nyhavn morning coffee',
            onChanged: (v) => controller.title.value = v,
          ),
          SizedBox(height: 24.h),
          CommonText(AppString.categoryLabel,
              fontSize: 14, fontWeight: FontWeight.w600, color: context.appColors.white),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 12.h,
            children: categories.map((cat) {
              return Obx(() {
                final isSelected = controller.selectedCategory.value == cat.toUpperCase();
                return GestureDetector(
                  onTap: () => controller.toggleCategory(cat.toUpperCase()),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.appColors.buttonGradientStart.withValues(alpha: 0.1)
                          : context.appColors.transparent,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: isSelected
                            ? context.appColors.buttonGradientStart
                            : context.appColors.white.withValues(alpha: 0.1),
                        width: 1.r,
                      ),
                    ),
                    child: CommonText(
                      cat,
                      fontSize: 14,
                      color: isSelected ? context.appColors.buttonGradientStart : context.appColors.white,
                    ),
                  ),
                );
              });
            }).toList(),
          ),
          SizedBox(height: 24.h),
          CommonTextField(
            controller: controller.aboutController,
            label: AppString.aboutLabel,
            hint: AppString.aboutHint,
            maxLines: 5,
            onChanged: (v) => controller.about.value = v,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(AppString.whenAndWhere,
              fontSize: 18, fontWeight: FontWeight.bold, color: context.appColors.white),
          CommonText(AppString.whenAndWhereSubtitle,
              fontSize: 13, color: context.appColors.textSecondary),
          SizedBox(height: 24.h),
          CommonTextField(
            controller: controller.dateController,
            label: AppString.dateLabel,
            hint: 'Select date',
            readOnly: true,
            suffixIcon: Icons.calendar_month_outlined,
            onTap: () async {
              final now = DateTime.now();
              final picked = await CommonDatePicker.show(
                context: context,
                initialDate: controller.date.value.isNotEmpty
                    ? DateTime.tryParse(controller.date.value) ?? now
                    : now,
                minimumDate: DateTime(now.year, now.month, now.day),
                title: 'Select Date',
              );
              if (picked != null) {
                final formattedDate = DateFormatter.apiDate(picked);
                controller.date.value = formattedDate;
                controller.dateController.text = formattedDate;
              }
            },
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: controller.startTimeController,
                  label: AppString.startsLabel,
                  hint: 'Select time',
                  readOnly: true,
                  onTap: () async {
                    final initialTime = _parseTime(controller.startTime.value) ?? TimeOfDay.now();
                    final picked = await CommonTimePicker.show(
                      context: context,
                      initialTime: initialTime,
                      title: 'Select Start Time',
                    );
                    if (picked != null) {
                      final now = DateTime.now();
                      final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
                      final formatted = DateFormatter.time(dt);
                      controller.startTime.value = formatted;
                      controller.startTimeController.text = formatted;
                    }
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CommonTextField(
                  controller: controller.endTimeController,
                  label: AppString.endsLabel,
                  hint: 'Select time',
                  readOnly: true,
                  onTap: () async {
                    final initialTime = _parseTime(controller.endTime.value) ?? TimeOfDay.now();
                    final picked = await CommonTimePicker.show(
                      context: context,
                      initialTime: initialTime,
                      title: 'Select End Time',
                    );
                    if (picked != null) {
                      final now = DateTime.now();
                      final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
                      final formatted = DateFormatter.time(dt);
                      controller.endTime.value = formatted;
                      controller.endTimeController.text = formatted;
                    }
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: controller.cityController,
                  label: AppString.cityLabel,
                  onChanged: (v) => controller.city.value = v,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CommonTextField(
                  controller: controller.countryController,
                  label: AppString.countryLabel,
                  readOnly: true,
                  suffixIcon: Icons.keyboard_arrow_down,
                  onTap: () async {
                    final picked = await CommonCountryPicker.show(
                      context: context,
                      title: 'Select Country',
                    );
                    if (picked != null) {
                      controller.country.value = picked.name;
                      controller.countryController.text = picked.name;
                    }
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          CommonTextField(
            controller: controller.meetingPointController,
            label: AppString.meetingPointLabel,
            hint: 'Nyhavn harbour, by the yellow houses',
            onChanged: (v) => controller.meetingPoint.value = v,
          ),
          SizedBox(height: 20.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: const CommonImage(
              src: 'https://api.mapbox.com/styles/v1/mapbox/dark-v10/static/12.56,55.67,13,0/600x300?access_token=pk.placeholder',
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(height: 24.h),
          CommonTextField(
            controller: controller.maxJoinController,
            label: AppString.howManyCanJoinLabel,
            onChanged: (v) => controller.maxJoin.value = v,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildStep3(BuildContext context) {
    final languages = ['English', 'Danish', 'Swedish', 'Norwegian', 'German', 'Dutch', 'Spanish', 'French', 'Italian', 'Polish', 'Arabic', 'Portuguese', 'Hindi', 'Mandarin', 'Japanese', 'Korean', 'Russian', 'Turkish', 'Greek', 'Other'];
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(AppString.coverPhoto,
              fontSize: 14, fontWeight: FontWeight.w600, color: context.appColors.white),
          CommonText(AppString.coverPhotoSubtitle,
              fontSize: 12, color: context.appColors.textSecondary),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              height: 160.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.appColors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                   const CommonImage(src: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=800', fit: BoxFit.cover, width: double.infinity,),
                   Positioned(
                     top: 10.h, right: 10.w,
                     child: Container(
                       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                       decoration: BoxDecoration(
                         color: Colors.white.withValues(alpha: 0.92),
                         borderRadius: BorderRadius.circular(20.r),
                       ),
                       child: CommonText(
                         AppString.remove,
                         color: context.appColors.text,
                         fontSize: 12,
                         fontWeight: FontWeight.bold,
                       ),
                     ),
                   )
                ],
              )
            ),
          ),
          SizedBox(height: 24.h),
          CommonText(AppString.languagesLabel,
              fontSize: 14, fontWeight: FontWeight.w600, color: context.appColors.white),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 12.h,
            children: languages.map((lang) {
              return Obx(() {
                final isSelected = controller.selectedLanguages.contains(lang);
                return GestureDetector(
                  onTap: () => controller.toggleLanguage(lang),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.appColors.buttonGradientStart.withValues(alpha: 0.1)
                          : context.appColors.transparent,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: isSelected
                            ? context.appColors.buttonGradientStart
                            : context.appColors.white.withValues(alpha: 0.1),
                        width: 1.r,
                      ),
                    ),
                    child: CommonText(
                      lang,
                      fontSize: 14,
                      color: isSelected ? context.appColors.buttonGradientStart : context.appColors.white,
                    ),
                  ),
                );
              });
            }).toList(),
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: controller.minAgeController,
                  label: AppString.minAge,
                  onChanged: (v) => controller.minAge.value = v,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CommonTextField(
                  controller: controller.maxAgeController,
                  label: AppString.maxAge,
                  onChanged: (v) => controller.maxAge.value = v,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          _buildSwitchRow(context, 
              title: AppString.paidTickets, 
              subtitle: AppString.paidTicketsSubtitle, 
              value: controller.isPaid
          ),
          SizedBox(height: 16.h),
          _buildSwitchRow(context, 
              title: AppString.openToJoin, 
              subtitle: AppString.openToJoinSubtitle, 
              value: controller.isOpenToJoin
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow(BuildContext context, {required String title, required String subtitle, required RxBool value}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonText(title, fontSize: 14, fontWeight: FontWeight.w600, color: context.appColors.white),
              CommonText(subtitle, fontSize: 12, color: context.appColors.textSecondary),
            ],
          ),
        ),
        Obx(() => CommonSwitch(
          value: value.value,
          onChanged: (v) => value.value = v,
        )),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      child: Row(
        children: [
          Expanded(
            child: Obx(() {
              final isFirstStep = controller.currentStep.value == 1;
              return CommonButton(
                titleText: isFirstStep ? AppString.cancel : AppString.back,
                buttonColor: context.appColors.transparent,
                borderColor: context.appColors.white.withValues(alpha: 0.1),
                border: true,
                onTap: () {
                  if (isFirstStep) {
                    Get.back<void>();
                  } else {
                    controller.previousStep();
                  }
                },
              );
            }),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Obx(() {
              final isLastStep = controller.currentStep.value == 3;
              String text = AppString.next;
              if (isLastStep) {
                text = controller.isEditMode.value ? AppString.update : AppString.publish;
              }
              return CommonButton(
                titleText: text,
                onTap: () {
                  if (isLastStep) {
                    controller.publish();
                  } else {
                    controller.nextStep();
                  }
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  TimeOfDay? _parseTime(String timeStr) {
    if (timeStr.isEmpty) return null;
    try {
      final parsed = DateFormat.jm().parse(timeStr);
      return TimeOfDay.fromDateTime(parsed);
    } catch (e) {
      try {
        final parts = timeStr.split(':');
        if (parts.length == 2) {
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          return TimeOfDay(hour: hour, minute: minute);
        }
      } catch (_) {}
    }
    return null;
  }
}
