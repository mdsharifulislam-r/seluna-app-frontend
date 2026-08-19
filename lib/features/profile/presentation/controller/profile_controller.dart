import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/component/pickers/common_image_picker.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ProfileController extends BaseController {
  final formKey = GlobalKey<FormState>();
  
  // Controllers
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final aboutController = TextEditingController();

  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();

  final Rxn<UserModel> rxUser = Rxn<UserModel>();

  // Extra details reactive states
  final RxString dob = ''.obs;
  final RxString city = ''.obs;
  final RxString country = ''.obs;
  final RxString about = ''.obs;

  // Photos list reactive state
  final RxList<String> photos = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  void loadUserData() {
    final user = _storage.getUser();
    rxUser.value = user;
    
    // Load primary fields
    if (user != null) {
      nameController.text = user.name ?? 'MD EBRAHIM NAZMUL';
    } else {
      nameController.text = 'MD EBRAHIM NAZMUL';
    }

    // Load extra fields from SharedPreferences with defaults
    dob.value = _storage.getString('profile_dob') ?? 'Oct 14, 1996';
    city.value = _storage.getString('profile_city') ?? 'Dhaka';
    country.value = _storage.getString('profile_country') ?? 'Bangladesh';
    about.value = _storage.getString('profile_about') ?? 'Tell the community a little about yourself...';

    // Load photos list from SharedPreferences or use default mock list
    final savedPhotos = _storage.getString('profile_photos');
    if (savedPhotos != null && savedPhotos.isNotEmpty) {
      photos.assignAll(savedPhotos.split(','));
    } else {
      photos.assignAll([
        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300',
        'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=300',
        'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=300',
      ]);
    }

    dobController.text = dob.value;
    cityController.text = city.value;
    countryController.text = country.value;
    aboutController.text = about.value == 'Tell the community a little about yourself...' ? '' : about.value;
  }

  // --- Edit Profile Logic ---

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1996, 10, 14),
      firstDate: DateTime(1950),
      lastDate: DateTime(2015),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.dark(
              primary: ctx.appColors.buttonGradientStart,
              surface: ctx.appColors.primaryColor,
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
      dobController.text = '${months[picked.month - 1]} ${picked.day}, ${picked.year}';
    }
  }

  Future<void> selectCountry(BuildContext context) async {
    final selectedCountry = await CommonCountryPicker.show(
      context: context,
    );
    if (selectedCountry != null) {
      countryController.text = selectedCountry.name;
      country.value = selectedCountry.name;
    }
  }

  void saveProfile() {
    if (formKey.currentState?.validate() ?? false) {
      final currentUser = rxUser.value ?? UserModel();
      final updatedUser = currentUser.copyWith(
        name: nameController.text.trim(),
      );

      _storage.saveUser(updatedUser);
      rxUser.value = updatedUser;

      // Save extra details
      dob.value = dobController.text.trim();
      city.value = cityController.text.trim();
      country.value = countryController.text.trim();
      about.value = aboutController.text.trim().isEmpty 
          ? 'Tell the community a little about yourself...' 
          : aboutController.text.trim();

      _storage.setString('profile_dob', dob.value);
      _storage.setString('profile_city', city.value);
      _storage.setString('profile_country', country.value);
      _storage.setString('profile_about', about.value);

      Get.back<void>();

      CommonSnackbar.showSuccess(
        title: "Profile Update",
        message: "Profile details updated successfully",
      );
    }
  }

  // --- Photos Management Logic ---

  Future<void> addPhoto(BuildContext context) async {
    if (photos.length >= 6) {
      CommonSnackbar.showError(
        title: "Limit Reached",
        message: "You can upload a maximum of 6 photos.",
      );
      return;
    }
    final file = await CommonImagePicker.show(context: context);
    if (file != null) {
      photos.add(file.path);
    }
  }

  void removePhoto(int index) {
    if (index < photos.length) {
      photos.removeAt(index);
    }
  }

  void savePhotos() {
    _storage.setString('profile_photos', photos.join(','));
    Get.back<void>();
    CommonSnackbar.showSuccess(
      title: "Success",
      message: "Photos saved successfully.",
    );
  }

  // --- Auth Logic ---

  void logout() {
    _storage.clearUser();
    rxUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    nameController.dispose();
    dobController.dispose();
    cityController.dispose();
    countryController.dispose();
    aboutController.dispose();
    super.onClose();
  }
}
