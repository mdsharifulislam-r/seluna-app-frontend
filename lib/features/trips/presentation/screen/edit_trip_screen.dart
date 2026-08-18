import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/trips_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class EditTripScreen extends StatefulWidget {
  const EditTripScreen({super.key});

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
  final controller = Get.find<TripsController>();

  late TextEditingController _titleController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _descController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;

  String _selectedTravelStyle = 'wellness';
  bool _isPublic = true;
  String _coverImage = '';
  String _originalTitle = '';

  final List<String> _allLookingForTags = [
    'Coffee',
    'Brunch',
    'Dinner',
    'Beach',
    'Nightlife',
    'Coworking',
    'Sightseeing',
    'Hiking',
    'Shopping',
    'Museums',
    'Yoga',
    'Culture',
    'Travel Friend',
  ];

  final List<String> _travelStyles = [
    'wellness',
    'adventure',
    'city break',
    'romantic',
    'urban',
    'backpacking',
    'luxury',
  ];

  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    final trip = controller.selectedTrip;

    _originalTitle = (trip['title'] as String?) ?? '';
    _titleController = TextEditingController(text: _originalTitle);
    _descController = TextEditingController(text: (trip['description'] as String?) ?? '');
    _coverImage = (trip['image'] as String?) ?? '';

    // Split location into city/country
    final location = (trip['location'] as String?) ?? '';
    final parts = location.split(', ');
    _cityController = TextEditingController(text: parts.isNotEmpty ? parts[0] : '');
    _countryController = TextEditingController(text: parts.length > 1 ? parts[1] : '');

    // Split dates into start/end
    final dates = (trip['dates'] as String?) ?? '';
    final dateParts = dates.split(' – ');
    _startDateController = TextEditingController(text: dateParts.isNotEmpty ? dateParts[0] : '');
    _endDateController = TextEditingController(text: dateParts.length > 1 ? dateParts[1] : '');

    // Travel style
    final style = ((trip['travelStyle'] as String?) ?? '').toLowerCase();
    _selectedTravelStyle = _travelStyles.firstWhere(
      (s) => style.contains(s),
      orElse: () => 'wellness',
    );

    // Looking for tags
    final lookingFor = trip['lookingFor'] as List<dynamic>?;
    _selectedTags = lookingFor?.map((e) => e.toString()).toList() ?? [];

    _isPublic = ((trip['privacy'] as String?) ?? '').toLowerCase().contains('public');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _descController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Edit Trip',
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trip Name
                    _buildLabel(context, 'Trip name'),
                    SizedBox(height: 8.h),
                    CommonTextField(
                      hint: 'Enter trip name',
                      controller: _titleController,
                      borderRadius: 12.0,
                      fillColor: context.appColors.white.withValues(alpha: 0.04),
                      borderColor: context.appColors.white.withValues(alpha: 0.08),
                      focusBorderColor: context.appColors.buttonGradientStart,
                      textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                    ),
                    SizedBox(height: 20.h),

                    // City and Country row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'City *'),
                              SizedBox(height: 8.h),
                              CommonTextField(
                                hint: 'City',
                                controller: _cityController,
                                borderRadius: 12.0,
                                fillColor: context.appColors.white.withValues(alpha: 0.04),
                                borderColor: context.appColors.white.withValues(alpha: 0.08),
                                focusBorderColor: context.appColors.buttonGradientStart,
                                textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Country *'),
                              SizedBox(height: 8.h),
                              GestureDetector(
                                onTap: () => _showCountryPicker(context),
                                child: Container(
                                  height: 48.h,
                                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                                  decoration: BoxDecoration(
                                    color: context.appColors.white.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: context.appColors.white.withValues(alpha: 0.08),
                                      width: 1.r,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: CommonText(
                                          _countryController.text.isNotEmpty
                                              ? _countryController.text
                                              : 'Select',
                                          color: _countryController.text.isNotEmpty
                                              ? context.appColors.white
                                              : context.appColors.textSecondary.withValues(alpha: 0.4),
                                          fontSize: 14,
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: context.appColors.textSecondary.withValues(alpha: 0.5),
                                        size: 20.r,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),

                    // Start date and End date row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Start date *'),
                              SizedBox(height: 8.h),
                              GestureDetector(
                                onTap: () => _pickDate(context, _startDateController),
                                child: AbsorbPointer(
                                  child: CommonTextField(
                                    hint: 'Select',
                                    controller: _startDateController,
                                    readOnly: true,
                                    borderRadius: 12.0,
                                    fillColor: context.appColors.white.withValues(alpha: 0.04),
                                    borderColor: context.appColors.white.withValues(alpha: 0.08),
                                    focusBorderColor: context.appColors.buttonGradientStart,
                                    textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'End date *'),
                              SizedBox(height: 8.h),
                              GestureDetector(
                                onTap: () => _pickDate(context, _endDateController),
                                child: AbsorbPointer(
                                  child: CommonTextField(
                                    hint: 'Select',
                                    controller: _endDateController,
                                    readOnly: true,
                                    borderRadius: 12.0,
                                    fillColor: context.appColors.white.withValues(alpha: 0.04),
                                    borderColor: context.appColors.white.withValues(alpha: 0.08),
                                    focusBorderColor: context.appColors.buttonGradientStart,
                                    textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),

                    // Travel Style dropdown
                    _buildLabel(context, 'Travel style *'),
                    SizedBox(height: 8.h),
                    GestureDetector(
                      onTap: () => _showTravelStylePicker(context),
                      child: Container(
                        height: 48.h,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        decoration: BoxDecoration(
                          color: context.appColors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: context.appColors.white.withValues(alpha: 0.08),
                            width: 1.r,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CommonText(
                              _selectedTravelStyle,
                              color: context.appColors.white,
                              fontSize: 14,
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: context.appColors.textSecondary.withValues(alpha: 0.5),
                              size: 20.r,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Looking For chips
                    _buildLabel(context, 'Looking for'),
                    SizedBox(height: 12.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 10.h,
                      children: _allLookingForTags.map((tag) {
                        final isSelected = _selectedTags.contains(tag);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedTags.remove(tag);
                              } else {
                                _selectedTags.add(tag);
                              }
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.appColors.white.withValues(alpha: 0.15)
                                  : context.appColors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: isSelected
                                    ? context.appColors.white.withValues(alpha: 0.3)
                                    : context.appColors.white.withValues(alpha: 0.08),
                                width: 1.r,
                              ),
                            ),
                            child: CommonText(
                              tag,
                              color: isSelected
                                  ? context.appColors.white
                                  : context.appColors.white.withValues(alpha: 0.6),
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 24.h),

                    // Description
                    _buildLabel(context, 'Description'),
                    SizedBox(height: 8.h),
                    CommonTextField(
                      hint: 'Tell others about your trip...',
                      controller: _descController,
                      maxLines: 4,
                      borderRadius: 12.0,
                      fillColor: context.appColors.white.withValues(alpha: 0.04),
                      borderColor: context.appColors.white.withValues(alpha: 0.08),
                      focusBorderColor: context.appColors.buttonGradientStart,
                      textStyle: TextStyle(color: context.appColors.white, fontSize: 14.sp),
                    ),
                    SizedBox(height: 24.h),

                    // Cover Photo
                    _buildLabel(context, 'Cover photo'),
                    SizedBox(height: 12.h),
                    if (_coverImage.isNotEmpty)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16.r),
                            child: Image.network(
                              _coverImage,
                              width: double.infinity,
                              height: 160.h,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: double.infinity,
                                height: 160.h,
                                decoration: BoxDecoration(
                                  color: context.appColors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Icon(
                                  Icons.image_outlined,
                                  color: context.appColors.textSecondary.withValues(alpha: 0.3),
                                  size: 40.r,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8.r,
                            right: 8.r,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _coverImage = '';
                                });
                              },
                              child: Container(
                                width: 28.r,
                                height: 28.r,
                                decoration: BoxDecoration(
                                  color: context.appColors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: context.appColors.white,
                                  size: 16.r,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          // Placeholder for image picker
                        },
                        child: Container(
                          width: double.infinity,
                          height: 120.h,
                          decoration: BoxDecoration(
                            color: context.appColors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: context.appColors.white.withValues(alpha: 0.08),
                              width: 1.r,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                color: context.appColors.textSecondary.withValues(alpha: 0.4),
                                size: 32.r,
                              ),
                              SizedBox(height: 8.h),
                              CommonText(
                                'Add cover photo',
                                color: context.appColors.textSecondary.withValues(alpha: 0.4),
                                fontSize: 13,
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 20.h),

                    // Public Trip Toggle
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        color: context.appColors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: context.appColors.white.withValues(alpha: 0.06),
                          width: 1.r,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CommonText(
                                  'Public trip',
                                  color: context.appColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 2.h),
                                CommonText(
                                  'Visible to the community',
                                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                                  fontSize: 12,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPublic,
                            onChanged: (val) {
                              setState(() {
                                _isPublic = val;
                              });
                            },
                            activeThumbColor: context.appColors.buttonGradientStart,
                            activeTrackColor: context.appColors.buttonGradientStart.withValues(alpha: 0.3),
                            inactiveThumbColor: context.appColors.textSecondary,
                            inactiveTrackColor: context.appColors.white.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),

            // Bottom Action Buttons
            Container(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                bottom: 24.h + MediaQuery.of(context).padding.bottom,
                top: 14.h,
              ),
              decoration: BoxDecoration(
                color: context.appColors.primaryColor,
                border: Border(
                  top: BorderSide(
                    color: context.appColors.white.withValues(alpha: 0.05),
                    width: 1.r,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Cancel Button
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          color: context.appColors.white.withValues(alpha: 0.06),
                          border: Border.all(
                            color: context.appColors.white.withValues(alpha: 0.1),
                            width: 1.r,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: CommonText(
                          'Cancel',
                          color: context.appColors.white.withValues(alpha: 0.7),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Save Button
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: _saveTrip,
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          gradient: LinearGradient(
                            colors: [
                              context.appColors.buttonGradientStart,
                              context.appColors.buttonGradientEnd,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: CommonText(
                          'Save trip',
                          color: context.appColors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return CommonText(
      text,
      color: context.appColors.white.withValues(alpha: 0.8),
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
  }

  void _pickDate(BuildContext context, TextEditingController dateController) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.dark(
              primary: context.appColors.buttonGradientStart,
              surface: context.appColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      setState(() {
        dateController.text = '${months[picked.month - 1]} ${picked.day}, ${picked.year}';
      });
    }
  }

  void _showCountryPicker(BuildContext context) {
    final countries = [
      'Indonesia', 'Portugal', 'France', 'Japan', 'Italy',
      'Spain', 'Thailand', 'Greece', 'Australia', 'Germany',
      'United Kingdom', 'United States', 'Brazil', 'Mexico', 'Canada',
    ];

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonText(
              'Select Country',
              color: context.appColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 16.h),
            ...countries.map((country) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _countryController.text = country;
                  });
                  Get.back();
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  color: context.appColors.transparent,
                  child: CommonText(
                    country,
                    color: context.appColors.white.withValues(alpha: 0.8),
                    fontSize: 15,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showTravelStylePicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: context.appColors.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonText(
              'Select Travel Style',
              color: context.appColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 16.h),
            ..._travelStyles.map((style) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTravelStyle = style;
                  });
                  Get.back();
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  color: context.appColors.transparent,
                  child: CommonText(
                    style[0].toUpperCase() + style.substring(1),
                    color: context.appColors.white.withValues(alpha: 0.8),
                    fontSize: 15,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _saveTrip() {
    final newTitle = _titleController.text.trim();
    final newDesc = _descController.text.trim();
    final startDate = _startDateController.text.trim();
    final endDate = _endDateController.text.trim();
    final newDates = startDate.isNotEmpty && endDate.isNotEmpty
        ? '$startDate – $endDate'
        : startDate.isNotEmpty
            ? startDate
            : '';
    final newLocation = '${_cityController.text.trim()}, ${_countryController.text.trim()}';

    if (newTitle.isNotEmpty) {
      // Update basic fields
      controller.updateTrip(_originalTitle, newTitle, newDesc, newDates);

      // Update additional fields
      controller.selectedTrip['location'] = newLocation;
      controller.selectedTrip['travelStyle'] = '${_selectedTravelStyle[0].toUpperCase()}${_selectedTravelStyle.substring(1)} Travel Style';
      controller.selectedTrip['lookingFor'] = _selectedTags;
      controller.selectedTrip['privacy'] = _isPublic ? 'Public trip' : 'Private trip';
      if (_coverImage.isNotEmpty) {
        controller.selectedTrip['image'] = _coverImage;
      }
      controller.selectedTrip.refresh();

      Get.back();
      Get.snackbar(
        'Success',
        'Trip details updated successfully.',
        backgroundColor: context.appColors.black.withValues(alpha: 0.8),
        colorText: context.appColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
