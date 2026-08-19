import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class EditPrivacyController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();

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
  }

  void _loadPrivacySettings() {
    locationVisibility.value = _storage.getString('privacy_location_visibility') ?? locationApprox;
    showAge.value = _storage.getBool('privacy_show_age') ?? true;
    showTrips.value = _storage.getBool('privacy_show_trips') ?? true;
    allowSuggestions.value = _storage.getBool('privacy_allow_suggestions') ?? true;
    allowInvitations.value = _storage.getBool('privacy_allow_invitations') ?? true;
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

  void savePrivacySettings() {
    _storage.setString('privacy_location_visibility', locationVisibility.value);
    _storage.setBool('privacy_show_age', showAge.value);
    _storage.setBool('privacy_show_trips', showTrips.value);
    _storage.setBool('privacy_allow_suggestions', allowSuggestions.value);
    _storage.setBool('privacy_allow_invitations', allowInvitations.value);

    Get.back<void>();

    CommonSnackbar.showSuccess(
      title: "Success",
      message: "Privacy settings saved successfully",
    );
  }
}
