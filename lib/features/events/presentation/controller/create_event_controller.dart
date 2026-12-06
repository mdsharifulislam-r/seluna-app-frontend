import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/data/repositories/event_repository.dart';
import 'package:travel_seluna_app/features/events/presentation/controller/events_controller.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class CreateEventController extends BaseController {
  final EventRepository _eventRepository = Get.find<EventRepository>();
  final ImagePicker _picker = ImagePicker();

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
  final Rxn<File> coverImageFile = Rxn<File>();
  final RxList<String> selectedLanguages = <String>['English'].obs;
  final RxString minAge = '18'.obs;
  final RxString maxAge = 'Any'.obs;
  final RxBool isPaid = false.obs;
  final RxBool isOpenToJoin = true.obs;

  Future<void> pickCoverImage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file != null) {
        coverImageFile.value = File(file.path);
        coverPhoto.value = file.path;
      }
    } catch (e) {
      debugPrint("Error picking cover photo: $e");
    }
  }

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

      if (event.location.contains(',')) {
        final parts = event.location.split(',');
        city.value = parts[0].trim();
        country.value = parts[1].trim();
      } else {
        city.value = event.location;
        country.value = 'Denmark';
      }

      meetingPoint.value = event.meetingPoint ?? event.fullAddress ?? '';
      maxJoin.value = event.maxAttendees?.toString() ?? '8';
      selectedLanguages.assignAll(event.languages.isNotEmpty ? event.languages : ['English']);

      startTime.value = event.startTime ?? '';
      endTime.value = event.endTime ?? '';
      coverPhoto.value = event.imageUrl;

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
    coverPhoto.value = '';
    coverImageFile.value = null;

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

  Future<void> publish() async {
    if (titleController.text.trim().isEmpty) {
      CommonSnackbar.showError(title: "Required", message: "Title is required");
      return;
    }

    final cat = selectedCategory.value.isNotEmpty
        ? selectedCategory.value.toUpperCase()
        : 'COFFEE';

    try {
      await runWithLoading(() async {
        if (isEditMode.value && eventId != null) {
          await _eventRepository.updateEvent(
            eventId!,
            title: titleController.text.trim(),
            category: cat,
            about: aboutController.text.trim(),
            date: dateController.text.trim().isNotEmpty
                ? dateController.text.trim()
                : DateTime.now().toIso8601String().split('T').first,
            startTime: startTimeController.text.trim().isNotEmpty
                ? startTimeController.text.trim()
                : '10:00 AM',
            endTime: endTimeController.text.trim().isNotEmpty
                ? endTimeController.text.trim()
                : '11:30 AM',
            city: cityController.text.trim(),
            country: countryController.text.trim(),
            maxJoiners: int.tryParse(maxJoinController.text.trim()) ?? 8,
            languages: selectedLanguages.toList(),
            meetingPoint: meetingPointController.text.trim(),
            coverImage: coverImageFile.value,
          );
          CommonSnackbar.showSuccess(
            title: "Success",
            message: "Event updated successfully",
          );
        } else {
          await _eventRepository.createEvent(
            title: titleController.text.trim(),
            category: cat,
            about: aboutController.text.trim(),
            date: dateController.text.trim().isNotEmpty
                ? dateController.text.trim()
                : DateTime.now().toIso8601String().split('T').first,
            startTime: startTimeController.text.trim().isNotEmpty
                ? startTimeController.text.trim()
                : '10:00 AM',
            endTime: endTimeController.text.trim().isNotEmpty
                ? endTimeController.text.trim()
                : '11:30 AM',
            city: cityController.text.trim(),
            country: countryController.text.trim(),
            maxJoiners: int.tryParse(maxJoinController.text.trim()) ?? 8,
            languages: selectedLanguages.toList(),
            isPaid: isPaid.value,
            openToJoin: isOpenToJoin.value,
            meetingPoint: meetingPointController.text.trim(),
            coverImage: coverImageFile.value,
          );
          CommonSnackbar.showSuccess(
            title: "Success",
            message: "Event published successfully",
          );
        }

        if (Get.isRegistered<EventsController>()) {
          Get.find<EventsController>().loadEvents();
        }
        Get.back();
      });
    } catch (e) {
      CommonSnackbar.showError(
        title: "Submission Error",
        message: e.toString(),
      );
    }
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
