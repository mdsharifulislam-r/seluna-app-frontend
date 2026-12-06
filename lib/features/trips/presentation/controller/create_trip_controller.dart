import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/component/pickers/common_date_picker.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/repositories/trip_repository.dart';
import 'package:travel_seluna_app/features/trips/presentation/controller/trips_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class CreateTripController extends GetxController {
  final currentStep = 1.obs;
  final totalSteps = 4;
  final isPickingPhoto = false.obs;

  final formKey = GlobalKey<FormState>();

  // Step 1: Where & when?
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();

  final rxCity = ''.obs;
  final rxCountry = ''.obs;
  final Rxn<DateTime> startDate = Rxn<DateTime>();
  final Rxn<DateTime> endDate = Rxn<DateTime>();

  // Step 2: Travel style
  final RxList<String> selectedTravelStyles = <String>[].obs;
  final List<String> travelStyles = [
    AppString.styleLuxury,
    AppString.styleBudget,
    AppString.styleBackpacking,
    AppString.styleCityBreak,
    AppString.interestBeach, // "Beach" used as style
    AppString.interestWellness, // "Wellness" used as style
    AppString.interestAdventure, // "Adventure" used as style
    AppString.styleCultural,
    AppString.styleDigitalNomad,
  ];

  // Step 3: What are you looking for?
  final RxList<String> selectedLookingFor = <String>[].obs;
  final List<String> lookingForOptions = [
    AppString.interestCoffee,
    AppString.interestBrunch,
    AppString.interestDinner,
    AppString.interestBeach,
    AppString.interestNightlife,
    AppString.interestCoworking,
    AppString.interestSightseeing,
    AppString.interestHiking,
    AppString.interestShopping,
    AppString.interestMuseums,
    AppString.interestYoga,
    AppString.interestCulture,
    'Travel Friend',
  ];

  // Step 4: Almost done
  final tripNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rxn<File> coverPhoto = Rxn<File>();
  final RxBool isPublic = true.obs;

  bool get isStepValid {
    if (currentStep.value == 1) {
      return rxCity.value.isNotEmpty &&
          rxCountry.value.isNotEmpty &&
          startDate.value != null &&
          endDate.value != null;
    } else if (currentStep.value == 2) {
      return selectedTravelStyles.isNotEmpty;
    } else if (currentStep.value == 3) {
      return selectedLookingFor.isNotEmpty;
    } else if (currentStep.value == 4) {
      // Step 4 is optional, but we can return true
      return true;
    }
    return true;
  }

  final List<String> countries = [
    'Portugal',
    'Spain',
    'France',
    'Italy',
    'Germany',
    'United Kingdom',
    'United States',
    'Canada',
    'Australia',
    'Japan',
  ];

  void setCountry(String? value) {
    if (value != null) {
      countryController.text = value;
      rxCountry.value = value;
    }
  }

  void toggleTravelStyle(String style) {
    if (selectedTravelStyles.contains(style)) {
      selectedTravelStyles.remove(style);
    } else {
      selectedTravelStyles.add(style);
    }
  }

  void toggleLookingFor(String option) {
    if (selectedLookingFor.contains(option)) {
      selectedLookingFor.remove(option);
    } else {
      selectedLookingFor.add(option);
    }
  }

  void togglePublic(bool? value) {
    if (value != null) {
      isPublic.value = value;
    }
  }

  Future<void> pickCoverPhoto() async {
    if (isPickingPhoto.value) return;
    isPickingPhoto.value = true;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        coverPhoto.value = File(image.path);
      }
    } finally {
      isPickingPhoto.value = false;
    }
  }

  Future<void> completeCreation() async {
    if (coverPhoto.value == null) {
      CommonSnackbar.showError(
        title: "Cover Photo Required",
        message: "Please select a cover photo for your trip.",
      );
      return;
    }

    final name = tripNameController.text.trim().isNotEmpty
        ? tripNameController.text.trim()
        : 'Trip to ${cityController.text.trim()}';
    final desc = descriptionController.text.trim().isNotEmpty
        ? descriptionController.text.trim()
        : 'Exploring ${cityController.text.trim()}';
    final sDate = startDateController.text.trim();
    final eDate = endDateController.text.trim();
    final styles = selectedTravelStyles.isNotEmpty
        ? selectedTravelStyles.toList()
        : ['City Break'];
    final looking = selectedLookingFor.isNotEmpty
        ? selectedLookingFor.toList()
        : ['Culture'];

    try {
      final tripRepo = Get.find<TripRepository>();
      final createdTrip = await tripRepo.createTrip(
        name: name,
        description: desc,
        city: cityController.text.trim(),
        country: countryController.text.trim(),
        startDate: sDate,
        endDate: eDate,
        travelType: styles,
        lookingFor: looking,
        isPublic: isPublic.value,
        coverImage: coverPhoto.value!,
      );

      final tripsController = Get.find<TripsController>();
      tripsController.loadTripsData();

      Get.toNamed(AppRoutes.tripCreatedSuccess, arguments: cityController.text);
    } catch (e) {
      CommonSnackbar.showError(
        title: "Trip Creation Failed",
        message: e.toString(),
      );
    }
  }

  Future<void> selectDate(BuildContext context, bool isStartDate) async {
    // Normalize to the start of the day to avoid microsecond precision mismatches with minimumDate
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    
    final DateTime? picked = await CommonDatePicker.show(
      context: context,
      initialDate: isStartDate 
          ? (startDate.value ?? now) 
          : (endDate.value ?? (startDate.value ?? now)),
      // Set minimumDate to the start of today for start date, or the selected start date
      minimumDate: isStartDate ? today : (startDate.value ?? today),
      title: isStartDate ? AppString.startDate : AppString.endDate,
    );
    
    if (picked != null) {
      if (isStartDate) {
        startDate.value = picked;
        startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
        // Reset end date if it's before new start date
        if (endDate.value != null && endDate.value!.isBefore(picked)) {
          endDate.value = null;
          endDateController.clear();
        }
      } else {
        endDate.value = picked;
        endDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      }
    }
  }

  void nextStep() {
    if (formKey.currentState?.validate() ?? false) {
      if (currentStep.value < totalSteps) {
        currentStep.value++;
      } else {
        completeCreation();
      }
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    } else {
      Get.back();
    }
  }

  @override
  void onClose() {
    cityController.dispose();
    countryController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    tripNameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
