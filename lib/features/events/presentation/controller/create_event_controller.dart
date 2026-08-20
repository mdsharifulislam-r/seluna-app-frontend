import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class CreateEventController extends BaseController {
  final RxInt currentStep = 1.obs;
  final RxBool isEditMode = false.obs;
  String? eventId;
  bool _isInitialized = false;

  // Controllers for text fields
  final titleController = TextEditingController();
  final aboutController = TextEditingController();
  final dateController = TextEditingController();
  final startTimeController = TextEditingController();
  final endTimeController = TextEditingController();
  final cityController = TextEditingController(text: 'Copenhagen');
  final countryController = TextEditingController(text: 'Denmark');
  final meetingPointController = TextEditingController();
  final maxJoinController = TextEditingController(text: '8');
  final minAgeController = TextEditingController(text: '18');
  final maxAgeController = TextEditingController(text: 'Any');

  // Step 1
  final RxString title = ''.obs;
  final RxString selectedCategory = ''.obs;
  final RxString about = ''.obs;

  // Step 2
  final RxString date = ''.obs;
  final RxString startTime = ''.obs;
  final RxString endTime = ''.obs;
  final RxString city = 'Copenhagen'.obs;
  final RxString country = 'Denmark'.obs;
  final RxString meetingPoint = ''.obs;
  final RxString maxJoin = '8'.obs;

  // Step 3
  final RxString coverPhoto = ''.obs;
  final RxList<String> selectedLanguages = <String>['English'].obs;
  final RxString minAge = '18'.obs;
  final RxString maxAge = 'Any'.obs;
  final RxBool isPaid = false.obs;
  final RxBool isOpenToJoin = true.obs;

  void nextStep() {
    if (currentStep.value < 3) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  void init(EventModel? event) {
    if (_isInitialized) return;
    _isInitialized = true;

    if (event != null) {
      isEditMode.value = true;
      eventId = event.id;
      title.value = event.title;
      selectedCategory.value = event.category.toUpperCase();
      about.value = event.description;
      date.value = event.date;
      
      // Parse location into city and country if comma-separated
      if (event.location.contains(',')) {
        final parts = event.location.split(',');
        city.value = parts[0].trim();
        country.value = parts[1].trim();
      } else {
        city.value = event.location;
        country.value = 'Denmark';
      }

      meetingPoint.value = event.fullAddress ?? '';
      maxJoin.value = event.maxAttendees?.toString() ?? '8';
      selectedLanguages.assignAll(event.languages);

      // Parse time range if needed
      if (event.timeRange != null && event.timeRange!.isNotEmpty) {
        final times = event.timeRange!.split(RegExp(r'\s*[\u2013-]\s*'));
        if (times.length == 2) {
          startTime.value = times[0].trim();
          endTime.value = times[1].trim();
        } else {
          startTime.value = event.timeRange!;
          endTime.value = '';
        }
      } else {
        startTime.value = '';
        endTime.value = '';
      }

      // Populate text controllers
      titleController.text = title.value;
      aboutController.text = about.value;
      dateController.text = date.value;
      startTimeController.text = startTime.value;
      endTimeController.text = endTime.value;
      cityController.text = city.value;
      countryController.text = country.value;
      meetingPointController.text = meetingPoint.value;
      maxJoinController.text = maxJoin.value;
      minAgeController.text = minAge.value;
      maxAgeController.text = maxAge.value;
    } else {
      isEditMode.value = false;
      currentStep.value = 1;
      _resetFields();
    }
  }

  void _resetFields() {
    title.value = '';
    selectedCategory.value = '';
    about.value = '';
    date.value = '';
    startTime.value = '';
    endTime.value = '';
    meetingPoint.value = '';
    city.value = 'Copenhagen';
    country.value = 'Denmark';
    maxJoin.value = '8';
    minAge.value = '18';
    maxAge.value = 'Any';
    isPaid.value = false;
    isOpenToJoin.value = true;

    titleController.clear();
    aboutController.clear();
    dateController.clear();
    startTimeController.clear();
    endTimeController.clear();
    cityController.text = 'Copenhagen';
    countryController.text = 'Denmark';
    meetingPointController.clear();
    maxJoinController.text = '8';
    minAgeController.text = '18';
    maxAgeController.text = 'Any';
  }

  void toggleCategory(String cat) {
    selectedCategory.value = cat;
  }

  void toggleLanguage(String lang) {
    if (selectedLanguages.contains(lang)) {
      selectedLanguages.remove(lang);
    } else {
      selectedLanguages.add(lang);
    }
  }
  
  void publish() {
     // Logic to create or update event
     Get.back<void>();
  }

  @override
  void onClose() {
    titleController.dispose();
    aboutController.dispose();
    dateController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    cityController.dispose();
    countryController.dispose();
    meetingPointController.dispose();
    maxJoinController.dispose();
    minAgeController.dispose();
    maxAgeController.dispose();
    super.onClose();
  }
}

