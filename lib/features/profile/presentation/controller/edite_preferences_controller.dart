import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class EditePreferencesController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();

  // Available options
  final List<String> languages = [
    'English', 'Danish', 'Swedish', 'Norwegian',
    'German', 'Dutch', 'Spanish', 'French',
    'Italian', 'Polish', 'Arabic', 'Portuguese',
    'Hindi', 'Mandarin', 'Japanese', 'Korean',
    'Russian', 'Turkish', 'Greek', 'Other'
  ];

  final List<String> travelStyles = [
    'Luxury', 'Budget', 'Backpacking',
    'City Break', 'Beach', 'Wellness',
    'Adventure', 'Cultural', 'Digital Nomad'
  ];

  final List<String> interests = [
    'Beach', 'Cafes', 'Restaurants', 'Nightlife',
    'Shopping', 'Hiking', 'Yoga', 'Wellness',
    'Coworking', 'Culture', 'Food', 'Adventure',
    'Photography', 'Wine', 'Relaxation'
  ];

  // Selected reactive states
  final RxList<String> selectedLanguages = <String>[].obs;
  final RxList<String> selectedTravelStyles = <String>[].obs;
  final RxList<String> selectedInterests = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadPreferences();
    _fetchRemotePreferences();
  }

  void _loadPreferences() {
    final savedLang = _storage.getString('preferences_languages');
    final savedStyles = _storage.getString('preferences_travel_styles');
    final savedInterests = _storage.getString('preferences_interests');

    if (savedLang != null && savedLang.isNotEmpty) {
      selectedLanguages.assignAll(savedLang.split(','));
    } else {
      selectedLanguages.assignAll(['English', 'Danish', 'Swedish']);
    }

    if (savedStyles != null && savedStyles.isNotEmpty) {
      selectedTravelStyles.assignAll(savedStyles.split(','));
    } else {
      selectedTravelStyles.assignAll(['Wellness', 'Adventure']);
    }

    if (savedInterests != null && savedInterests.isNotEmpty) {
      selectedInterests.assignAll(savedInterests.split(','));
    } else {
      selectedInterests.assignAll(['Cafes', 'Yoga', 'Culture', 'Photography']);
    }
  }

  Future<void> _fetchRemotePreferences() async {
    try {
      final profile = await _profileRepository.getProfile();
      if (profile.languages.isNotEmpty) {
        selectedLanguages.assignAll(profile.languages);
      }
      if (profile.interests.isNotEmpty) {
        selectedInterests.assignAll(profile.interests);
      }
      if (profile.travelStyles.isNotEmpty) {
        selectedTravelStyles.assignAll(profile.travelStyles);
      }
    } catch (e) {
      debugPrint('Failed to fetch remote preferences: $e');
    }
  }

  void toggleLanguage(String language) {
    if (selectedLanguages.contains(language)) {
      selectedLanguages.remove(language);
    } else {
      selectedLanguages.add(language);
    }
  }

  void toggleTravelStyle(String style) {
    if (selectedTravelStyles.contains(style)) {
      selectedTravelStyles.remove(style);
    } else {
      selectedTravelStyles.add(style);
    }
  }

  void toggleInterest(String interest) {
    if (selectedInterests.contains(interest)) {
      selectedInterests.remove(interest);
    } else {
      selectedInterests.add(interest);
    }
  }

  Future<void> savePreferences() async {
    _storage.setString('preferences_languages', selectedLanguages.join(','));
    _storage.setString('preferences_travel_styles', selectedTravelStyles.join(','));
    _storage.setString('preferences_interests', selectedInterests.join(','));

    setLoading(true);
    try {
      await _profileRepository.updateProfile(
        data: {
          'location_visibility': _storage.getString('privacy_location_visibility') ?? 'Show exact city',
          'languages': selectedLanguages.toList(),
          'interests': selectedInterests.toList(),
          'travel_styles': selectedTravelStyles.toList(),
        },
      );
    } catch (e) {
      debugPrint('Failed to sync preferences remotely: $e');
    } finally {
      setLoading(false);
    }

    Get.back<void>();

    CommonSnackbar.showSuccess(
      title: "Success",
      message: "Preferences updated successfully",
    );
  }
}
