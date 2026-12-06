import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class EditPrivacyController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();

  // Location Visibility Options
  final String locationExact = 'exact';
  final String locationApprox = 'approximate';
  final String locationHide = 'hide';

  // Reactive States
  final RxString locationVisibility = 'approximate'.obs;
  final RxBool showAge = true.obs;
  final RxBool showTrips = true.obs;
  final RxBool allowSuggestions = true.obs;
  final RxBool allowInvitations = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPrivacySettings();
    _fetchRemoteSettings();
  }

  void _loadPrivacySettings() {
    locationVisibility.value =
        _storage.getString('privacy_location_visibility') ?? locationApprox;
    showAge.value = _storage.getBool('privacy_show_age') ?? true;
    showTrips.value = _storage.getBool('privacy_show_trips') ?? true;
    allowSuggestions.value =
        _storage.getBool('privacy_allow_suggestions') ?? true;
    allowInvitations.value =
        _storage.getBool('privacy_allow_invitations') ?? true;
  }

  Future<void> _fetchRemoteSettings() async {
    try {
      final profile = await _profileRepository.getProfile();
      locationVisibility.value = _fromBackendLocationVisibility(profile.locationVisibility);
      showAge.value = profile.showMyAge;
      showTrips.value = profile.showUpcomingTrips;
      allowSuggestions.value = profile.allowMatchSuggestions;
      allowInvitations.value = profile.allowAllEventsInvitations;
    } catch (e) {
      debugPrint('Failed to load remote privacy settings: $e');
    }
  }

  String _toBackendLocationVisibility(String option) {
    switch (option) {
      case 'exact':
        return 'Show exact city';
      case 'hide':
        return 'Hide current location';
      case 'approximate':
      default:
        return 'Show approximate location only';
    }
  }

  String _fromBackendLocationVisibility(String? val) {
    if (val == 'Show exact city') return locationExact;
    if (val == 'Hide current location') return locationHide;
    return locationApprox;
  }

  void setLocationVisibility(String option) {
    locationVisibility.value = option;
  }

  void toggleShowAge(bool val) {
    showAge.value = val;
  }

  void toggleShowTrips(bool val) {
    showTrips.value = val;
  }

  void toggleAllowSuggestions(bool val) {
    allowSuggestions.value = val;
  }

  void toggleAllowInvitations(bool val) {
    allowInvitations.value = val;
  }

  Future<void> savePrivacySettings() async {
    _storage.setString('privacy_location_visibility', locationVisibility.value);
    _storage.setBool('privacy_show_age', showAge.value);
    _storage.setBool('privacy_show_trips', showTrips.value);
    _storage.setBool('privacy_allow_suggestions', allowSuggestions.value);
    _storage.setBool('privacy_allow_invitations', allowInvitations.value);

    setLoading(true);
    try {
      final backendVisibility = _toBackendLocationVisibility(locationVisibility.value);
      await _profileRepository.updateProfile(
        data: {
          'location_visibility': backendVisibility,
          'show_my_age': showAge.value,
          'show_up_coming_trips': showTrips.value,
          'allow_match_suggestions': allowSuggestions.value,
          'allow_all_events_invitations': allowInvitations.value,
          'notifications_settings': {
            'all_notifications': _storage.getBool('notif_settings_all') ?? true,
            'matches': _storage.getBool('notif_settings_matches') ?? true,
            'messages': _storage.getBool('notif_settings_messages') ?? true,
            'events': _storage.getBool('notif_settings_events') ?? true,
            'offer_and_updates': _storage.getBool('notif_settings_offers') ?? true,
          },
        },
      );
    } catch (e) {
      debugPrint('Failed to sync privacy settings remotely: $e');
    } finally {
      setLoading(false);
    }

    Get.back<void>();

    CommonSnackbar.showSuccess(
      title: "Success",
      message: "Privacy settings saved successfully",
    );
  }
}
